extends CharacterBody2D

@onready var tracking_area = $detection_area/enemy_tracking
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var damage_radius: CollisionShape2D = $damage_radius

const just_hurt_start_speed = 15
 
@export var speed: float = 125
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

@export_group("Jumpscare")
@export var jumpscare_enabled: bool
@export var video: VideoStreamTheora
@export var audio: AudioStream

var aggravated = false
 
func _ready() -> void:
	pass
 
func on_hurt(damage, point: Vector2):
	aggravated = true
	target = player
	sprite.play("movement")
	gpu_particles_2d.global_position = point
	gpu_particles_2d.emitting = true
	health -= damage
	if health <= 0:
		die()

func die():
	queue_free()

 
func _physics_process(delta: float) -> void:
	if target:
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	
	#This is the rotation part
	if target:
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
		target = player
		sprite.play("movement")
 
func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target and !aggravated:
		tracking_area.scale = Vector2(1, 1)
		target = null

#These two functions are for changing the sprite
func _on_chase_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		sprite.play("chase")

func _on_chase_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and !aggravated:
		sprite.play("movement")


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hurt(damage)
		body.hurt(damage, video, audio)
		body.jumpscare_enabled = jumpscare_enabled
		#velocity -= global_position.direction_to(body.global_position).normalized()*push_velocity
		just_hurt = 10
		just_hurt_speed = just_hurt_start_speed
