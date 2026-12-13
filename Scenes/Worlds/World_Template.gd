extends Node2D

@onready var player_spawn_point: Node2D = $Player_Spawn_Point
@onready var menu_music: AudioStreamPlayer2D = %Menu_Music

@export var music: AudioStream
@export var world_text:String
@export var weapon: bool = false
@export var strong: bool = false
const SUBMARINE_SET = preload("res://Scenes/Characters/submarine_set.tscn")
const STRONG_SUBMARINE_SET = preload("uid://bbv7r7sy1oe00")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.menu_music_stop()
	AudioManager.background_music_play(music)
	if !strong:
		var player = SUBMARINE_SET.instantiate()
		add_child(player)
		player.get_child(0).position = player_spawn_point.position
		player.get_child(0).weapon = weapon
		player.get_child(1).visible = weapon
	elif strong:
		var player = STRONG_SUBMARINE_SET.instantiate()
		add_child(player)
		player.get_child(0).position = player_spawn_point.position

func escape():
	get_tree().change_scene_to_file("res://Scenes/Menus/Main Menu/main_menu.tscn")
	AudioManager.background_music_stop()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		escape()
