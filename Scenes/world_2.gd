extends Node2D

@onready var player_spawn_point: Node2D = $Player_Spawn_Point

@export var under_water: bool = false
@export var weapon: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	

func escape():
	get_tree().change_scene_to_file("res://Scenes/Menus/main_menu.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		escape()
