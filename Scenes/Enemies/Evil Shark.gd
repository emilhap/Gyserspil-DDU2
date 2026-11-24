extends CharacterBody2D
 
@onready var immunity_timer: Timer = $Immunity_Timer
@onready var tracking_area = $detection_area/enemy_tracking
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D

const just_hurt_start_speed = 15
 
@export var speed: float = 75
var target: CharacterBody2D = null
 
@export var stunnable = true
@export var health:float = 10
@export var acceleration: float = 4
@export var rotation_speed = 5
@export var damage = 1
@export var push_velocity = 200
@export var trackable = true
@export var just_hurt = 0
@export var just_hurt_speed = just_hurt_start_speed
var immune = false
 
func _ready() -> void:
	pass
 
func on_hurt(damage, point: Vector2):
	if !immune:
		gpu_particles_2d.global_position = point
		gpu_particles_2d.emitting = true
		sprite.self_modulate = Color(0.512, 0.109, 0.113)
		health -= damage
		if health <= 0:
			die()
	immunity_timer.start()
	immune = true

func die():
	queue_free()
 
func on_attack(damage):
	if !immune:
		health -= damage
		if health <= 0:
			die()
	immunity_timer.start()
	immune = true
 
func _physics_process(delta: float) -> void:
	if target != null:
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	#This is the rotation part
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if is_instance_valid(player):
		#Makes a vector towards the player
		var target_angle := global_position.direction_to(player.global_position).angle()
		#rotates the shark towards the player
		global_rotation = rotate_toward(global_rotation, target_angle, rotation_speed * delta)
		sprite.flip_v = cos(global_rotation) < 0
		
	if just_hurt > 0:
		var direction := global_position.direction_to(target.global_position)
		velocity = -direction * speed * just_hurt_speed
		just_hurt_speed = move_toward(just_hurt_speed, 2.0, 10 * delta)
		just_hurt -= 1
	move_and_slide()
 
# These two functions are for the DETECTION AREA
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		tracking_area.scale = Vector2(2, 2)
		target = body
		sprite.play("movement")
 
func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		tracking_area.scale = Vector2(1, 1)
		target = null

#These two functions are for changing the sprite
func _on_chase_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		sprite.play("chase")

func _on_chase_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		sprite.play("movement")
 
func _on_immunity_timer_timeout() -> void:
	immune = false

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hurt(damage)
		#velocity -= global_position.direction_to(body.global_position).normalized()*push_velocity
		just_hurt = 10
		just_hurt_speed = just_hurt_start_speed
