extends Area2D

func _ready() -> void:
	area_entered.connect(on_dice_hoover_area_entered)

func _process(delta: float) -> void:
	var mouse_pos = get_global_mouse_position()
	global_position = mouse_pos

func on_dice_hoover_area_entered(area: Area2D):
	if area.is_in_group("click_area"):
		var die: DamageDie = area.get_parent()
		if die.can_be_clicked and die.is_settled:
			die.click_die()
