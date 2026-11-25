extends CharacterBody2D

@onready var submarine: CharacterBody2D = $"."

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var immunity_timer: Timer = $Immunity_Timer
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var player: CharacterBody2D

var target: CharacterBody2D = null

@export var speed: float = 75
@export var acceleration: float = 4
@export var push_velocity = 200
@export var stunnable = true
@export var health:float = 10
@export var trackable = true
@export var damage = 1

var aggravated = false

func _ready() -> void:
	pass

func die():
	queue_free()

func on_hurt(damage, point: Vector2):
	print(aggravated)
	aggravated = true
	target = player
	gpu_particles_2d.global_position = point
	gpu_particles_2d.emitting = true
	health -= damage
	if health <= 0:
		die()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if target:
		var direction := global_position.direction_to(target.global_position)
		velocity = velocity.move_toward(direction * speed, acceleration)
	else:
		velocity = velocity.move_toward(Vector2(0,0), acceleration)
	
	move_and_slide()

# These two functions are for the DETECTION AREA
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target and !aggravated:
		target = null


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hurt(damage)
		velocity -= global_position.direction_to(body.global_position).normalized()*push_velocity
