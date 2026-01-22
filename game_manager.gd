extends Node

#signal damage_calculated(damage_amount: int, target)
signal souls_changed(amount: int)

var player_team: Array = []
var dice_colours: Array = ["red_and_white", "green_and_white", "blue_and_white"]
var dice_types: Array = ["d4", "d6", "d8", "d10", "d12", "d20"]

var souls_total: int = 0

# Dictionary structure: dice_textures[colour][dice_type] = [texture_paths]
var dice_textures: Dictionary = {
	"green_and_white": {},
	"red_and_white": {},
	"blue_and_white": {}
}

var loaded_textures: Dictionary = {}

func _ready() -> void:
	_initialize_dice_textures()

func gain_souls(souls_reward: int) -> void:
	souls_total += souls_reward
	souls_changed.emit(souls_total)

func consume_souls(cost: int) -> void:
	souls_total -= cost
	souls_changed.emit(souls_total)

func _initialize_dice_textures() -> void:
	# Green dice
	dice_textures["green_and_white"]["d4"] = _generate_paths("d4", "green_and_white", 4)
	dice_textures["green_and_white"]["d6"] = _generate_paths("d6", "green_and_white", 6)
	dice_textures["green_and_white"]["d8"] = _generate_paths("d8", "green_and_white", 8)
	dice_textures["green_and_white"]["d10"] = _generate_paths("d10", "green_and_white", 10)
	dice_textures["green_and_white"]["d12"] = _generate_paths("d12", "green_and_white", 12)
	dice_textures["green_and_white"]["d20"] = _generate_paths("d20", "green_and_white", 20)

	# Red dice
	dice_textures["red_and_white"]["d4"] = _generate_paths("d4", "red_and_white", 4)
	dice_textures["red_and_white"]["d6"] = _generate_paths("d6", "red_and_white", 6)
	dice_textures["red_and_white"]["d8"] = _generate_paths("d8", "red_and_white", 8)
	dice_textures["red_and_white"]["d10"] = _generate_paths("d10", "red_and_white", 10)
	dice_textures["red_and_white"]["d12"] = _generate_paths("d12", "red_and_white", 12)
	dice_textures["red_and_white"]["d20"] = _generate_paths("d20", "red_and_white", 20)

	# Blue dice
	dice_textures["blue_and_white"]["d4"] = _generate_paths("d4", "blue_and_white", 4)
	dice_textures["blue_and_white"]["d6"] = _generate_paths("d6", "blue_and_white", 6)
	dice_textures["blue_and_white"]["d8"] = _generate_paths("d8", "blue_and_white", 8)
	dice_textures["blue_and_white"]["d10"] = _generate_paths("d10", "blue_and_white", 10)
	dice_textures["blue_and_white"]["d12"] = _generate_paths("d12", "blue_and_white", 12)
	dice_textures["blue_and_white"]["d20"] = _generate_paths("d20", "blue_and_white", 20)

func _generate_paths(dice_type: String, colour: String, num_faces: int) -> Array:
	var paths: Array = []
	for i in range(1, num_faces + 1):
		var path: String = "res://dice/3d/%s/%s_%s/%04d.png" % [dice_type, dice_type, colour, i]
		paths.append(path)
	return paths

func choose_a_dice_colour() -> String:
	return dice_colours.pick_random()

func get_dice_textures(dice_type: String, colour: String) -> Array:
	if dice_textures.has(colour) and dice_textures[colour].has(dice_type):
		return dice_textures[colour][dice_type]

	print("Warning: No textures found for %s %s" % [colour, dice_type])
	return []

# NEW: Get loaded Texture2D objects instead of paths
func get_loaded_textures(dice_type: String, colour: String) -> Array[Texture2D]:
	var cache_key: String = colour + "_" + dice_type

	# Return cached if available
	if loaded_textures.has(cache_key):
		return loaded_textures[cache_key]

	# Load and cache
	var paths: Array = get_dice_textures(dice_type, colour)
	var textures: Array[Texture2D] = []

	for path: String in paths:
		var texture: Resource = load(path)
		if texture:
			textures.append(texture)
		else:
			print("Warning: Failed to load texture: ", path)

	loaded_textures[cache_key] = textures
	return textures

func get_random_colour_textures(dice_type: String) -> Array:
	var colour: String = choose_a_dice_colour()
	return get_dice_textures(dice_type, colour)
