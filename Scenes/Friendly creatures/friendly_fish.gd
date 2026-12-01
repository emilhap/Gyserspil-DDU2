extends Node2D

@onready var timer: Timer = $Timer
@onready var sprite_2d: Sprite2D = $Sprite2D

var direction = 1
var speed = 30

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.wait_time = randi_range(5,15)
	timer.start()

func flip_right():
	timer.start()
	timer.wait_time = randi_range(7,13)
	direction = 1
	sprite_2d.flip_h = false

func flip_left():
	timer.start()
	timer.wait_time = randi_range(7,13)
	direction = -1
	sprite_2d.flip_h = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += speed*delta*direction


func _on_right_area_body_entered(body: Node2D) -> void:
	flip_left()


func _on_left_area_body_entered(body: Node2D) -> void:
	flip_right()


func _on_timer_timeout() -> void:
	timer.start()
	timer.wait_time = randi_range(5,15)
	if direction < 0:
		flip_right()
	else:
		flip_left()
