extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var Blue_fish: CharacterBody2D= $"."

var velocity: Vector2
var direction = 1
var speed = 150

@export var health = 1

func flip_right():
	direction = 1
	animated_sprite_2d.flip_h = false

func flip_left():
	direction = -1
	animated_sprite_2d.flip_h = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += speed*delta*direction
	#Raycasting, it casts a ray forward by 200 pixels, it can't detect the player or itself
	var raycast_start: Vector2 = global_position
	var raycast_end: Vector2 = raycast_start + Vector2.RIGHT.rotated(global_rotation) * 200
	var query := PhysicsRayQueryParameters2D.create(raycast_start, raycast_end)

	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	
	#If it hits something
	if not hit.is_empty():
		if direction < 0:
			flip_right()
		elif direction > 0:
			flip_left()


func _on_right_area_body_entered(body: Node2D) -> void:
	flip_left()


func _on_left_area_body_entered(body: Node2D) -> void:
	flip_right()

func on_hurt(damage, point: Vector2):
	if health < 0:
		die()

func die():
	queue_free()
