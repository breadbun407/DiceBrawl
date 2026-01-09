extends TextureRect
class_name AdventurerIcon

@export var adventurer_type: String = ""
@export var stats: EntityStats

func _ready() -> void:
	if adventurer_type:
		match adventurer_type:
			"paladin":
				stats = load("res://player/stats/paladin.tres")
			"ranger":
				stats = load("res://player/stats/ranger.tres")

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		#print_debug(adventurer_type)
		GameManager.player_team.append(adventurer_type)
		get_tree().change_scene_to_file("res://main.tscn")
