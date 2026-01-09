extends Control

@onready var start_run_panel: Panel = %StartRunPanel
@onready var player_choice_panel: Panel = %PlayerChoicePanel

@onready var start_button: Button = %StartButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	start_button.pressed.connect(on_start_button_pressed)
	quit_button.pressed.connect(on_quit_button_pressed)

	player_choice_panel.hide()

func on_start_button_pressed():
	start_run_panel.hide()
	player_choice_panel.show()

func on_quit_button_pressed():
	get_tree().quit()
