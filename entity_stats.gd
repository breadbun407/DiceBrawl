extends Resource
class_name EntityStats

@export var race_type: String = "Race Type"
@export var unit_types: Dictionary[int, PackedScene] = {}
@export var current_unit_tier: int = 1
@export var race_structure: Texture

@export var max_hp: int = 100

@export var damage_dice_count: int = 1  # Base number of dice
@export var damage_dice_size: int = 6   # Dice size (e.g., d6)
@export var damage_modifier: int = 3    # Flat bonus

# Attack Roll Modifier
@export var roll_modifier: int = 2

# Runtime tracking
var current_hp: int

func initialize() -> void:
	current_hp = max_hp

func is_alive() -> bool:
	return current_hp > 0

func get_damage_notation() -> String:
	if damage_modifier > 0:
		return str(damage_dice_count) + "d" + str(damage_dice_size) + "+" + str(damage_modifier)
	elif damage_modifier < 0:
		return str(damage_dice_count) + "d" + str(damage_dice_size) + str(damage_modifier)
	else:
		return str(damage_dice_count) + "d" + str(damage_dice_size)

func get_bonus_dice_from_d20(d20_roll: int) -> int:
	if d20_roll == 20:  # Natural 20
		return damage_dice_count + 2 # Double your dice! (add same amount as base)
	elif d20_roll >= 18:  # Great roll
		return max(1, damage_dice_count / 2)  # +50% dice (rounded down, min 1)
	elif d20_roll >= 15:  # Good roll
		return 1  # +1 die
	elif d20_roll >= 10:  # Average
		return 0  # No bonus
	elif d20_roll >= 5:  # Below average
		return 0  # No bonus (you always get base dice)
	elif d20_roll == 1:  # Natural 1
		return -max(1, damage_dice_count / 2)  # Lose half your dice (min -1)
	else:  # Low roll (2-4)
		return 0  # No bonus, no penalty
