extends CharacterBody3D

var Planet: Node3D
var NeckHinge: Node3D
var View: Camera3D

var forward_direction: Vector3
var last_up_direction: Vector3 = Vector3.UP
var horizontal_rotation: float = 0.0

var last_wish_dir
var mouse_captured: bool

var current_state: PlayerState = PlayerState.Idle

enum PlayerState {
	Idle = 0,
	Walking,
	Jumping
}

# Physical constants

const ACCEL := 10.0
const SPEED := 150.0
const JUMP_SPEED := 4.0
# Unit-less
const FRICTION := 3.0
const DRAG := 0.04

func get_speed() -> float:
	match current_state:
		PlayerState.Idle: return 0.0
		PlayerState.Walking: return SPEED
		PlayerState.Jumping: return 0.6
		_: return 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Planet = get_tree().root.find_child("Planet", true, false)
	NeckHinge = find_child("NeckHinge")
	View = find_child("View")
	forward_direction = self.basis * Vector3(0.0, 0.0, -1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		event = event as InputEventMouseButton
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed == true:
				mouse_captured = true
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				mouse_captured = false
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion:
		event = event as InputEventMouseMotion
		if mouse_captured:
			forward_direction = forward_direction.rotated(
				up_direction.normalized(), -event.screen_relative.x * 0.001
			)
			NeckHinge.rotation.x = clamp(
				NeckHinge.rotation.x - event.screen_relative.y * 0.001,
				-PI/2.0,
				PI/2.0
			)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# Calculate up direction relative to planet
	if Planet != null:
		up_direction = (self.global_position - Planet.global_position).normalized()
	
	# Determine our new forward direction.
	# We do this by determining how much of the forward vector is pointing
	# up, then subtracting that part to make the vector tangent to the
	# sphere.
	forward_direction -= up_direction * forward_direction.dot(up_direction)	
	
	# Calculate the right direction given the forward and up direction
	var right_direction := forward_direction.cross(up_direction).normalized()
	
	# Finally, determine our new bases given an up direction and forward
	# direction.
	basis = Basis(right_direction, up_direction, -forward_direction).orthonormalized()
	
	# Calculate player movement
	current_state = PlayerState.Idle
	
	# Determine the velocity's direction projected onto the tangent plane
	var tangent_velocity := velocity - up_direction * velocity.dot(up_direction)
	
	# Get player input
	var dir := Input.get_vector("game_left", "game_right", "game_down", "game_up")
	if dir != Vector2(0.0, 0.0): current_state = PlayerState.Walking
	# Convert to world space by using forward_direction and right_direction
	var wish_dir := right_direction * dir.x + forward_direction * dir.y
	# Ensure movement only occurs on tangent plane
	wish_dir = wish_dir.slide(up_direction).normalized()
	var new_tangent_velocity = wish_dir * SPEED * delta
	
	# Conserve vertical velocity
	var up_velocity := up_direction * velocity.dot(up_direction)
	
	# Jump
	if is_on_floor() and Input.is_action_just_pressed("game_jump"):
		up_velocity = up_direction * JUMP_SPEED
		current_state = PlayerState.Jumping
	
	# Set new velocity
	velocity = (
		# Apply smoothing from old tangent velocity to new one
		tangent_velocity.move_toward(new_tangent_velocity, ACCEL * delta) +
		up_velocity
	)
	
	# Apply gravity
	velocity += get_gravity() * delta
	
	move_and_slide()
