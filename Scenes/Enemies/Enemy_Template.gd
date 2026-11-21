extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var immunity_timer: Timer = $Immunity_Timer
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D


var target: CharacterBody2D = null

@export var speed: float = 75
@export var acceleration: float = 4
@export var push_velocity = 200
@export var stunnable = true
@export var health:float = 10
@export var trackable = true
@export var damage = 1


var immune = false

func _ready() -> void:
	pass

func die():
	queue_free()

func on_hurt(damage, point: Vector2):
	if !immune:
		gpu_particles_2d.global_position = point
		gpu_particles_2d.emitting = true
		animated_sprite_2d.self_modulate = Color(0.512, 0.109, 0.113)
		health -= damage
		if health <= 0:
			die()
	immunity_timer.start()
	immune = true
	

func _physics_process(delta: float) -> void:
	if target != null:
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
	if body == target:
		target = null


func _on_immunity_timer_timeout() -> void:
	immune = false
	animated_sprite_2d.self_modulate = Color(1, 1, 1)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hurt(damage)
		velocity -= global_position.direction_to(body.global_position).normalized()*push_velocity
