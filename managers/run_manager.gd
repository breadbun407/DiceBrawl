extends Node

signal triumphs_gained(new_total: int)
signal triumphs_used(new_total: int)

#Results tracking

var enemies_killed: int = 0
var souls_earned: int = 0
var crits: int = 0
var fails: int = 0

var triumphs_total: int = 2
var triumphs_remaining: int = 2


## Desc: Triumph cost
var triumph_abilities: Dictionary = {
	"All damage dice this turn deal maximum damage": 3,
	"Treat your next roll as a natural 20": 3,
	"Double your damage dice count on the next roll": 2,
	"Negate the next instance of damage": 1,
	"All units travel faster for a short period of time": 1
}

var stats_to_upgrade: Array = [
	"max_hp",
	"damage_dice_count",
	"damage_dice_type",
	"damage_modifier",
	"roll_modifier"
]

var upgrade_message_label_scene: String = "res://UI/upgrade_message_label.tscn"

func apply_random_upgrade(player_node: Player) -> void:
	var rand_index: int = randi_range(0, stats_to_upgrade.size() - 1)
	var random_stat: String = stats_to_upgrade[rand_index]

	var message: String
	var message_label: Label = load(upgrade_message_label_scene).instantiate()

	match random_stat:
		"max_hp":
			player_node.stats.max_hp += 10
			player_node.stats.current_hp += 10
			message = "HP increased by " + str(10)
		"damage_dice_count":
			player_node.stats.damage_dice_count += 1
			message = "Damage dice count increased by " + str(1)
		"damage_dice_type":
			var dice_progression: Array = [4, 6, 8, 10, 12, 20]
			var current_index: int = dice_progression.find(player_node.stats.damage_dice_size)
			if current_index >= 0 and current_index < dice_progression.size() - 1:
				player_node.stats.damage_dice_size = dice_progression[current_index + 1]
				message = "Dice Type increased to " + str(dice_progression[current_index + 1])
			else:
				player_node.stats.damage_modifier += 1
				message = "Damage Modifier increased by " + str(1)
		"damage_modifier":
			player_node.stats.damage_modifier += 1
			message = "Damage Modifier increased by " + str(1)
		"roll_modifier":
			player_node.stats.roll_modifier += 1
			message = "Roll Modifier increased by " + str(1)
		_:
			message = "Stats Maxed OUT"

	player_node.add_child(message_label, true)
	message_label.z_index = 5
	message_label.position += Vector2(-60, -55)
	message_label.text = message

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(message_label, "modulate:a", 1.0, 0.2)
	tween.tween_property(message_label, "position:y", player_node.position.y - 40.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(message_label, "modulate:a", 0.0, 0.8)

func continue_run() -> void:
	var main: Node2D = get_tree().get_first_node_in_group("main")

	main.set_new_background()

	await get_tree().create_timer(1).timeout

	main.start_easy_combat()

func end_run() -> void:
	cleanup_main_scene()

	var results_screen: Node = load("res://UI/results_screen.tscn").instantiate()

	var canvas: CanvasLayer = get_tree().get_first_node_in_group("canvas")
	canvas.add_child(results_screen, true)

func cleanup_main_scene() -> void:
	var main: Node2D = get_tree().get_first_node_in_group("main")
	var player_nodes: Node2D = main.player_container
	var enemy_nodes: Node2D = main.enemy_container
	for player in player_nodes.get_children():
		player.queue_free()
	for enemy in enemy_nodes.get_children():
		enemy.queue_free()

func spawn_continue_screen() -> void:
	var continue_screen_scene: Resource = load("res://UI/continue_run_screen.tscn")
	var continue_screen: Control = continue_screen_scene.instantiate()

	var canvas: CanvasLayer = get_tree().get_first_node_in_group("canvas")
	canvas.add_child(continue_screen, true)

func reset_triumphs_remaining() -> void:
	triumphs_remaining = triumphs_total
	triumphs_used.emit(triumphs_remaining)

func gain_triumph(amount: int) -> void:
	triumphs_total += amount
	triumphs_gained.emit(triumphs_total)

func use_triumph(amount: int) -> void:
	if triumphs_remaining >= amount:
		triumphs_remaining -= amount
		triumphs_used.emit(triumphs_remaining)
	else:
		print("Not enough triumph")
