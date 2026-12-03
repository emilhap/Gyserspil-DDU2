extends Area2D

@onready var point: Node2D = $Point

@export var damage: float
@export var SPEED = 10

var velocity: Vector2

func _ready() -> void:
	velocity = Vector2.from_angle(rotation)*SPEED

func _physics_process(delta: float) -> void:
	global_position += velocity


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("environment"):
		queue_free()
	if body.is_in_group("enemy"):
		body.on_hurt(damage,point.global_position)
		queue_free()
	if body.is_in_group("boss_segment"):
		queue_free()
