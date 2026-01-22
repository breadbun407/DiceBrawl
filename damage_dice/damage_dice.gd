extends Node2D
class_name DamageDie

signal settled
signal clicked
signal cleaned(die: DamageDie)

var velocity: Vector2 = Vector2.ZERO
var angular_velocity: float = 0.0
var dice_type: int = 6
var textures: Array[Texture2D] = []
var boundary: Rect2
var result: int = 0
var is_settled: bool = false
var is_thrown_at_target: bool = false
var finished_attack: bool = false
var target_pos: Vector2
var can_be_clicked: bool = false
var roll_id: int = -1  # Which roll this die belongs to
var assigned_target: Node = null  # Each die remembers its target

var enemy_dice: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var click_area: Area2D = $ClickArea
@onready var collision_shape: CollisionShape2D = $ClickArea/CollisionShape2D
@onready var clickable_crosshair: Sprite2D = $ClickableCrosshair
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var finished_timer: Timer = $FinishedTimer

var friction: float = 0.98
var bounce_damping: float = 0.7
var settle_threshold: float = 50.0

func _ready() -> void:
	add_to_group("damage_dice")
	result = randi_range(1, dice_type)

	finished_timer.timeout.connect(on_finished_timer_timeout)

	# Setup click detection
	if click_area:
		click_area.input_event.connect(_on_input_event)

func setup_with_result(die_type: int, die_textures: Array[Texture2D], predetermined_result: int, is_enemy: bool) -> void:
	dice_type = die_type
	textures = die_textures
	result = predetermined_result
	enemy_dice = is_enemy

	if textures.size() > 0:
		sprite.texture = textures.pick_random()
	#if enemy_dice:
		#sprite.modulate = Color(0.5, 0.5, 0.5)

func throw(initial_velocity: Vector2, throw_boundary: Rect2) -> void:
	is_settled = false
	velocity = initial_velocity
	angular_velocity = randf_range(-10, 10)
	boundary = throw_boundary
	can_be_clicked = false

func throw_at_target(target_position: Vector2, speed: float = 600.0) -> void:
	is_settled = false

	# Calculate direction and velocity towards target
	var direction: Vector2 = (target_position - global_position).normalized()
	velocity = direction * speed

	angular_velocity = randf_range(-15, 15)
	is_thrown_at_target = true
	target_pos = target_position
	#boundary = throw_boundary
	can_be_clicked = false


func _process(delta: float) -> void:
	if can_be_clicked:
		clickable_crosshair.show()
		animation_player.play("clickable")
	else:
		animation_player.stop()
		clickable_crosshair.hide()

	if is_settled:
		return

	# Thrown at target behavior (goblin throw)
	if is_thrown_at_target:
		position += velocity * delta
		sprite.rotation += angular_velocity * delta

		# Apply friction
		velocity *= friction
		angular_velocity *= friction

		# Add steering/homing toward target
		var distance_to_target: float = global_position.distance_to(target_pos)
		if distance_to_target > 15:  # Only steer if not at target yet
			var direction_to_target: Vector2 = (target_pos - global_position).normalized()
			var steering_strength: float = 1000.0  # Adjust this for more/less curve
			velocity += direction_to_target * steering_strength * delta

			# Optional: Cap velocity so it doesn't speed up too much
			var max_speed: float = 700.0
			if velocity.length() > max_speed:
				velocity = velocity.normalized() * max_speed

		# Boundary collision
		handle_boundary_collision()

		# Force settle when dice reaches near target area OR velocity is low
		if distance_to_target < 15 or velocity.length() < settle_threshold:
			finished_attack = true
			settle()
			finished_timer.start()
			return

		# Change texture while rolling
		if randf() < 0.3 and textures.size() > 0:
			sprite.texture = textures.pick_random()
		return

	# Normal table physics
	position += velocity * delta
	sprite.rotation += angular_velocity * delta

	# Apply friction
	velocity *= friction
	angular_velocity *= friction

	# Boundary collision
	handle_boundary_collision()

	# Change texture while rolling
	if velocity.length() > settle_threshold:
		if randf() < 0.3 and textures.size() > 0:
			sprite.texture = textures.pick_random()
	else:
		settle()



func handle_boundary_collision() -> void:
	var _hit_boundary: bool = false

	# Convert global position for boundary checking
	var current_global_pos: Vector2 = global_position

	# Left/Right walls
	if current_global_pos.x < boundary.position.x:
		global_position.x = boundary.position.x
		velocity.x = abs(velocity.x) * bounce_damping
		_hit_boundary = true
	elif current_global_pos.x > boundary.position.x + boundary.size.x:
		global_position.x = boundary.position.x + boundary.size.x
		velocity.x = -abs(velocity.x) * bounce_damping
		_hit_boundary = true

	# Top/Bottom walls
	if current_global_pos.y < boundary.position.y:
		global_position.y = boundary.position.y
		velocity.y = abs(velocity.y) * bounce_damping
		_hit_boundary = true
	elif current_global_pos.y > boundary.position.y + boundary.size.y:
		global_position.y = boundary.position.y + boundary.size.y
		velocity.y = -abs(velocity.y) * bounce_damping
		_hit_boundary = true

func settle() -> void:
	if is_settled:
		return

	is_settled = true
	velocity = Vector2.ZERO
	angular_velocity = 0.0
	is_thrown_at_target = false

	# Show final result
	if textures.size() >= result:
		sprite.texture = textures[result - 1]

	# Snap rotation
	sprite.rotation = round(sprite.rotation / (PI/2)) * (PI/2)

	## Small bounce effect
	#var tween = create_tween()
	#tween.tween_property(sprite, "scale", sprite.scale * 1.2, 0.1)
	#tween.tween_property(sprite, "scale", sprite.scale, 0.1)

	# Enable clicking after settling
	if not enemy_dice and not finished_attack:
		can_be_clicked = true

	sprite.rotation = 0

	settled.emit()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if can_be_clicked and is_settled:
				click_die()

func click_die() -> void:
	clicked.emit()
	can_be_clicked = false  # Prevent double-click
	get_viewport().set_input_as_handled()  # Stop event propagation!

func on_finished_timer_timeout() -> void:
	safe_free()

func get_result() -> int:
	return result

var is_being_freed: bool = false  # Flag to prevent race conditions

func safe_free() -> void:
	if is_being_freed:
		return
	is_being_freed = true
	cleaned.emit(self)
	queue_free()
