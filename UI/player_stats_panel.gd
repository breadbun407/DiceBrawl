extends Panel

@export var stats_label_scene: PackedScene
@export var stats_button_scene: PackedScene
@export var base_soul_price: int = 50

# Set individual max upgrades for each stat
@export var max_hp_upgrades: int = 10
@export var max_damage_dice_count_upgrades: int = 5
@export var max_damage_dice_size_upgrades: int = 4
@export var max_damage_modifier_upgrades: int = 10

@onready var stats_vbox_container: VBoxContainer = %StatsVboxContainer

var max_hp_label
var damage_dice_count_label
var damage_dice_size_label
var damage_modifier_label

var upgrade_max_hp_button
var upgrade_damage_dice_count_button
var upgrade_damage_dice_size_button
var upgrade_damage_modifier_button

# Track number of upgrades purchased
var upgrade_counts = {
	"max_hp": 0,
	"damage_dice_count": 0,
	"damage_dice_size": 0,
	"damage_modifier": 0
}

var current_stats: EntityStats

func get_max_upgrades(stat_name: String) -> int:
	match stat_name:
		"max_hp":
			return max_hp_upgrades
		"damage_dice_count":
			return max_damage_dice_count_upgrades
		"damage_dice_size":
			return max_damage_dice_size_upgrades
		"damage_modifier":
			return max_damage_modifier_upgrades
	return 10  # fallback

func get_upgrade_cost(stat_name: String) -> int:
	var count = upgrade_counts[stat_name]
	var max_upgrades = get_max_upgrades(stat_name)

	# Calculate scaling factor based on stat's specific max_upgrades
	# More max upgrades = gentler scaling, fewer = steeper scaling
	var scaling = 1.0 + (float(count) / float(max_upgrades))

	return int(base_soul_price * scaling)

func can_upgrade(stat_name: String) -> bool:
	return upgrade_counts[stat_name] < get_max_upgrades(stat_name)

func connect_buttons():
	upgrade_max_hp_button.pressed.connect(on_upgrade_button_pressed.bind("max_hp"))
	upgrade_damage_dice_count_button.pressed.connect(on_upgrade_button_pressed.bind("damage_dice_count"))
	upgrade_damage_dice_size_button.pressed.connect(on_upgrade_button_pressed.bind("damage_dice_size"))
	upgrade_damage_modifier_button.pressed.connect(on_upgrade_button_pressed.bind("damage_modifier"))

func populate_stats(stats: EntityStats):
	for child in stats_vbox_container.get_children():
		child.queue_free()

	current_stats = stats
	create_labels()
	connect_buttons()

	max_hp_label.text = "Max HP: " + str(stats.max_hp)
	damage_dice_count_label.text = "Damage Dice: " + str(stats.damage_dice_count)
	damage_dice_size_label.text = "Dice Type: D" + str(stats.damage_dice_size)
	damage_modifier_label.text = "Damage Modifier: +" + str(stats.damage_modifier)

	# Update button texts with costs and upgrade counts
	var hp_cost = get_upgrade_cost("max_hp")
	var dice_count_cost = get_upgrade_cost("damage_dice_count")
	var dice_size_cost = get_upgrade_cost("damage_dice_size")
	var modifier_cost = get_upgrade_cost("damage_modifier")

	if can_upgrade("max_hp"):
		upgrade_max_hp_button.text = "Increase Max HP by " + str(stats.max_hp / 2) + " for " + str(hp_cost) + " souls (" + str(upgrade_counts["max_hp"]) + "/" + str(max_hp_upgrades) + ")"
		upgrade_max_hp_button.disabled = false
	else:
		upgrade_max_hp_button.text = "Max HP Maxed Out! (" + str(upgrade_counts["max_hp"]) + "/" + str(max_hp_upgrades) + ")"
		upgrade_max_hp_button.disabled = true

	if can_upgrade("damage_dice_count"):
		upgrade_damage_dice_count_button.text = "Increase Damage Dice Count by 1 for " + str(dice_count_cost) + " souls (" + str(upgrade_counts["damage_dice_count"]) + "/" + str(max_damage_dice_count_upgrades) + ")"
		upgrade_damage_dice_count_button.disabled = false
	else:
		upgrade_damage_dice_count_button.text = "Damage Dice Count Maxed Out! (" + str(upgrade_counts["damage_dice_count"]) + "/" + str(max_damage_dice_count_upgrades) + ")"
		upgrade_damage_dice_count_button.disabled = true

	if can_upgrade("damage_dice_size"):
		var dice_progression = [4, 6, 8, 10, 12, 20]
		var current_index = dice_progression.find(stats.damage_dice_size)
		if current_index >= 0 and current_index < dice_progression.size() - 1:
			upgrade_damage_dice_size_button.text = "Upgrade Dice Type for " + str(dice_size_cost) + " souls (" + str(upgrade_counts["damage_dice_size"]) + "/" + str(max_damage_dice_size_upgrades) + ")"
			upgrade_damage_dice_size_button.disabled = false
		else:
			upgrade_damage_dice_size_button.text = "Dice Type Maxed Out! (" + str(upgrade_counts["damage_dice_size"]) + "/" + str(max_damage_dice_size_upgrades) + ")"
			upgrade_damage_dice_size_button.disabled = true
	else:
		upgrade_damage_dice_size_button.text = "Dice Type Maxed Out! (" + str(upgrade_counts["damage_dice_size"]) + "/" + str(max_damage_dice_size_upgrades) + ")"
		upgrade_damage_dice_size_button.disabled = true

	if can_upgrade("damage_modifier"):
		upgrade_damage_modifier_button.text = "Increase Damage Modifier by 1 for " + str(modifier_cost) + " souls (" + str(upgrade_counts["damage_modifier"]) + "/" + str(max_damage_modifier_upgrades) + ")"
		upgrade_damage_modifier_button.disabled = false
	else:
		upgrade_damage_modifier_button.text = "Damage Modifier Maxed Out! (" + str(upgrade_counts["damage_modifier"]) + "/" + str(max_damage_modifier_upgrades) + ")"
		upgrade_damage_modifier_button.disabled = true

