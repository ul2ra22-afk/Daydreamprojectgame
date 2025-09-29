# Baby.gd
extends Area3D

# If you prefer signal-based hookup you can uncomment the signal line:
# signal picked_up(body)

func _ready():
	# connect the area overlap signal
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body):
	if body == null:
		return
	# only react when the player overlaps (player must be in group "player")
	if body.is_in_group("player"):
		# Option A (direct call): call player's handler (preferred for this simple setup)
		if body.has_method("on_baby_picked_up"):
			body.call("on_baby_picked_up")
		# Option B (signal): emit_signal("picked_up", body) and connect elsewhere
		# emit_signal("picked_up", body)

		# remove baby from the world now that it's picked up
		queue_free()
