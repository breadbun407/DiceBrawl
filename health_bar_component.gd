extends ProgressBar

@export var flash_on_damage: bool = true
@export var show_hp_text: bool = true  # Toggle HP display

@onready var health_change_text_label: Label = %HealthChangeTextLabel
@onready var text_pos_marker: Marker2D = %TextPosMarker
@onready var hp_label: Label = $HPLabel
@onready var black_background: ColorRect = $BlackBackground

var entity: Node
var stats: EntityStats

func _ready() -> void:
	await get_tree().process_frame
	entity = owner
	stats = owner.stats

	show_percentage = false

	if not stats:
		return

	max_value = stats.max_hp
	value = stats.current_hp

	# Setup HP display label
	if show_hp_text and hp_label:
		update_hp_label()

	entity.health_changed.connect(_on_health_changed)

func _on_health_changed(amount: int) -> void:
	max_value = stats.max_hp
	value = stats.current_hp

	# Update HP text
	if show_hp_text and hp_label:
		update_hp_label()

	health_change_text_label.text = str(amount)
	var mod_colour: Color
	if amount > 0:
		mod_colour = Color.RED
	elif amount == 0:
		mod_colour = Color.WHITE
	else:
		mod_colour = Color.GREEN

	health_change_text_label.modulate = mod_colour
	health_change_text_label.position = text_pos_marker.position

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(health_change_text_label, "modulate:a", 1.0, 0.2)
	tween.tween_property(health_change_text_label, "position:y", text_pos_marker.position.y - 40.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(health_change_text_label, "modulate:a", 0.0, 0.2)

	if flash_on_damage and stats.current_hp < stats.max_hp:
		do_flash_effect()

func update_hp_label() -> void:
	if stats.current_hp <= 0:
		hp_label.text = "DEAD"
		black_background.show()
	else:
		hp_label.text = "%d / %d" % [stats.current_hp, stats.max_hp]

func do_flash_effect() -> void:
	var tween := create_tween()
	modulate = Color(2,2,2,1)
	tween.tween_property(self, "modulate", Color(1,1,1,1), 0.18).set_trans(Tween.TRANS_SINE)
