extends Node
class_name CombatEngine

var combat_active: bool = false
var player_nodes: Array = []
var enemy_nodes: Array = []  # Track all enemies
var selected_target: Node = null  # Player's selected target

func _ready() -> void:
	pass

func gather_players() -> void:
	player_nodes = get_tree().get_nodes_in_group("player")

func get_current_enemies() -> Array:
	var all_enemies: Array = get_tree().get_nodes_in_group("enemies")
	var alive_enemies: Array
	for enemy: Enemy in all_enemies:
		if enemy.stats.is_alive():
			alive_enemies.append(enemy)
	return alive_enemies

func gather_enemies() -> void:
	var enemies: Array = get_current_enemies()

	for enemy: Enemy in enemies:
		if enemy.has_signal("clicked") and not enemy.clicked.is_connected(_on_enemy_clicked):
			enemy.clicked.connect(_on_enemy_clicked.bind(enemy))
		if enemy.has_signal("died") and not enemy.died.is_connected(_on_enemy_died):
			enemy.died.connect(_on_enemy_died)

	selected_target = get_first_alive_enemy()
	highlight_selected_target()

func _on_enemy_died(enemy: Enemy) -> void:
	if enemy_nodes.has(enemy):
		enemy_nodes.erase(enemy)

func _on_enemy_clicked(enemy: Node) -> void:
	# Player selects a target by clicking
	selected_target = enemy
	#print("Target selected: ", enemy.name)

	# Optional: Visual feedback
	highlight_selected_target()

func highlight_selected_target() -> void:
	if is_instance_valid(selected_target):
		if !selected_target.stats.is_alive():
			return
	# Remove highlight from all enemies
	for enemy: Enemy in get_current_enemies():
		if enemy.has_method("set_highlighted"):
			enemy.set_highlighted(false)

	# Highlight selected target
	if selected_target and selected_target.has_method("set_highlighted"):
		selected_target.set_highlighted(true)

func start_combat(new_enemy_stats: EntityStats, enemy: Node) -> void:
	gather_players()
	gather_enemies()
	enemy.stats = new_enemy_stats.duplicate()
	enemy.stats.initialize()

	if not enemy_nodes.has(enemy):
		enemy_nodes.append(enemy)

	combat_active = true
	print("Combat Started vs ", enemy.name, "!")

func execute_attack_turn(roll_data: Dictionary, player: Player) -> void:
	if not selected_target or not is_instance_valid(selected_target):
		selected_target = get_first_alive_enemy()
		if not selected_target:
			print("No enemies available!")
			return

	if not selected_target.stats.is_alive():
		selected_target = get_first_alive_enemy()
		highlight_selected_target()
		if not selected_target:
			return

	var result: Dictionary = calculate_damage(roll_data, player.stats, selected_target.stats)
	var player_dice_display: DiceDisplay = player.dice_display if player.has_node("DiceDisplay") else null

	# Just spawn the dice - damage happens automatically when they hit
	await player_dice_display.show_damage_roll_with_results(
		player.stats,
		result.is_crit,
		result.damage_rolls,
		result.damage,
		result.description,
		selected_target
	)

func execute_enemy_turn(roll_data: Dictionary, attacking_enemy: Node) -> void:
	var potential_targets: Array = get_tree().get_nodes_in_group("player")

	# Filter out dead targets - PROPERLY
	var alive_targets: Array = []
	for target: Player in potential_targets:
		if not is_instance_valid(target):
			continue

		var is_target_alive: bool = false

		if target.stats:
			is_target_alive = target.stats.is_alive()

		# Only add if actually alive
		if is_target_alive:
			alive_targets.append(target)

	if alive_targets.is_empty():
		print("No alive players remaining!")
		# Game over logic here?
		return

	# Randomly select an alive player
	var target: Player = alive_targets.pick_random()

	var result: Dictionary = calculate_damage(roll_data, attacking_enemy.stats, target.stats)
	var enemy_dice_display: DiceDisplay = attacking_enemy.dice_display if attacking_enemy.has_node("DiceDisplay") else null

	# Just spawn the dice - damage happens automatically when they hit
	if enemy_dice_display:
		await enemy_dice_display.show_damage_roll_with_results(
			attacking_enemy.stats,
			result.is_crit,
			result.damage_rolls,
			result.damage,
			result.description,
			target
		)

