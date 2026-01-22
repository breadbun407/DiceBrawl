extends Node

var humans_stats: EntityStats = load("res://player/stats/humans.tres")

func upgrade_clicked(upgrade_name: String, current_level: int) -> void:
	match upgrade_name:
		## General upgrades
		"hoover":
			print("activate hoover")
		"auto_roll":
			print("Auto roll d20")
		"extra_cash":
			print("Extra meta currency per win")

		## Human upgrades
		"human_upgrade_unit_tier":
			print("Upgrade human unit to " + str(current_level))
			humans_stats.current_unit_tier += 1
		"human_upgrade_max_hp":
			print("Upgrade human max hp to " + str(current_level))
			humans_stats.max_hp += 50
		"human_upgrade_dice_size":
			print("Upgrade human dice size to " + str(current_level))
			var dice_progression: Array = [4, 6, 8, 10, 12, 20]
			var current_index: int = dice_progression.find(humans_stats.damage_dice_size)
			if current_index >= 0 and current_index < dice_progression.size() - 1:
				humans_stats.damage_dice_size = dice_progression[current_index + 1]
			else:
				print("Already at max dice size!")
				return
		"human_upgrade_damage_modifier":
			print("Upgrade human damage modifier to " + str(current_level))
			humans_stats.damage_modifier += 10
		"human_upgrade_roll_modifier":
			print("Upgrade human roll modifier to " + str(current_level))
			humans_stats.roll_modifier += 1
		"human_upgrade_damage_dice_count":
			print("Upgrade human damage dice count to " + str(current_level))
			humans_stats.damage_dice_count += 1









		_:
			print("Upgrade not set in manager")
