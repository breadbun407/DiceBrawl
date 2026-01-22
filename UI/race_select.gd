extends VBoxContainer
class_name RaceSelect

@export var race_type: String = "Human"
@export var stats: EntityStats
@export var race_texture: Texture = preload("uid://da06bpsocub4a")

@onready var race_label: Label = %RaceLabel
@onready var race_texture_rect: TextureRect = %RaceTextureRect

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		GameManager.player_team.append(race_type)
		get_tree().change_scene_to_file("res://main.tscn")
