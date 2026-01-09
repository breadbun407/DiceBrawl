extends Control

@export var upgrade_name: String = "Upgrade Name"
@export var internal_name: String = "internal"
@export var upgrade_icon: Texture
@export var max_level: int = 5
@export var current_level: int = 0
@export var upgrade_cost: int = 100
@export var upgrade_cost_mod: int = 2

@export var checkbox_scene: PackedScene



@onready var upgrade_name_label: Label = %UpgradeNameLabel
@onready var upgrade_icon_texture: TextureRect = %UpgradeIconTexture
@onready var level_display_container: HBoxContainer = %LevelDisplayContainer
@onready var upgrade_cost_label: Label = %UpgradeCostLabel

var checkboxes_array = []

func _ready() -> void:
	clear_checkboxes()

	if max_level > 0:
		add_checkbox(max_level)

	upgrade_name_label.text = upgrade_name
	if upgrade_icon:
		upgrade_icon_texture.texture = upgrade_icon

	upgrade_cost_label.text = str(upgrade_cost)

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click") and GameManager.souls_total >= upgrade_cost:
		if current_level == max_level:
			print("Max Level Reached")
			return
		for checkbox: CheckBox in checkboxes_array:
			if checkbox.is_pressed():
				continue
			else:
				checkbox.set_pressed(true)
				current_level += 1
				MetaUpgradeManager.upgrade_clicked(internal_name, current_level)
				GameManager.consume_souls(upgrade_cost)
				if current_level == max_level:
					upgrade_cost_label.text = "Max level reached"
					break
				upgrade_cost *= upgrade_cost_mod
				upgrade_cost_label.text = str(upgrade_cost)
				break

func add_checkbox(checkbox_count):
	for box in checkbox_count:
		var checkbox = checkbox_scene.instantiate()
		level_display_container.add_child(checkbox, true)
		checkboxes_array.append(checkbox)

func clear_checkboxes():
	var checkboxes = level_display_container.get_children()
	if checkboxes.size() > 0:
		for child in checkboxes:
			child.queue_free()
