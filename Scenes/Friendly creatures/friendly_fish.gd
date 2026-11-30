extends Node2D

@onready var sprite_2d: Sprite2D = $Sprite2D

var direction = 1
var speed = 30

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func flip_right():
	direction = 1
	sprite_2d.flip_h = false

func flip_left():
	direction = -1
	sprite_2d.flip_h = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += speed*delta*direction


func _on_right_area_body_entered(body: Node2D) -> void:
	flip_left()


func _on_left_area_body_entered(body: Node2D) -> void:
	flip_right()
