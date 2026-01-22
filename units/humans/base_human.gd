extends Node2D
class_name BaseHuman

signal dice_hit_target(die: Node2D, target: Node2D)

@export var human_type_name: String = "NAME"
@export var human_icon: Texture
@export var move_speed: float = 300.0
@export var throw_distance: float = 50.0
@export var throw_speed: float = 600.0
@export var pickup_distance: float = 20.0
@export var dice_carry_offset: Vector2 = Vector2(0, -30)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var dice_display: DiceDisplay = null
var target: Node2D
var dice_to_carry: Node2D
var state: String = "idle"

signal reached_dice
signal throw_complete

func _ready() -> void:
	visible = false

func _process(delta: float) -> void:
	match state:
		"moving_to_dice":
			if not is_instance_valid(dice_to_carry):
				if dice_display != null:
					dice_display.active_units.erase(self)
				queue_free()
				return
			move_towards(dice_to_carry.global_position, delta)
			if global_position.distance_to(dice_to_carry.global_position) < pickup_distance:
				pickup_dice()

		"carrying":
			# Update dice position to follow human
			if is_instance_valid(dice_to_carry):
				dice_to_carry.global_position = global_position + dice_carry_offset

		"moving_to_target":
			if not is_instance_valid(target):
				if dice_display != null:
					dice_display.active_units.erase(self)
				queue_free()
				return
			# Dice follows human
			if is_instance_valid(dice_to_carry):
				dice_to_carry.global_position = global_position + dice_carry_offset

			if !target.stats.is_alive() and target.is_in_group("enemies"):
				on_target_died(target)
			elif !target.stats.is_alive() and target.is_in_group("player"):
				on_player_target_died(target)
			if is_instance_valid(target):
				move_towards(target.global_position, delta)
				if global_position.distance_to(target.global_position) < throw_distance:
					throw_dice()

func move_towards(destination: Vector2, delta: float) -> void:
	var direction: Vector2 = (destination - global_position).normalized()
	global_position += direction * move_speed * delta
	sprite.flip_h = direction.x < 0

func spawn_at(pos: Vector2) -> void:
	global_position = pos
	visible = true
	scale = Vector2(0.5, 0.5)
	var t: Tween = create_tween()
	t.tween_property(self, "scale", Vector2(1, 1), 0.2).set_trans(Tween.TRANS_BACK)
	sprite.play("run")

func go_to_dice(dice: Node2D) -> void:
	dice_to_carry = dice
	state = "moving_to_dice"

func pickup_dice() -> void:
	if not is_instance_valid(dice_to_carry):
		if dice_display != null:
			dice_display.active_units.erase(self)
		queue_free()
		return

	# NO REPARENTING - just move the dice
	dice_to_carry.global_position = global_position + dice_carry_offset

	# Optionally disable dice physics/collision while carrying
	if dice_to_carry.has_method("set_pickupable"):
		dice_to_carry.set_pickupable(false)

	state = "carrying"

	await get_tree().create_timer(0.3).timeout
	reached_dice.emit()
	go_to_target(target)

func go_to_target(target_node: Node2D) -> void:
	target = target_node
	state = "moving_to_target"
	if target.is_in_group("enemies"):
		target.died.connect(on_target_died)

func on_target_died(enemy_target: Enemy) -> void:
	var combat_engine: CombatEngine = get_tree().get_first_node_in_group("combat_engine")
	if combat_engine.selected_target == enemy_target:
		target = combat_engine.get_first_alive_enemy()
	else:
		target = combat_engine.selected_target

func on_player_target_died(player_target: Player) -> void:
	var combat_engine: CombatEngine = get_tree().get_first_node_in_group("combat_engine")
	target = combat_engine.get_first_alive_player()

func throw_dice() -> void:
	if not is_instance_valid(dice_to_carry) or not is_instance_valid(target):
		run_away()
		return

	state = "throwing"
	sprite.play("hit")

	var t: Tween = create_tween()
	t.tween_property(self, "rotation", -0.3, 0.15)
	t.tween_property(self, "rotation", 0.3, 0.1)

	await get_tree().create_timer(0.25).timeout
	if not is_instance_valid(dice_to_carry) or not is_instance_valid(target):
		run_away()
		return

	var dice := dice_to_carry
	var throw_target := target

	# Throw from current position
	if dice.has_method("throw_at_target"):
		var adjusted_target := throw_target.global_position + Vector2(0, dice_carry_offset.y)
		adjusted_target += Vector2(randf_range(-5, 5), randf_range(-5, 5))
		dice.throw_at_target(adjusted_target, throw_speed)

	dice_to_carry = null
	rotation = 0

	if dice.has_signal("settled"):
		await dice.settled
	else:
		await get_tree().create_timer(1.0).timeout

	if not is_instance_valid(dice) or not is_instance_valid(target):
		run_away()
		return

	dice_hit_target.emit(dice, throw_target)
	throw_complete.emit()

	await get_tree().create_timer(0.2).timeout

	run_away()

func run_away() -> void:
	## TODO - Add slow walk anim for humans
	if sprite.sprite_frames.has_animation("walk"):
		sprite.play("walk")
	else:
		sprite.play("run")
	var t := create_tween()
	var rand_direction := Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var spawn_distance := randf_range(50, 80)
	sprite.flip_h = rand_direction.x < 0
	t.tween_property(self, "global_position", global_position + rand_direction * spawn_distance, 0.5)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.5)
	await t.finished
	if dice_display != null:
		dice_display.active_units.erase(self)
	queue_free()
