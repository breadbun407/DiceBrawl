extends Node

func roll_d20(modifier: int = 0) -> Dictionary:
	return roll_dice(20, modifier)

func roll_d4(modifier: int = 0) -> Dictionary:
	return roll_dice(4, modifier)

func roll_d6(modifier: int = 0) -> Dictionary:
	return roll_dice(6, modifier)

func roll_d8(modifier: int = 0) -> Dictionary:
	return roll_dice(8, modifier)

func roll_d10(modifier: int = 0) -> Dictionary:
	return roll_dice(10, modifier)

func roll_d12(modifier: int = 0) -> Dictionary:
	return roll_dice(12, modifier)

func roll_dice(sides: int, modifier: int = 0) -> Dictionary:
	var natural: int = randi_range(1, sides)
	var total: int = natural + modifier

	return {
		"natural": natural,
		"modifier": modifier,
		"total": total,
		"is_crit": (sides == 20 and natural == 20),  # Only d20 has crits
		"is_fail": (sides == 20 and natural == 1),   # Only d20 has crit fails
		"dice_type": sides
	}

# Roll multiple dice (e.g., 2d6, 3d8)
func roll_multiple_dice(count: int, sides: int, modifier: int = 0) -> Dictionary:
	var rolls: Array = []
	var total: int = 0

	for i in range(count):
		var roll: int = randi_range(1, sides)
		rolls.append(roll)
		total += roll

	total += modifier

	return {
		"rolls": rolls,
		"modifier": modifier,
		"total": total,
		"dice_notation": str(count) + "d" + str(sides) + (("+" + str(modifier)) if modifier > 0 else ""),
		"dice_type": sides
	}
