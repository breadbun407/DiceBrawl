extends Control

@export var player_adventurer_select_icon_scene: PackedScene
@export var player_stats_scene: PackedScene

@onready var player_1_container: VBoxContainer = %Player1Container
@onready var player_2_container: VBoxContainer = %Player2Container
@onready var player_3_container: VBoxContainer = %Player3Container
@onready var player_4_container: VBoxContainer = %Player4Container

var player_containers = []

func _ready() -> void:
	await get_tree().process_frame
	begin_upgrade_phase()

func begin_upgrade_phase():
	player_containers = [
		player_1_container,
		player_2_container,
		player_3_container,
		player_4_container
	]

	var player_count = 1#GameManager.player_team.size()
	var players = get_tree().get_nodes_in_group("player")

	var count: int = 0
	#print(player_count)
	for player in player_count:
		var container = player_containers[count]
		var adventurer_icon: AdventurerIcon = player_adventurer_select_icon_scene.instantiate()
		var chosen_player: Player = players[count]
		adventurer_icon.adventurer_type = chosen_player.player_type
		adventurer_icon.texture = load("res://tarot-06-the-lovers.png")
		container.add_child(adventurer_icon, true)
		var stats_panel = player_stats_scene.instantiate()
		container.add_child(stats_panel, true)

		stats_panel.populate_stats(chosen_player.stats)


		count += 1
