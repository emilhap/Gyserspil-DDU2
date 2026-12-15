extends Node2D

@onready var menu_music: AudioStreamPlayer2D = %Menu_Music

func _ready() -> void:
	BublleParticles.visible = false
	if !AudioManager.menu_music.playing:
		AudioManager.menu_music_play()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		get_tree().quit()
