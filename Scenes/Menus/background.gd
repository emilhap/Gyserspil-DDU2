extends Control

var look_scale = 0.03
var offset: Vector2

@onready var point: Control = $TextureRect/Point
@onready var iris: TextureRect = $TextureRect/Iris

func _process(delta: float) -> void:
	offset = (get_global_mouse_position() - point.global_position)*look_scale
	iris.global_position = offset
