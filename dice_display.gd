extends Control
class_name DiceDisplay

signal animation_finished
signal attacked

@export var player_node: Player
@export var enemy_node: Enemy
@export var combat_engine: CombatEngine

# --- Configuration ---
@export_group("Dice Textures")
@export var player_dice_colour: String = ""  # Leave empty for random, or set "red", "black", "blue"
@export var enemy_dice_colour: String = ""   # Leave empty for random
var assigned_colour: String = ""

@export_group("Damage Dice")
@export var damage_dice_scene: PackedScene
var active_damage_dice: Array[Node] = []
@export var damage_dice_container: Node2D
@export var dice_boundary: Node2D
@export var all_board_boundary: Node2D
@export var throw_boundary: Rect2 = Rect2(-300, 200, 800, 400)
@export var dice_throw_force: float = 300.0
@export var dice_gravity: float = 500.0
@export var dice_friction: float = 0.95

var roll_damage_dice: Array = []

var settled_damage_dice: Array = []

@export_group("Animation")
@export var shake_intensity: float = 10.0
@export var cooldown: float = 5.0

# --- Node References ---
@onready var die_texture_rect: TextureRect = %DieTextureRect

@onready var mod_label: Label = %ModifierLabel
@onready var result_label: Label = %ResultLabel
@onready var attack_label: Label = %AttackLabel
@onready var dice_type_label: Label = %DiceTypeLabel
@onready var particles: CPUParticles2D = $CritParticles
@onready var sfx: AudioStreamPlayer2D = $SfxPlayer
@onready var cooldown_timer: Timer = $CooldownTimer
@onready var roll_label: Label = %RollLabel

var current_roll: int = 0

var collected_dice: Array = []
var active_units: Array = []

# Unit tier selection
var unit_tier: int = 0
var unit_scene: PackedScene

var attack_timer: float = 0.0

# --- State ---
var _current_tween: Tween
var is_rolling: bool = false
var current_dice_type: int = 20

@onready var die_buttons: Dictionary = {
	"d4": {"button": %D4TextureButton, "rect": %D4ColorRect},
	"d6": {"button": %D6TextureButton, "rect": %D6ColorRect},
	"d8": {"button": %D8TextureButton, "rect": %D8ColorRect},
	"d10": {"button": %D10TextureButton, "rect": %D10ColorRect},
	"d12": {"button": %D12TextureButton, "rect": %D12ColorRect},
}

var current_damage_die_type: String = "d6"

func _ready() -> void:
	if not combat_engine:
		combat_engine = get_tree().get_first_node_in_group("combat_engine")
	result_label.text = ""
	attack_label.text = ""
	roll_label.text = ""

	initialize_unit_scene()

	die_texture_rect.gui_input.connect(on_d20_clicked)

	await get_tree().process_frame

	if player_node:
		mod_label.text = "Damage Modifier: + " + str(player_node.stats.damage_modifier)
		assigned_colour = player_dice_colour if player_dice_colour != "" else GameManager.choose_a_dice_colour()
		#GameManager.dice_colours.erase(assigned_colour)
		update_dice_type_display()

		player_node.died.connect(on_player_death)
	elif enemy_node:
		mod_label.text = "Damage Modifier: + " + str(enemy_node.stats.damage_modifier)
		assigned_colour = enemy_dice_colour if enemy_dice_colour != "" else GameManager.choose_a_dice_colour()
		update_dice_type_display()

		enemy_node.died.connect(on_enemy_death)
	else:
		mod_label.text = ""
		dice_type_label.text = ""

	set_random_face_for_type(20)

	#for die_type in die_buttons:
		#die_buttons[die_type].button.pressed.connect(
			#select_damage_die.bind(die_type)
		#)
	#select_damage_die("d6")

#func select_damage_die(die_type: String):
	## Hide all selection indicators
	#for die in die_buttons.values():
		#die.rect.visible = false
#
	## Show selected
	#die_buttons[die_type].rect.visible = true
	#current_damage_die_type = die_type

