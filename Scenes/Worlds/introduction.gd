extends Node2D

@onready var cutscene: VideoStreamPlayer = $Control/Cutscene
@onready var label: Label = $Control/Label

var done = false

func play():
	cutscene.play()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	AudioManager.menu_music_stop()
	label.modulate.a = 0
	play()

func fade(delta):
	label.modulate.a += delta/5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_anything_pressed() and done:
		get_tree().change_scene_to_file("res://Scenes/Worlds/World_1.tscn")
	if Input.is_action_just_pressed("Escape"):
		get_tree().change_scene_to_file("res://Scenes/Menus/main_menu.tscn")
	if Input.is_action_just_pressed("Move_Right"):
		cutscene.speed_scale = 10
	if done:
		fade(delta)


func _on_cutscene_finished() -> void:
	cutscene.visible = false
	done = true
