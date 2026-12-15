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
var center_of_circle: Vector2
var radius_of_circle: float
var angle_of_circle: float
var trail: Array[Vector2] = []
@export var segments: Array[Node2D]
@export var segment_spacing := 184
@export var attack_pattern_timer_min = 12
@export var attack_pattern_timer_max = 24
@export var speed_in_circle := 200
@export var turn_ability_in_circle := 4

const just_hurt_start_speed = 10
@export var just_hurt_speed = just_hurt_start_speed
@export var start_speed = 200
@export var speed = 200
@export var speed_multiplier = 1.4
@export var deacceleration = 10
@export var rotation_speed = 1
@export var rotation_multiplier = 1
@export var health = 500
@export var damage = 1

var direction: Vector2

func _physics_process(delta: float) -> void:
	
	if timer_until_swtich_in_attack < 0:
		attack_needed = true
	if attack_needed == true:
		attack_pattern = rng.randi_range(0, 2)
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
			velocity = direction * speed * speed_multiplier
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
		if not first_attack_position:
			target = get_tree().get_first_node_in_group("player")
			if not is_instance_valid(target):
				velocity = Vector2.ZERO
				return
				
			center_of_circle = target.global_position
			var difference_between_boss_and_player := global_position - center_of_circle
			radius_of_circle = 350
			angle_of_circle = difference_between_boss_and_player.angle()
			first_attack_position = true
			
		angle_of_circle += speed_in_circle / radius_of_circle * delta
		var place_the_boss_should_be := Vector2.RIGHT.rotated(angle_of_circle)
		var circle_stuff := center_of_circle + place_the_boss_should_be * radius_of_circle
		var other_circle_stuff := Vector2(-place_the_boss_should_be.y, place_the_boss_should_be.x)
		velocity = other_circle_stuff * speed_in_circle + (circle_stuff - global_position) * turn_ability_in_circle * speed_multiplier
		global_rotation = other_circle_stuff.angle()
	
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
		velocity = Vector2.RIGHT.rotated(global_rotation) * speed * speed_multiplier
	
	#it can get hurt
	if just_hurt > 0:
		if is_instance_valid(target):
			var direction := global_position.direction_to(target.global_position)
			velocity = -direction * start_speed * just_hurt_speed
		just_hurt_speed = move_toward(just_hurt_speed, 2.0, 100 * delta)
		just_hurt -= 1
	var before := global_position
	
	if health == 400:
		attack_pattern_timer_min = 10
		attack_pattern_timer_max = 20
		speed_multiplier = 1.25
	if health == 300:
		attack_pattern_timer_min = 9
		attack_pattern_timer_max = 18
		speed_multiplier = 1.5
	if health == 200:
		attack_pattern_timer_min = 8
		attack_pattern_timer_max = 16
		speed_multiplier = 1.75
	if health == 100:
		attack_pattern_timer_min = 6
		attack_pattern_timer_max = 12
		speed_multiplier = 2
	
	move_and_slide()
	
	trail.append(global_position)
	
	for i in range(segments.size()):
		var distance_back := (i + 1) * segment_spacing
		
		segments[i].global_position = point_behind(distance_back)
		var ahead := point_behind(maxf(distance_back - 8, 0))
		var behind := point_behind(distance_back + 8)
		var travel_direction := behind.direction_to(ahead)
		if travel_direction.length() > 0:
			segments[i].global_rotation = travel_direction.angle()
		
	
func point_behind(distance_back: float) -> Vector2:
	#Makes sure the function does something
	if trail.is_empty():
		return global_position
	#Makes sure the snake's segments also moves.
	var remaining := distance_back
	for i in range(trail.size() -1, 0, -1):
		var newer := trail[i]
		var older := trail[i -1]
		var span := newer.distance_to(older)
		if span >= remaining and span > 0:
			return newer.lerp(older, remaining / span)
		remaining -= span
	return trail[0]
		
	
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
		print("Yoy ded")
