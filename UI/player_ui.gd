extends Control

@onready var souls_label: Label = %SoulsLabel
@onready var triumph_total_count_label: Label = %TriumphTotalCountLabel
@onready var triumph_count_label: Label = %TriumphCountLabel
@onready var triumph_abilities_vbox: VBoxContainer = %TriumphAbilitiesVbox

func _ready() -> void:
	GameManager.souls_changed.connect(on_souls_changed)
	RunManager.triumphs_gained.connect(on_triumph_changed)
	RunManager.triumphs_used.connect(on_triumph_used)

	souls_label.text = "Souls: " + str(GameManager.souls_total)
	triumph_total_count_label.text = "Triumphs total: " + str(RunManager.triumphs_total)
	triumph_count_label.text = "Triumphs remaining: " + str(RunManager.triumphs_total)

func on_souls_changed(new_total: int) -> void:
	souls_label.text = "Souls: " + str(new_total)

func on_triumph_changed(new_total: int) -> void:
	triumph_total_count_label.text = "Triumphs total: " + str(new_total)

func on_triumph_used(new_total: int) -> void:
	triumph_count_label.text = "Triumphs remaining: " + str(new_total)
