extends Area2D

@onready var nozzle: Node2D = $"../Submarine/Sprite/Harpoon/Nozzle"
@onready var harpoon: Node2D = $"../Submarine/Sprite/Harpoon"

var velocity: Vector2
var captured: bool = true
var seeking = false
@export var SPEED = 500.0
@export var damage = 5

@onready var point: Node2D = $Point

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	if !captured:
		position += velocity/60
	else:
		# Projektilets position og rotation opdateres til at matche
		# harpunen og rotationen
		global_position = nozzle.global_position
		global_rotation = harpoon.global_rotation


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("environment"):
		seeking = true
	if body.is_in_group("enemy") and !(captured or seeking):
			seeking = true
			body.on_hurt(damage, point.global_position)
