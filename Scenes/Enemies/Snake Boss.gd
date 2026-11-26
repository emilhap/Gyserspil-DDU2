extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_label: Label = $Label
@onready var timer_label: Label = $Label2
@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D

var target: CharacterBody2D = null

var rng = RandomNumberGenerator.new()
var attack_needed = true
var attack_pattern = 0
var timer_until_swtich_in_attack = 0
var second_target = false
var stop = false
var left_or_right = 0
var second_attack_pattern_turn = 0
var first_attack_position = true
var target_position: Vector2
var just_hurt = 0
@export var attack_pattern_timer_min = 12
@export var attack_pattern_timer_max = 24

const just_hurt_start_speed = 10
@export var just_hurt_speed = just_hurt_start_speed
@export var start_speed = 200
@export var speed = 200
@export var speed_multiplier = 1.4
@export var deacceleration = 10
@export var rotation_speed = 1
@export var rotation_multiplier = 1
@export var health = 1
@export var damage = 1

var direction: Vector2

func _physics_process(delta: float) -> void:
	
	if timer_until_swtich_in_attack < 0:
		attack_needed = true
	if attack_needed == true:
		attack_pattern = rng.randi_range(0, 1)
		#Timer
		timer_until_swtich_in_attack = rng.randf_range(attack_pattern_timer_min, attack_pattern_timer_max)
		attack_needed = false
		second_target = false
		first_attack_position = false
		rotation_multiplier = 1
		target = null
	
	timer_until_swtich_in_attack -= delta
	
	#Direct Attack
	if attack_pattern == 0:
		target = get_tree().get_first_node_in_group("player")
		if target:
			direction = global_position.direction_to(target.global_position)
			velocity = direction * speed
			if not is_instance_valid(player):
				player = get_tree().get_first_node_in_group("player") as CharacterBody2D
			if is_instance_valid(player):
				#Makes a vector towards the player
				var target_angle := global_position.direction_to(target.global_position).angle()
				#rotates the boss towards the player
				global_rotation = rotate_toward(global_rotation, target_angle, rotation_speed* delta)
			sprite.flip_v
		else:
			velocity = Vector2.ZERO
			
	#Circle Attack
	if attack_pattern == 1:
		if first_attack_position == false:
			speed_multiplier = 2
			target = get_tree().get_first_node_in_group("player")
			target_position = target.global_position
			#left_or_right = rng.randi_range(0, 0)
			first_attack_position = true
		var target_angle := global_position.direction_to(target_position).angle()
		#if left_or_right == 0:
		global_rotation = rotate_toward(global_rotation, target_angle, rotation_speed * rotation_multiplier * delta)
		rotation_multiplier += 0.0025
		velocity = Vector2.RIGHT.rotated(global_rotation) * speed * speed_multiplier
		sprite.flip_v
	
	#Wanderer Attack
	if attack_pattern == 2:
		target = get_tree().get_first_node_in_group("player")
		#Raycasting, it casts a ray forward by 200 pixels, it can't detect the player or itself
		var raycast_start: Vector2 = global_position
		var raycast_end: Vector2 = raycast_start + Vector2.RIGHT.rotated(global_rotation) * 200
		var query := PhysicsRayQueryParameters2D.create(raycast_start, raycast_end)
		query.exclude = [self.get_rid()]
		query.exclude = [target.get_rid()]
		
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		
		#If it hits something
		if not hit.is_empty():
			left_or_right = rng.randi_range(0, 1)
			if left_or_right == 0:
				second_attack_pattern_turn = rng.randf_range(0, 90)
				global_rotation += second_attack_pattern_turn
			if left_or_right == 1:
				second_attack_pattern_turn = rng.randf_range(0, -90)
				global_rotation += second_attack_pattern_turn
		#If it can't find anything
		else:
			print("The Boss couldn't find anything")
		velocity = Vector2.RIGHT.rotated(global_rotation) * speed
	attack_label.text = str(attack_label)
	timer_label.text = str(timer_label)
	
	#it can get hurt
	if just_hurt > 0:
		if is_instance_valid(target):
			var direction := global_position.direction_to(target.global_position)
			velocity = -direction * start_speed * just_hurt_speed
		just_hurt_speed = move_toward(just_hurt_speed, 2.0, 100 * delta)
		just_hurt -= 1
	
	move_and_slide()
	
func on_hurt(damage, point: Vector2):
	#sprite.play("movement")
	gpu_particles_2d.global_position = point
	gpu_particles_2d.emitting = true
	health -= damage
	if health <= 0:
		die()

func die():
	queue_free()
	
func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hurt(damage)
		just_hurt = 10
		just_hurt_speed = just_hurt_start_speed
