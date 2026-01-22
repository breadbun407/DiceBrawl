extends Node2D
class_name Enemy

signal clicked
signal health_changed(amount: int)
signal died(enemy: Node)

@export var stats: EntityStats

@onready var area_2d: Area2D = $Area2D
@onready var dice_display: DiceDisplay = $DiceDisplay
@onready var sprite: Sprite2D = $Sprite2D

var is_highlighted: bool = false

func _ready() -> void:
	add_to_group("enemies")  # Add enemy to group

	area_2d.input_event.connect(_on_input_event)

	await get_tree().process_frame

	sprite.texture = stats.race_structure

func take_damage(amount: int) -> void:
	stats.current_hp -= amount
	#print(str(name) + " took " + str(amount) + " damage. HP: " + str(stats.current_hp))
	health_changed.emit(amount)
	if stats.current_hp <= 0:
		set_highlighted(false)
		# just in case removal of highlighting
		sprite.material.set_shader_parameter("outline_width", 0.0)
		RunManager.enemies_killed += 1
		died.emit(self)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.is_action_pressed("left_click"):
			clicked.emit()

func set_highlighted(highlighted: bool) -> void:
	if !stats.is_alive():
		return
	is_highlighted = highlighted

	# Visual feedback
	if highlighted:
		sprite.material.set_shader_parameter("outline_width", 2.0)
		#print("Highlighted: " + str(self.name))
	else:
		sprite.material.set_shader_parameter("outline_width", 0.0)

func set_selected(selected: bool) -> void:
	if selected:
		sprite.material.set_shader_parameter("outline_width", 2.0)
	else:
		sprite.material.set_shader_parameter("outline_width", 2.0)