func on_player_death(player: Player) -> void:
	if not active_units.is_empty():
		for unit: Node in active_units:
			if is_instance_valid(unit):
				unit.run_away()

	if not active_damage_dice.is_empty():
		for die: DamageDie in active_damage_dice.duplicate():  # Use duplicate to avoid modifying during iteration
			if is_instance_valid(die):
				if die.has_method("safe_free"):
					die.safe_free()
				else:
					die.queue_free()
		active_damage_dice.clear()

	# Also clear collected dice
	for die: DamageDie in collected_dice.duplicate():
		if is_instance_valid(die):
			if die.has_method("safe_free"):
				die.safe_free()
			else:
				die.queue_free()
	collected_dice.clear()

func on_enemy_death(enemy: Enemy) -> void:
	if not active_units.is_empty():
		for unit: Node in active_units:
			unit.run_away()

	# FIX: Same fix here
	if not active_damage_dice.is_empty():
		for die: Node in active_damage_dice.duplicate():
			if is_instance_valid(die):
				if die.has_method("safe_free"):
					die.safe_free()
				else:
					die.queue_free()
		active_damage_dice.clear()

	# Also clear collected dice
	for die: Node in collected_dice.duplicate():
		if is_instance_valid(die):
			if die.has_method("safe_free"):
				die.safe_free()
			else:
				die.queue_free()
	collected_dice.clear()

func initialize_unit_scene() -> void:
	if player_node:
		unit_tier = player_node.stats.current_unit_tier
		unit_scene = player_node.stats.unit_types[unit_tier]
	elif enemy_node:
		unit_tier = enemy_node.stats.current_unit_tier
		unit_scene = enemy_node.stats.unit_types[unit_tier]

func get_next_unit_scene() -> PackedScene:
	var scene: Resource
	if current_roll:
		if current_roll == 20:
			if player_node:
				scene = player_node.stats.unit_types[unit_tier + 1]
			if enemy_node:
				scene = enemy_node.stats.unit_types[unit_tier + 1]
		elif current_roll > 5:
			scene = unit_scene
		elif current_roll <= 5 and unit_tier > 1:
			if player_node:
				scene = player_node.stats.unit_types[unit_tier - 1]
			if enemy_node:
				scene = enemy_node.stats.unit_types[unit_tier - 1]
		else:
			scene = unit_scene
	else:
		scene = unit_scene
	return scene

func _process(delta: float) -> void:
	if not combat_engine.combat_active or !enemy_node: return
	if not enemy_node.stats.is_alive():
		set_to_disabled()
		cooldown = 999
		return

	if !is_rolling:
		attack_timer += delta
		if attack_timer >= 1:
			attack_timer = 0.0
			var dice_data: Dictionary = DiceManager.roll_d20(enemy_node.stats.roll_modifier)
			play_roll(dice_data, 20)

func on_d20_clicked(event: InputEvent) -> void:
	if player_node:
		if not player_node.stats.is_alive(): return
		if event.is_action_pressed("left_click") and !is_rolling and player_node:
			var dice_data: Dictionary = DiceManager.roll_d20(player_node.stats.roll_modifier)
			play_roll(dice_data, 20)

func update_dice_type_display() -> void:
	if player_node:
		var damage_notation: String = player_node.stats.get_damage_notation()
		dice_type_label.text = damage_notation
	elif enemy_node:
		var damage_notation: String = enemy_node.stats.get_damage_notation()
		dice_type_label.text = damage_notation

