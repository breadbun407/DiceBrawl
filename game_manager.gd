extends Node

signal damage_calculated(damage_amount, target)
signal souls_changed(amount)

var player_team = []
var dice_colours = ["red", "black", "blue"]
var dice_types = ["d4", "d6", "d8", "d10", "d12", "d20"]

var souls_total: int = 0

# Dictionary structure: dice_textures[colour][dice_type] = [texture_paths]
var dice_textures = {
	"black": {},
	"red": {},
	"blue": {}
}

var loaded_textures = {}

func _ready():
	_initialize_dice_textures()

func gain_souls(souls_reward):
	souls_total += souls_reward
	souls_changed.emit(souls_total)

func consume_souls(cost):
	souls_total -= cost
	souls_changed.emit(souls_total)

func _initialize_dice_textures():
	# Black dice
	dice_textures["black"]["d4"] = _generate_paths("d4", "black", 4)
	dice_textures["black"]["d6"] = _generate_paths("d6", "black", 6)
	dice_textures["black"]["d8"] = _generate_paths("d8", "black", 8)
	dice_textures["black"]["d10"] = _generate_paths("d10", "black", 10)
	dice_textures["black"]["d12"] = _generate_paths("d12", "black", 12)
	dice_textures["black"]["d20"] = _generate_paths("d20", "black", 20)

	# Red dice
	dice_textures["red"]["d4"] = _generate_paths("d4", "red", 4)
	dice_textures["red"]["d6"] = _generate_paths("d6", "red", 6)
	dice_textures["red"]["d8"] = _generate_paths("d8", "red", 8)
	dice_textures["red"]["d10"] = _generate_paths("d10", "red", 10)
	dice_textures["red"]["d12"] = _generate_paths("d12", "red", 12)
	dice_textures["red"]["d20"] = _generate_paths("d20", "red", 20)

	# Blue dice
	dice_textures["blue"]["d4"] = _generate_paths("d4", "blue", 4)
	dice_textures["blue"]["d6"] = _generate_paths("d6", "blue", 6)
	dice_textures["blue"]["d8"] = _generate_paths("d8", "blue", 8)
	dice_textures["blue"]["d10"] = _generate_paths("d10", "blue", 10)
	dice_textures["blue"]["d12"] = _generate_paths("d12", "blue", 12)
	dice_textures["blue"]["d20"] = _generate_paths("d20", "blue", 20)

func _generate_paths(dice_type: String, colour: String, num_faces: int) -> Array:
	var paths = []
	for i in range(1, num_faces + 1):
		var path = "res://dice/%s/%s/%s_%s_%d.png" % [dice_type, colour, dice_type, colour, i]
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
	var cache_key = colour + "_" + dice_type

	# Return cached if available
	if loaded_textures.has(cache_key):
		return loaded_textures[cache_key]

	# Load and cache
	var paths = get_dice_textures(dice_type, colour)
	var textures: Array[Texture2D] = []

	for path in paths:
		var texture = load(path)
		if texture:
			textures.append(texture)
		else:
			print("Warning: Failed to load texture: ", path)

	loaded_textures[cache_key] = textures
	return textures

func get_random_colour_textures(dice_type: String) -> Array:
	var colour = choose_a_dice_colour()
	return get_dice_textures(dice_type, colour)
