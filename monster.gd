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
@export var end_scene_path: String = "res://endtscn.tscn"  # Scene to switch after 20 sec

# -----------------------
# Node references
# -----------------------
@onready var player: Node3D = get_node_or_null(player_path)
@onready var scream_audio: AudioStreamPlayer3D = $AudioStreamPlayer3D

# -----------------------
# State variables
# -----------------------
var chasing := false
var scream_timer := 0.0
var speed_timer := 0.0
var scene_timer := 0.0
var scream_task_running := false
var speed_boosted := false
var scene_started := false

# -----------------------
# Ready
# -----------------------
func _ready():
	visible = false
	scream_timer = scream_interval
	speed_timer = fast_chase_delay
	scene_timer = 20.0  # countdown to switch scene

# -----------------------
# Process
# -----------------------
func _process(delta):
	if not player or not chasing:
		return

	# -----------------------
	# Move towards player
	# -----------------------
	var direction = player.global_position - global_position
	var dist = direction.length()

	if dist <= chase_range:
		direction = direction.normalized()
		global_position += direction * speed * delta
		look_at(player.global_position, Vector3.UP)

	# -----------------------
	# Handle screaming
	# -----------------------
	if scream_sound and chasing:
		scream_timer -= delta
		if scream_timer <= 0.0:
			scream_audio.stream = scream_sound
			scream_audio.play()
			scream_timer = scream_interval

	# -----------------------
	# Handle speed boost
	# -----------------------
	if not speed_boosted:
		speed_timer -= delta
		if speed_timer <= 0.0:
			speed *= 2.5
			speed_boosted = true

	# -----------------------
	# Handle scene switch after 20 seconds
	# -----------------------
	if chasing and not scene_started:
		scene_timer -= delta
		if scene_timer <= 0.0:
			scene_started = true
			get_tree().change_scene_to_file(end_scene_path)

# -----------------------
# Baby signals
# -----------------------
func on_baby_cry_started():
	visible = true
	chasing = true
	scream_task_running = true
	speed_boosted = false
	scream_timer = scream_interval
	speed_timer = fast_chase_delay
	scene_timer = 20.0
	scene_started = false

func on_baby_cry_stopped():
	chasing = false
	scream_task_running = false