func play_roll(result_data: Dictionary, dice_type: int, is_boss_roll: bool = false) -> void:
	is_rolling = true
	current_dice_type = dice_type

	if _current_tween: _current_tween.kill()

	# Set pivot to center for proper rotation
	die_texture_rect.pivot_offset = die_texture_rect.size / 2.0

	# Store original position for reset
	var original_position: Vector2 = die_texture_rect.position

	# Reset properties
	die_texture_rect.rotation = 0
	#die_texture_rect.scale = Vector2(0.1, 0.1)
	die_texture_rect.position = original_position

	var duration: float = 1.5 if is_boss_roll else 0.4
	var shake_count: int = 15 if is_boss_roll else 5

	_current_tween = create_tween()

	for i in range(shake_count):
		var offset: Vector2 = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_intensity
		_current_tween.tween_property(die_texture_rect, "position", original_position + offset, duration / shake_count)

		var rot: float = randf_range(-0.2, 0.2)
		_current_tween.parallel().tween_property(die_texture_rect, "rotation", rot, duration / shake_count)

		_current_tween.parallel().tween_callback(func() -> void: set_random_face_for_type(dice_type))

	_current_tween.tween_callback(func() -> void: set_face(result_data.natural, dice_type))
	_current_tween.tween_property(die_texture_rect, "position", original_position, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	_current_tween.parallel().tween_property(die_texture_rect, "rotation", 0.0, 0.1)
	#_current_tween.parallel().tween_property(die_texture_rect, "scale", Vector2.ONE, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)

	_current_tween.tween_callback(func() -> void: _display_result_effects(result_data, dice_type))

	cooldown_timer.start(cooldown)

func set_random_face_for_type(dice_type: int) -> void:
	var textures: Array = get_textures_for_dice_type(dice_type)
	if textures.size() > 0:
		die_texture_rect.texture = textures.pick_random()

func set_face(value: int, dice_type: int) -> void:
	var textures: Array = get_textures_for_dice_type(dice_type)
	if textures.size() >= value:
		die_texture_rect.texture = textures[value - 1]

func get_textures_for_dice_type(dice_type: int) -> Array[Texture2D]:
	var dice_type_string: String = "d" + str(dice_type)
	return GameManager.get_loaded_textures(dice_type_string, assigned_colour)

func _display_result_effects(data: Dictionary, dice_type: int) -> void:
	result_label.text = ""
	current_roll = data.natural

	var is_max_roll: int = data.natural == dice_type
	if data.is_crit or (dice_type == 20 and is_max_roll):
		particles.emitting = true
		die_texture_rect.modulate = Color(2.0, 1.8, 0.5)
		result_label.text = "Natural 20! "

	elif data.is_fail or data.natural == 1:
		die_texture_rect.modulate = Color(0.339, 0.332, 0.585, 1.0)
		result_label.text = "Natural 1! "

	else:
		die_texture_rect.modulate = Color.WHITE

	await get_tree().create_timer(0.3).timeout
	animation_finished.emit()

	if dice_type == 20:
		if player_node:
			combat_engine.execute_attack_turn(data, player_node)
		else:
			combat_engine.execute_enemy_turn(data, enemy_node)

	update_result_label()

	particles.emitting = false
	set_to_disabled()

func set_to_disabled() -> void:
	is_rolling = true
	die_texture_rect.modulate = Color(0.5, 0.5, 0.5)
	await cooldown_timer.timeout
	die_texture_rect.modulate = Color.WHITE
	is_rolling = false

func on_damage_die_settled(die: DamageDie) -> void:
	if die.finished_attack == false:
		settled_damage_dice.append(die)
		die.cleaned.connect(on_damage_die_cleaned)
		update_result_label()

func on_damage_die_cleaned(die: DamageDie) -> void:
	settled_damage_dice.erase(die)
	if collected_dice.has(die):
		collected_dice.erase(die)

func update_result_label() -> void:
	var all_results: Array[int] = []
	var remaining_results: Array[int] = []

	for die: DamageDie in settled_damage_dice:
		if is_instance_valid(die):
			all_results.append(die.result)

	for die: DamageDie in settled_damage_dice:
		if is_instance_valid(die):
			remaining_results.append(die.result)

	var total_remaining := 0
	for r in remaining_results:
		if player_node:
			total_remaining += r + player_node.stats.damage_modifier
		elif enemy_node:
			total_remaining += r + enemy_node.stats.damage_modifier

	result_label.text = (
		"Rolled: %s\n" % str(all_results).lstrip("[").rstrip("]")
		+ "Remaining: %s\n" % str(remaining_results).lstrip("[").rstrip("]")
		+ "Total remaining: %d" % total_remaining
	)

func show_damage_roll_with_results(stats: EntityStats, is_crit: bool, rolls: Array, total_damage: int, description: String, initial_target: Node) -> void:
	var this_roll_id: int = get_next_roll_id()

	collected_dice.clear()

	roll_label.text = description

	var num_dice: int = rolls.size()
	var dice_type: int = stats.damage_dice_size

	# Spawn damage dice
	for i in range(num_dice):
		var die: DamageDie = damage_dice_scene.instantiate()
		die.roll_id = this_roll_id
		die.assigned_target = initial_target
		active_damage_dice.append(die)
		roll_damage_dice.append(die)

		die.settled.connect(on_damage_die_settled.bind(die))


		damage_dice_container.add_child(die, true)

		if player_node:
			die.global_position = player_node.global_position
		elif enemy_node:
			die.global_position = enemy_node.global_position

		if die.has_method("setup_with_result"):
			var textures: Array = get_textures_for_dice_type(dice_type)
			var is_enemy_die: bool = enemy_node != null
			die.setup_with_result(dice_type, textures, rolls[i], is_enemy_die)

		var boundary: Rect2 = get_dice_boundary(dice_boundary)

		if die.has_method("throw"):
			var dir: Vector2 = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
			var force: float = randf_range(dice_throw_force * 0.7, dice_throw_force * 1.3)
			die.throw(dir * force, boundary)

		if player_node and die.has_signal("clicked"):
			die.clicked.connect(_on_damage_die_clicked.bind(die, initial_target))

	# Enemy auto-collect
	if enemy_node:
		await get_tree().create_timer(0.3).timeout
		if is_instance_valid(initial_target) and initial_target.stats.is_alive():
			await auto_collect_dice(initial_target, stats)
		else:
			cancel_roll(this_roll_id)
			return
	else:
		# Player collects manually
		await wait_for_all_dice_collected()

	# Wait for all units to finish
	while active_units.size() > 0:
		await get_tree().create_timer(0.05).timeout

	clear_collected_dice(this_roll_id)
	#cooldown_timer.start(cooldown)

func cancel_roll(roll_id: int) -> void:
	# Stop all units for this roll
	for unit: Node in active_units.duplicate():
		if is_instance_valid(unit):
			active_units.erase(unit)
			unit.queue_free()

	# Clear all dice for this roll
	for die: DamageDie in collected_dice.duplicate():
		if is_instance_valid(die) and die.roll_id == roll_id:
			collected_dice.erase(die)
			if die.has_method("safe_free"):
				die.safe_free()
			else:
				die.queue_free()

	for die: DamageDie in active_damage_dice.duplicate():
		if is_instance_valid(die) and die.roll_id == roll_id:
			active_damage_dice.erase(die)
			if die.has_method("safe_free"):
				die.safe_free()
			else:
				die.queue_free()

func _on_damage_die_clicked(die: Node2D, initial_target: Node2D) -> void:
	if not is_instance_valid(die):
		return

	# Use current selected target
	var current_target: Node = combat_engine.selected_target

	# Validate target is alive
	if not is_instance_valid(current_target) or not current_target.stats.is_alive():
		print("Target died or invalid, finding new target")
		if combat_engine and player_node:
			current_target = combat_engine.get_first_alive_enemy()
		if not current_target:
			print("No valid targets!")
			return

	die.assigned_target = current_target

	if active_damage_dice.has(die):
		active_damage_dice.erase(die)


	collected_dice.append(die)

	if unit_scene == null:
		initialize_unit_scene()

	var unit: Node = get_next_unit_scene().instantiate()
	get_tree().current_scene.add_child(unit, true)
	unit.dice_display = self
	active_units.append(unit)

	# Connect to dice_hit_target signal for instant damage
	unit.dice_hit_target.connect(_on_dice_hit_target)

	unit.throw_complete.connect(func() -> void:
		active_units.erase(unit)
	)

	if not is_instance_valid(die):
		return

	#var rand_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	#var spawn_distance = randf_range(80, 150)
	var structure_sprite: Sprite2D
	if player_node:
		structure_sprite = player_node.sprite
	elif enemy_node:
		structure_sprite = enemy_node.sprite
	var spawn_pos: Vector2 = structure_sprite.global_position
	unit.spawn_at(spawn_pos)
	unit.target = current_target
	unit.go_to_dice(die)

	var boundary: Rect2 = get_dice_boundary(all_board_boundary)
	die.boundary = boundary

	settled_damage_dice.erase(die)
	update_result_label()

	await unit.throw_complete

func _on_dice_hit_target(die: Node2D, target: Node2D) -> void:
	if not is_instance_valid(die) or not is_instance_valid(target):
		return
	if not target.stats.is_alive():
		return

	var damage: int = die.get_result()
	if player_node:
		damage += player_node.stats.damage_modifier
	elif enemy_node:
		damage += enemy_node.stats.damage_modifier
	damage = max(1, damage)

	# Deal damage immediately
	target.take_damage(damage)

	# Show floating damage number
	attack_label.text = "-%d to %s" % [damage, target.name]
	await get_tree().create_timer(2).timeout
	attack_label.text = ""
	settled_damage_dice.erase(die)
	update_result_label()

	# Check if target died
	if is_instance_valid(target):
		if not target.stats.is_alive():
			if player_node and target.is_in_group("enemies"):
				# Player killed an enemy
				combat_engine.selected_target = combat_engine.get_first_alive_enemy()
				combat_engine.highlight_selected_target()

				# Check win condition - get FRESH list
				if combat_engine.get_current_enemies().is_empty():
					combat_engine.resolve_victory()

			elif enemy_node and target.is_in_group("player"):
				# Enemy killed a player
				print("%s was defeated!" % target.name)
				combat_engine.player_nodes.erase(target)
				if combat_engine.player_nodes.is_empty():
					print("GAME OVER - All players defeated!")
					RunManager.end_run()

func auto_collect_dice(target: Node2D, stats: EntityStats) -> void:
	for die: DamageDie in active_damage_dice.duplicate():
		if not is_instance_valid(target) or not target.stats.is_alive():

			# Find appropriate new target based on who's attacking
			if player_node:
				# Player attacking - find new enemy
				target = combat_engine.get_first_alive_enemy()
			elif enemy_node:
				# Enemy attacking - find new player
				target = get_first_alive_player()

			if not target:
				for remaining_die: DamageDie in active_damage_dice.duplicate():
					if is_instance_valid(remaining_die):
						active_damage_dice.erase(remaining_die)
						update_result_label()
						remaining_die.safe_free()
				return

		if not is_instance_valid(die):
			continue

		if not die.is_settled:
			await die.settled

		collected_dice.append(die)
		active_damage_dice.erase(die)

		if unit_scene == null:
			initialize_unit_scene()

		var unit: Node = get_next_unit_scene().instantiate()
		get_tree().current_scene.add_child(unit, true)
		unit.dice_display = self
		active_units.append(unit)

		# Connect damage signal
		unit.dice_hit_target.connect(_on_dice_hit_target)

		unit.throw_complete.connect(func() -> void:
			active_units.erase(unit)
		)

		if not is_instance_valid(die):
			continue

		var rand_direction: Vector2 = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		var spawn_distance: int = randf_range(80, 150)
		var spawn_pos: Vector2 = die.global_position + (rand_direction * spawn_distance)
		unit.spawn_at(spawn_pos)
		unit.target = target
		unit.go_to_dice(die)

		var boundary: Rect2 = get_dice_boundary(all_board_boundary)
		die.boundary = boundary
		await unit.throw_complete
		await get_tree().create_timer(0.2).timeout
		if not is_instance_valid(die) or not is_instance_valid(self):
			return

# Add helper function to get alive player
func get_first_alive_player() -> Node:
	if not combat_engine:
		return null

	for player: Player in combat_engine.player_nodes:
		if is_instance_valid(player) and player.stats and player.stats.is_alive():
			return player
	return null

func wait_for_all_dice_collected() -> void:
	var expected_count: int = active_damage_dice.size()

	while collected_dice.size() < expected_count:
		for i in range(active_damage_dice.size() - 1, -1, -1):
			if not is_instance_valid(active_damage_dice[i]):
				active_damage_dice.remove_at(i)

		var all_collected: bool = true
		for die in active_damage_dice:
			if is_instance_valid(die) and not collected_dice.has(die):
				all_collected = false
				break

		if all_collected:
			break

		await get_tree().create_timer(1).timeout

	active_damage_dice.clear()

func clear_collected_dice(roll_id: int) -> void:
	if collected_dice.is_empty():
		return
	else:
		if not is_instance_valid(collected_dice):
			return
	for die: DamageDie in collected_dice.duplicate():
		if is_instance_valid(die) and die.roll_id == roll_id:
			collected_dice.erase(die)
			die.queue_free()

	roll_damage_dice.clear()
	settled_damage_dice.clear()
	update_result_label()
	roll_label.text = ""

var current_roll_id: int = 0

func get_next_roll_id() -> int:
	current_roll_id += 1
	return current_roll_id

func get_dice_boundary(node: Node2D) -> Rect2:
	if node.has_node("ColorRect"):
		var color_rect: ColorRect = node.get_node("ColorRect")
		var global_pos: Vector2 = color_rect.global_position
		var actual_size: Vector2 = color_rect.size * color_rect.scale
		return Rect2(global_pos, actual_size)

	return Rect2(node.global_position, Vector2(100, 100))
