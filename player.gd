extends CharacterBody3D

@export var speed := 75
@export var mouse_sensitivity := 0.002
@export var look_smoothness := 12.0      # higher = snappier, lower = smoother
@export var move_smoothness := 8.0       # higher = snappier, lower = smoother
@onready var camera: Camera3D = $Camera3D

var target_rotation_x := 0.0  # desired pitch
var current_rotation_x := 0.0 # smoothed pitch

var target_velocity: Vector3 = Vector3.ZERO

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		# Horizontal rotation (yaw) → rotate body instantly
		rotate_y(-event.relative.x * mouse_sensitivity)

		# Vertical rotation (pitch) → store as target
		target_rotation_x -= event.relative.y * mouse_sensitivity
		target_rotation_x = clamp(target_rotation_x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta):
	# --- Smooth camera pitch ---
	current_rotation_x = lerp(current_rotation_x, target_rotation_x, delta * look_smoothness)
	camera.rotation.x = current_rotation_x

	# --- Get movement input ---
	var input_dir = Vector3.ZERO
	if Input.is_action_pressed("ui_up"):
		input_dir.z -= 1
	if Input.is_action_pressed("ui_down"):
		input_dir.z += 1
	if Input.is_action_pressed("ui_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("ui_right"):
		input_dir.x += 1

	# Convert input direction to local space
	input_dir = (transform.basis * input_dir).normalized()

	# Target velocity (ignoring Y for gravity/jumping support)
	target_velocity.x = input_dir.x * speed
	target_velocity.z = input_dir.z * speed
	target_velocity.y = velocity.y  # keep vertical component untouched

	# Smoothly move towards target velocity
	velocity = velocity.lerp(target_velocity, delta * move_smoothness)

	move_and_slide()

func _on_baby_cry_started() -> void:
	print("Baby started crying")

func _on_baby_cry_stopped() -> void:
	print("Baby stopped crying")
