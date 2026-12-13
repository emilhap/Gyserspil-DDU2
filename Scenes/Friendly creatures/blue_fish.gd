extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var Blue_fish: CharacterBody2D= $"."
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D

var velocity: Vector2
var direction = 1
var speed = 150
var rng = RandomNumberGenerator.new()
var turn_rotation = 0
var heading = Vector2.RIGHT

@export var health = 5
@export var damage = 1
@export var rotation_multiplier = 0.0025

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#global_position.x += speed*delta*direction
	#Raycasting, it casts a ray forward by 200 pixels, it can't detect the player or itself
	var raycast_start = global_position
	var raycast_end = raycast_start + heading * 200
	var query := PhysicsRayQueryParameters2D.create(raycast_start, raycast_end)
	animated_sprite_2d.play("Movement")

	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	
	#If it hits something
	if not hit.is_empty():
		var random_turn := deg_to_rad(180 + rng.randf_range(-45, 45))
		heading = heading.rotated(random_turn).normalized()
	global_position += heading * speed * delta
	#turns the heading angle into radians and checks if the entity is looking right
	var sprite_angle := heading.angle()
	animated_sprite_2d.flip_h = heading.x < 0
	
	if heading.x < 0:
		sprite_angle += PI
		
	#Makes sure the angle is between 90 degrees and -90 degrees
	animated_sprite_2d.rotation = wrapf(sprite_angle, -PI / 2, PI / 2)

func on_hurt(damage, point: Vector2):
	gpu_particles_2d.global_position = point
	gpu_particles_2d.emitting = true
	health -= damage
	if health <= 0:
		die()

func die():
	queue_free()
