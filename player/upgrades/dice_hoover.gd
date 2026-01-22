extends Area2D

@onready var particles: GPUParticles2D = $Particles

func _ready() -> void:
	# Forces Godot to process mouse input immediately rather than grouping it
	Input.use_accumulated_input = false

func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()

func _physics_process(_delta: float) -> void:
	var areas: Array = get_overlapping_areas()

	for area: Area2D in areas:
		if area.is_in_group("click_area"):
			var die: DamageDie = area.get_parent()

			if die.can_be_clicked and die.is_settled:
				die.click_die()
				particles.emitting = true
