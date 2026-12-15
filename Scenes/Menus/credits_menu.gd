extends Node2D

@onready var camera_2d: Camera2D = $Camera2D

var camera_speed = 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.menu_music_play()
	BublleParticles.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	camera_2d.position.y += camera_speed*delta
	if Input.is_action_just_pressed("Escape"):
		get_tree().change_scene_to_file("res://Scenes/Menus/main_menu.tscn")
