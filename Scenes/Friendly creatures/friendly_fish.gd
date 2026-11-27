extends Node2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var ray_cast_2d_2: RayCast2D = $RayCast2D2

var direction = 1
var speed = 30

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func check_raycasts():
	if ray_cast_2d.is_colliding():
		direction = 1
		sprite_2d.flip_h = false
	if ray_cast_2d_2.is_colliding():
		direction = -1
		sprite_2d.flip_h = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position += speed*delta
