extends Node2D

@onready var player_spawn_point: Node2D = $Player_Spawn_Point

@export var under_water: bool = true
@export var weapon: bool = false
const SUBMARINE_SET = preload("res://Scenes/Characters/submarine_set.tscn")
const PLAYER_SET = preload("res://Scenes/Characters/Player_Set.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if under_water:
		var player = SUBMARINE_SET.instantiate()
		add_child(player)
		player.get_child(1).position = player_spawn_point.position
		player.get_child(1).weapon = weapon
		player.get_child(0).visible = weapon
		player.get_child(2).visible = weapon
	else:
		var player = PLAYER_SET.instantiate()
		add_child(player)
		player.get_child(0).position = player_spawn_point.position

func escape():
	get_tree().change_scene_to_file("res://Scenes/Menus/main_menu.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		escape()
