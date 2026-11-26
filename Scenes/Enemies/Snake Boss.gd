extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_label: Label = $Label
@onready var timer_label: Label = $Label2

var target: CharacterBody2D = null

var rng = RandomNumberGenerator.new()
var attack_needed = true
var attack_pattern = 0
var timer_until_swtich_in_attack = 0
var second_target = false
var stop = false
var left_or_right = 0
var second_attack_pattern_turn = 0
@export var attack_pattern_timer_min = 2
@export var attack_pattern_timer_max = 5

@export var speed = 200
@export var speed_multiplier = 1.4
@export var deacceleration = 10
@export var rotation_speed = 1

var direction: Vector2

func _physics_process(delta: float) -> void:
	
	if timer_until_swtich_in_attack < 0:
		attack_needed = true
	if attack_needed == true:
		attack_pattern = rng.randi_range(2, 2)
		#Timer
		timer_until_swtich_in_attack = rng.randf_range(attack_pattern_timer_min, attack_pattern_timer_max)
		attack_needed = false
		second_target = false
	
	timer_until_swtich_in_attack -= delta
	
	#direct attack
	if attack_pattern == 0:
		target = get_tree().get_first_node_in_group("player")
		if target:
			direction = global_position.direction_to(target.global_position)
			velocity = direction * speed
		else:
			velocity = Vector2.ZERO
	
		#Rotation
		if not is_instance_valid(player):
			player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		if is_instance_valid(player):
			#Makes a vector towards the player
			var target_angle := global_position.direction_to(player.global_position).angle()
			#rotates the shark towards the player
			global_rotation = rotate_toward(global_rotation, target_angle, rotation_speed * delta)
			sprite.flip_v
	
	#circle attack
	if attack_pattern == 1:
		
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsRayQueryParameters2D.create(Vector2(0, 0), Vector2(50000, 50000))
		var result = space_state.intersect_ray(query)
		print("Hit at point ", result)
				
		#if second_target == false:
			#target = get_tree().get_first_node_in_group("player")
			#direction = global_position.direction_to(target.global_position)
			#second_target = true
		#if target != null:
			#velocity = direction * speed
		#else:
			#velocity = Vector2.ZERO
	
	#Wanderer attack
	if attack_pattern == 2:
		
		target = get_tree().get_first_node_in_group("player")
		#if target != null:
		#var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed * speed_multiplier
		#Raycasting, it casts a ray forward by 1000 pixels, it can't detect the player
		var raycast_start: Vector2 = global_position
		var raycast_end: Vector2 = raycast_start + Vector2.RIGHT.rotated(global_rotation) * 1000
		var space_state = get_world_2d().direct_space_state
		var query := PhysicsRayQueryParameters2D.create(raycast_start, raycast_end)
		query.exclude = [target.get_rid()]
		var result = space_state.intersect_ray(query)
		
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		
		#If it hits something
		if not hit.is_empty():
			print("Hit at point ", result)
			left_or_right = rng.randi_range(0, 0)
			if left_or_right == 0:
				#second_attack_pattern_turn = rng.randi_range(0, 180)
				global_rotation = rotate_toward(global_rotation, 1000000, rotation_speed * delta)
			#if left_or_right == 1:
				#second_attack_pattern_turn = rng.randi_range(10, 90)
				#global_rotation = rotate_toward(global_rotation, second_attack_pattern_turn, rotation_speed * delta)
		#If it can't find anything
		else:
			print("Couldn't find anything")
			rotation = 100
			rotation_degrees = 10
			velocity = Vector2(1, 0).rotated(rotation) * speed * delta * 0.5
		#attack_label.text = str(roundi(result))
		#timer_label.text = str(roundi(hit))
	move_and_slide()
