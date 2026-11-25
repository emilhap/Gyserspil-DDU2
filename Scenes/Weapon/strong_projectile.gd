extends Area2D

const SPEED = 10
var velocity: Vector2

func _ready() -> void:
	velocity = Vector2.from_angle(rotation)*SPEED

func _physics_process(delta: float) -> void:
	global_position += velocity


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("environment"):
		queue_free()
