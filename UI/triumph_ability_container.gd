extends Panel
class_name TriumphAbility

@export var triumph_name: String = ""
@export var ability_icon_texture: Texture
@export var triumph_cost: int = 1
@export var ability_description: String = ""

@onready var ability_icon: TextureRect = %AbilityIcon
@onready var ability_label: Label = %AbilityLabel


var active: bool = false

func _ready() -> void:
	ability_label.text = triumph_name
	ability_icon.texture = ability_icon_texture

	# Set tooltip
	tooltip_text = "%s\nCost: %d Triumph\n%s" % [triumph_name, triumph_cost, ability_description]

func _process(delta: float) -> void:
	if RunManager.triumphs_remaining >= triumph_cost:
		enable()
	else:
		disable()

func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		RunManager.use_triumph(triumph_cost)

func enable() -> void:
	active = true
	modulate = Color.WHITE

func disable() -> void:
	active = false
	modulate = Color.GRAY
