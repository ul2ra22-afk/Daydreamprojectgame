extends Control

@onready var subtitle: Label = $Label

func _ready() -> void:
	show_intro()

func show_intro() -> void:
	# Line 1
	subtitle.text = "You hit a tree while driving with your family"
	await get_tree().create_timer(3.0).timeout
	
		# Line 2
	subtitle.text = "You look around the crash site to find help"
	await get_tree().create_timer(3.0).timeout
	
	# End intro → go to main game scene
	get_tree().change_scene_to_file("res://ground.tscn")
