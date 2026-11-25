extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	if get_parent() is Node2D:
		if get_parent().flip_h:
			position.x = -abs(position.x)
		else:
			position.x = abs(position.x)
