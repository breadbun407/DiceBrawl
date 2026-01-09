extends Control

@onready var continue_button: Button = %ContinueButton
@onready var return_button: Button = %ReturnButton

var main: Main

func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")

	continue_button.pressed.connect(on_continue_button_pressed)
	return_button.pressed.connect(on_return_button_pressed)


func on_continue_button_pressed():
	main.start_easy_combat()
	queue_free()

func on_return_button_pressed():
	pass
	#leave run - keep souls, lose progress.
