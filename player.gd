extends Node2D
class_name Player

signal souls_changed(current, banked)
signal player_died(lost_souls)
signal health_changed(amount)
signal died(player)

@export var stats: EntityStats

@onready var dice_display: DiceDisplay = $DiceDisplay
@onready var sprite: Sprite2D = $Sprite2D

var player_type: String = ""

# Souls-like Currency Logic
var banked_souls: int = 1000  # Safe at Bonfire
var carried_souls: int = 0 # Lost on death

func _ready():
	stats.initialize()
	add_to_group("player")
	stats.damage_modifier = 50

	sprite.texture = stats.race_structure

	await get_tree().process_frame

func take_damage(amount: int):
	stats.current_hp -= amount
	#print(str(name) + " took " + str(amount) + " damage. HP: " + str(stats.current_hp))
	health_changed.emit(amount)
	if stats.current_hp <= 0:
		died.emit(self)

# --- Reward Logic ---
func gain_souls(amount: int):
	carried_souls += amount
	souls_changed.emit(carried_souls, banked_souls)

# --- Risk/Loss Logic ---
func on_death():
	var lost = carried_souls
	carried_souls = 0

	player_died.emit(lost)

func rest_at_bonfire():
	banked_souls += carried_souls
	carried_souls = 0
	stats.current_hp = stats.max_hp # Full heal
	souls_changed.emit(carried_souls, banked_souls)
