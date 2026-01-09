extends Control

@onready var enemies_killed_label: Label = %EnemiesKilledLabel
@onready var souls_earned_label: Label = %SoulsEarnedLabel
@onready var crits_label: Label = %CritsLabel
@onready var fails_label: Label = %FailsLabel
@onready var restart_button: Button = %RestartButton
@onready var upgrades_button: Button = %UpgradesButton

func _ready() -> void:
	enemies_killed_label.text = "Enemies Killed: " + str(RunManager.enemies_killed)
	souls_earned_label.text = "Souls Earned: " + str(RunManager.souls_earned)
	crits_label.text = "Crits: " + str(RunManager.crits)
	fails_label.text = "Fails: " + str(RunManager.fails)

	restart_button.pressed.connect(on_restart_button_pressed)
	upgrades_button.pressed.connect(on_upgrades_button_pressed)

func on_restart_button_pressed():
	var main = get_tree().get_first_node_in_group("main")

	main.set_new_background()
	main.spawn_player()

	main.start_easy_combat()

	queue_free()

func on_upgrades_button_pressed():
	var canvas = get_tree().get_first_node_in_group("canvas")

	var meta_shop = load("res://UI/meta_shop.tscn").instantiate()
	canvas.add_child(meta_shop, true)

	queue_free()
