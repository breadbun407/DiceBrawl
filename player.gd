extends Node2D
class_name Player

signal souls_changed(current: int, banked: int)
signal player_died(lost_souls: int)
signal health_changed(amount: int)
signal died(player: Player)

@export var stats: EntityStats
@export var player_name: String = "Default Player"

@onready var dice_display: DiceDisplay = $DiceDisplay
@onready var sprite: Sprite2D = $Sprite2D

var player_type: String = ""

# Souls-like Currency Logic
var banked_souls: int = 1000  # Safe at Bonfire
var carried_souls: int = 0 # Lost on death

func _ready() -> void:
	stats.initialize()
	add_to_group("player")
	stats.damage_modifier = 50

	sprite.texture = stats.race_structure

	await get_tree().process_frame

func take_damage(amount: int) -> void:
	stats.current_hp -= amount
	#print(str(name) + " took " + str(amount) + " damage. HP: " + str(stats.current_hp))
	health_changed.emit(amount)
	if stats.current_hp <= 0:
		died.emit(self)

# --- Reward Logic ---
func gain_souls(amount: int) -> void:
	carried_souls += amount
	souls_changed.emit(carried_souls, banked_souls)

# --- Risk/Loss Logic ---
func on_death() -> void:
	var lost: int = carried_souls
	carried_souls = 0

	player_died.emit(lost)

func rest_at_bonfire() -> void:
	banked_souls += carried_souls
	carried_souls = 0
	stats.current_hp = stats.max_hp # Full heal
	souls_changed.emit(carried_souls, banked_souls)
