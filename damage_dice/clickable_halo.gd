extends AnimatedSprite2D

func _ready() -> void:
	animation_finished.connect(swap_directions)

func swap_directions():
	if flip_h:
		flip_h = false
	else:
		flip_h = true
