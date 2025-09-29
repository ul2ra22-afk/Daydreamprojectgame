extends Node3D

# -----------------------
# Configurable variables
# -----------------------
@export var speed := 2.0
@export var chase_range := 15.0
@export var scream_interval := 10.0
@export var fast_chase_delay := 50.0
@export var scream_sound: AudioStream

@export var player_path: NodePath  # Assign your Player node in the editor

# -----------------------
# Node references
# -----------------------
@onready var player = get_node_or_null(player_path)
@onready var scream_audio: AudioStreamPlayer3D = $AudioStreamPlayer3D

# -----------------------
# State variables
# -----------------------
var chasing := false
var scream_task_running := false

# -----------------------
# Ready
# -----------------------
func _ready():
	visible = false

# -----------------------
# Process
# -----------------------
func _process(delta):
	if not player or not chasing:
		return

	var direction = player.global_position - global_position
	var dist = direction.length()

	if dist <= chase_range:
		direction = direction.normalized()
		global_position += direction * speed * delta
		look_at(player.global_position, Vector3.UP)

# -----------------------
# Baby signals
# -----------------------
func on_baby_cry_started():
	visible = true
	chasing = true
	start_screaming()
	_make_monster_faster()

func on_baby_cry_stopped():
	chasing = false
	scream_task_running = false  # stops scream loop

# -----------------------
# Scream loop using await
# -----------------------
func start_screaming():
	if scream_task_running or not scream_sound:
		return
	scream_task_running = true
	scream_audio.stream = scream_sound
	_call_scream_loop()

func _call_scream_loop() -> void:
	while scream_task_running and chasing:
		if scream_audio:
			scream_audio.play()
		await get_tree().create_timer(scream_interval).timeout

# -----------------------
# Speed boost after delay
# -----------------------
func _make_monster_faster() -> void:
	await get_tree().create_timer(fast_chase_delay).timeout
	speed *= 2.5
