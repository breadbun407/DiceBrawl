extends Node2D
class_name Main

@onready var combat_engine: Node = $CombatEngine
@export var player_scene: PackedScene
@export var enemy_scene: PackedScene

@onready var player_container: Node2D = $PlayerContainer
@onready var enemy_container: Node2D = $EnemyContainer

@onready var player_pos_1: Marker2D = $PlayerPositions/PlayerPos1
@onready var player_pos_2: Marker2D = $PlayerPositions/PlayerPos2
@onready var player_pos_3: Marker2D = $PlayerPositions/PlayerPos3
@onready var player_pos_4: Marker2D = $PlayerPositions/PlayerPos4

@onready var enemy_pos_1: Marker2D = $EnemyPositions/EnemyPos1
@onready var enemy_pos_2: Marker2D = $EnemyPositions/EnemyPos2
@onready var enemy_pos_3: Marker2D = $EnemyPositions/EnemyPos3
@onready var enemy_pos_4: Marker2D = $EnemyPositions/EnemyPos4

@onready var background_texture: TextureRect = $BackgroundTexture

var background_images := [
	"res://assets/backgrounds/bob_ross.png",
	"res://assets/backgrounds/fields.png",
	"res://assets/backgrounds/monoliths.png",
	"res://assets/backgrounds/mountain.png",
	"res://assets/backgrounds/night.png",
	"res://assets/backgrounds/seaside.png",
	"res://assets/backgrounds/sky.png",
	"res://assets/backgrounds/tree.png",
]

var dice_display_scene := preload("res://dice_display.tscn")

enum EnemyTier { WEAK, NORMAL, STRONG, ELITE }

var player_positions := []
var enemy_positions := []

var dice_hoover_scene := preload("uid://bo2lkuosxmbbu")
var dice_hoover: bool = true


func _ready() -> void:
	player_positions = [
	player_pos_1,
	player_pos_2,
	player_pos_3,
	player_pos_4
	]
	enemy_positions = [
	enemy_pos_1,
	enemy_pos_2,
	enemy_pos_3,
	enemy_pos_4
	]
	set_new_background()
	spawn_player()

	start_easy_combat()
	#start_random_combat()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		get_tree().quit()

func set_new_background() -> void:
	var rand_index := randi_range(0, background_images.size() - 1)
	var random_texture: String = background_images[rand_index]
	background_texture.texture = load(random_texture)

func spawn_player() -> void:
	var player_team := GameManager.player_team
	if player_team.is_empty():
		player_team = ["humans", "humans2", "humans3", "humans4"]
	var count: int = 0
	for player_type: String in player_team:

		var player: Player = player_scene.instantiate()

		# Get stats based on type
		var stats_path := "res://player/stats/" + player_type + ".tres"
		player.stats = load(stats_path)

		player_container.add_child(player, true)

		# Visual indicators based on tier
		#apply_tier_visuals(player, tier)

		player.dice_display.player_node = player
		player.dice_display.dice_boundary = get_tree().get_first_node_in_group("dice_player_boundary")
		player.dice_display.all_board_boundary = get_tree().get_first_node_in_group("dice_all_boundary")

		player.global_position = player_positions[count].global_position
		count += 1

func set_cooldown() -> void:
	var players := get_tree().get_nodes_in_group("player")
	var enemies := get_tree().get_nodes_in_group("enemies")

	for player: Player in players:
		player.dice_display.is_rolling = true
		player.dice_display.cooldown_timer.wait_time = 1
		player.dice_display.set_to_disabled()
		player.dice_display.cooldown_timer.start()

	for enemy: Enemy in enemies:
		enemy.dice_display.is_rolling = true
		enemy.dice_display.cooldown_timer.wait_time = 1
		enemy.dice_display.set_to_disabled()
		enemy.dice_display.cooldown_timer.start()

func start_easy_combat() -> void:
	var num_enemies := randi_range(2, 2)
	var enemy_tier := EnemyTier.WEAK

	for i in range(num_enemies):
		spawn_enemy_with_tier(i, enemy_tier)

	# Wait one frame for all enemies to be added to scene tree
	await get_tree().process_frame

	# Now initialize combat
	combat_engine.gather_players()
	combat_engine.gather_enemies()
	combat_engine.combat_active = true

	print("Combat started with ", num_enemies, " enemies!")

	set_cooldown()

func start_random_combat() -> void:
	var num_enemies := randi_range(2, 4)
	var encounter_difficulty := calculate_encounter_difficulty(num_enemies)

	for i in range(num_enemies):
		var tier := roll_enemy_tier(encounter_difficulty)
		spawn_enemy_with_tier(i, tier)

	# Wait one frame for all enemies to be added to scene tree
	await get_tree().process_frame

	# Now initialize combat
	combat_engine.gather_players()
	combat_engine.gather_enemies()
	combat_engine.combat_active = true

	print("Combat started with ", num_enemies, " enemies!")

	set_cooldown()