func get_first_alive_player() -> Node:
	for player: Player in player_nodes:
		if is_instance_valid(player) and player.stats and player.stats.is_alive():
			return player
	return null

func get_first_alive_enemy() -> Node:
	var enemies: Array = get_current_enemies()
	for enemy: Enemy in enemies:
		if enemy.stats and enemy.stats.is_alive():
			return enemy
	return null

func calculate_damage(roll_data: Dictionary, attacker_stats: EntityStats, defender_stats: EntityStats) -> Dictionary:
	var result : Dictionary = {
		"hit": true,
		"damage": 0,
		"damage_rolls": [],
		"attack_roll": roll_data.total,
		"is_crit": roll_data.is_crit,
		"is_fumble": roll_data.is_fail,
		"description": "",
		"bonus_dice": 0
	}

	# Calculate bonus dice from d20 roll
	var bonus_dice: int = attacker_stats.get_bonus_dice_from_d20(roll_data.natural)
	result.bonus_dice = bonus_dice

	# Determine total dice to roll
	var total_dice: int = attacker_stats.damage_dice_count + bonus_dice
	total_dice = max(1, total_dice)  # Always at least 1 die

	# Special messages
	if roll_data.is_crit:
		result.description = "NATURAL 20! DOUBLE DICE!"
		total_dice = attacker_stats.damage_dice_count * 2  # Nat 20 = full double
	elif roll_data.is_fail:
		result.description = "Natural 1... Fumble!"
	elif bonus_dice > 0:
		result.description = "Great Roll! +" + str(bonus_dice) + " Bonus Dice!"
	elif bonus_dice < 0:
		result.description = "Unlucky Roll... " + str(abs(bonus_dice)) + " Fewer Dice"
	else:
		result.description = "Standard Attack"

	# Roll damage
	var damage_data: Dictionary = roll_damage_dice_count(attacker_stats, total_dice)
	result.damage = damage_data.total
	result.damage_rolls = damage_data.rolls

	return result

# New helper function
func roll_damage_dice_count(stats: EntityStats, num_dice: int) -> Dictionary:
	var damage_rolls: Array = []

	for i in range(num_dice):
		var roll: int = randi_range(1, stats.damage_dice_size)
		damage_rolls.append(roll)

	var total_damage: int = 0
	for roll: int in damage_rolls:
		total_damage += roll

	total_damage += stats.damage_modifier
	total_damage = max(1, total_damage)

	return {
		"rolls": damage_rolls,
		"modifier": stats.damage_modifier,
		"total": total_damage
	}

func roll_damage_dice(stats: EntityStats, is_crit: bool) -> Dictionary:
	var damage_rolls: Array = []
	var num_dice: int = stats.damage_dice_count * (2 if is_crit else 1)

	for i in range(num_dice):
		var roll: int = randi_range(1, stats.damage_dice_size)
		damage_rolls.append(roll)

	var total_damage: int = 0
	for roll: int in damage_rolls:
		total_damage += roll

	total_damage += stats.damage_modifier
	total_damage = max(1, total_damage)

	return {
		"rolls": damage_rolls,
		"modifier": stats.damage_modifier,
		"total": total_damage
	}

func clear_damage_dice() -> void:
	var damage_dice: Array = get_tree().get_nodes_in_group("damage_dice")
	for die: DamageDie in damage_dice:
		die.queue_free()

func resolve_victory() -> void:
	combat_active = false
	var soul_reward: int = 100
	GameManager.gain_souls(soul_reward)
	RunManager.souls_earned += soul_reward
	RunManager.gain_triumph(1)
	RunManager.reset_triumphs_remaining()
	print("Victory! Gained ", soul_reward, " Souls.")

	enemy_nodes = get_tree().get_nodes_in_group("enemies")
	for enemy: Enemy in enemy_nodes:
		enemy.queue_free()

	for player: Player in player_nodes:
		player.dice_display.on_player_death(player)
		RunManager.apply_random_upgrade(player)
		player.dice_display.set_to_disabled()

	clear_damage_dice()

	RunManager.continue_run()