func create_labels():
	max_hp_label = stats_label_scene.instantiate()
	damage_dice_count_label = stats_label_scene.instantiate()
	damage_dice_size_label = stats_label_scene.instantiate()
	damage_modifier_label = stats_label_scene.instantiate()

	upgrade_max_hp_button = stats_button_scene.instantiate()
	upgrade_damage_dice_count_button = stats_button_scene.instantiate()
	upgrade_damage_dice_size_button = stats_button_scene.instantiate()
	upgrade_damage_modifier_button = stats_button_scene.instantiate()

	stats_vbox_container.add_child(max_hp_label, true)
	stats_vbox_container.add_child(upgrade_max_hp_button, true)
	stats_vbox_container.add_child(damage_dice_count_label, true)
	stats_vbox_container.add_child(upgrade_damage_dice_count_button, true)
	stats_vbox_container.add_child(damage_dice_size_label, true)
	stats_vbox_container.add_child(upgrade_damage_dice_size_button, true)
	stats_vbox_container.add_child(damage_modifier_label, true)
	stats_vbox_container.add_child(upgrade_damage_modifier_button, true)

func on_upgrade_button_pressed(stat_name: String):
	if not current_stats:
		print("No stats loaded!")
		return

	# Check if max upgrades reached
	if not can_upgrade(stat_name):
		print("Already at max upgrades for ", stat_name)
		return

	var cost = get_upgrade_cost(stat_name)
	var player = get_tree().get_first_node_in_group("player")

	if not player or player.banked_souls < cost:
		print("Not enough souls! Need ", cost)
		return

	# Apply upgrade based on stat name
	match stat_name:
		"max_hp":
			var increase = current_stats.max_hp / 2
			current_stats.max_hp += increase
			current_stats.current_hp += increase
			max_hp_label.text = "Max HP: " + str(current_stats.max_hp)

		"damage_dice_count":
			current_stats.damage_dice_count += 1
			damage_dice_count_label.text = "Damage Dice: " + str(current_stats.damage_dice_count)

		"damage_dice_size":
			var dice_progression = [4, 6, 8, 10, 12, 20]
			var current_index = dice_progression.find(current_stats.damage_dice_size)
			if current_index >= 0 and current_index < dice_progression.size() - 1:
				current_stats.damage_dice_size = dice_progression[current_index + 1]
				damage_dice_size_label.text = "Dice Type: D" + str(current_stats.damage_dice_size)
			else:
				print("Already at max dice size!")
				return

		"damage_modifier":
			current_stats.damage_modifier += 1
			damage_modifier_label.text = "Damage Modifier: +" + str(current_stats.damage_modifier)

	# Deduct souls and increment counter
	player.banked_souls -= cost
	upgrade_counts[stat_name] += 1

	# Refresh button texts
	populate_stats(current_stats)

	var max_for_stat = get_max_upgrades(stat_name)
	print("Upgraded ", stat_name, "! (", upgrade_counts[stat_name], "/", max_for_stat, ")")

# Optional: Save/load functions
func save_upgrade_data() -> Dictionary:
	return {
		"counts": upgrade_counts.duplicate()
	}

func load_upgrade_data(data: Dictionary):
	if data.has("counts"):
		upgrade_counts = data["counts"]