func calculate_encounter_difficulty(num_enemies: int) -> float:
	# More enemies = individually weaker
	match num_enemies:
		1: return 1.5  # Boss fight
		2: return 1.2
		3: return 1.0
		4: return 0.8  # Swarm
		_: return 1.0

func roll_enemy_tier(difficulty_multiplier: float) -> EnemyTier:
	var roll := randf()

	# Adjust probabilities based on difficulty
	if roll < 0.4 * difficulty_multiplier:
		return EnemyTier.WEAK
	elif roll < 0.7 * difficulty_multiplier:
		return EnemyTier.NORMAL
	elif roll < 0.9 * difficulty_multiplier:
		return EnemyTier.STRONG
	else:
		return EnemyTier.ELITE

func spawn_enemy_with_tier(index: int, tier: EnemyTier) -> void:
	var enemy: Enemy = enemy_scene.instantiate()

	enemy_container.add_child(enemy, true)

	# Generate stats based on tier
	var stats := generate_stats_for_tier(tier)

	# Apply stats to enemy
	enemy.stats = stats.duplicate()
	enemy.stats.initialize()

	# Visual indicators based on tier
	apply_tier_visuals(enemy, tier)

	enemy.dice_display.enemy_node = enemy
	enemy.dice_display.dice_boundary = get_tree().get_first_node_in_group("dice_enemy_boundary")
	enemy.dice_display.all_board_boundary = get_tree().get_first_node_in_group("dice_all_boundary")

	enemy.global_position = enemy_positions[index].global_position

	var selection_shader := load("res://assets/shaders/selected.tres")
	enemy.sprite.material = selection_shader.duplicate()

func generate_stats_for_tier(tier: EnemyTier) -> EntityStats:
	var stats := EntityStats.new()
	var goblin_stats := load("res://player/stats/goblins.tres")

	match tier:
		EnemyTier.WEAK:
			goblin_stats.max_hp = randi_range(30, 60)
			goblin_stats.damage_dice_count = 1
			goblin_stats.damage_dice_size = [4, 6, 8, 10, 12].pick_random()
			goblin_stats.damage_modifier = randi_range(0, 2)
			goblin_stats.roll_modifier = randi_range(0, 2)
			goblin_stats.unit_types[1] = load("res://goblins/goblin_scout.tscn")
			goblin_stats.unit_types[2] = load("res://goblins/big_goblin.tscn")

		EnemyTier.NORMAL:
			stats.max_hp = randi_range(60, 100)
			stats.damage_dice_count = randi_range(1, 2)
			stats.damage_dice_size = [6, 8].pick_random()
			stats.damage_modifier = randi_range(2, 4)
			stats.roll_modifier = randi_range(2, 4)

		EnemyTier.STRONG:
			stats.max_hp = randi_range(100, 150)
			stats.damage_dice_count = randi_range(2, 3)
			stats.damage_dice_size = [8, 10].pick_random()
			stats.damage_modifier = randi_range(4, 6)
			stats.roll_modifier = randi_range(4, 6)

		EnemyTier.ELITE:
			stats.max_hp = randi_range(150, 250)
			stats.damage_dice_count = randi_range(3, 4)
			stats.damage_dice_size = [10, 12].pick_random()
			stats.damage_modifier = randi_range(6, 10)
			stats.roll_modifier = randi_range(6, 8)

	stats.initialize()
	return goblin_stats

func apply_tier_visuals(enemy: Node, tier: EnemyTier) -> void:
	if not enemy.has_node("Sprite2D"):
		return

	var sprite := enemy.get_node("Sprite2D")

	match tier:
		EnemyTier.WEAK:
			sprite.modulate = Color(0.8, 0.8, 0.8)  # Gray
			#sprite.scale = Vector2(0.8, 0.8)  # Smaller
		EnemyTier.NORMAL:
			sprite.modulate = Color.WHITE
			#sprite.scale = Vector2(1.0, 1.0)
		EnemyTier.STRONG:
			sprite.modulate = Color(1.2, 0.9, 0.7)  # Orange tint
			#sprite.scale = Vector2(1.2, 1.2)  # Bigger
		EnemyTier.ELITE:
			sprite.modulate = Color(1.3, 0.7, 0.7)  # Red tint
			#sprite.scale = Vector2(1.5, 1.5)  # Much bigger
			# Add glow effect if available
			if enemy.has_node("Glow"):
				enemy.get_node("Glow").visible = true
