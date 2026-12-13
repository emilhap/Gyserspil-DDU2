extends Control

var look_scale = 0.03
var off_set: Vector2

@onready var point: Control = $TextureRect/Point
@onready var iris: TextureRect = $TextureRect/Iris

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	off_set = (get_global_mouse_position() - point.global_position)*look_scale
	iris.global_position = off_set
	
