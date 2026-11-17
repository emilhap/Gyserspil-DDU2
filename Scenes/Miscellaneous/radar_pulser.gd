extends Node2D

@onready var area_2d: Area2D = $Area2D

const rotation_speed = deg_to_rad(80)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	area_2d.rotate(rotation_speed*delta)
