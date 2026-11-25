extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target: CharacterBody2D = null

var rng = RandomNumberGenerator.new()
var attack_needed = false
var attack_pattern = 0

@export var speed = 225
@export var deacceleration = 10
@export var rotation_speed = 2

func _physics_process(delta: float) -> void:
	
	if attack_needed == true:
		var attack_pattern = rng.randf_range(0, 3)
		attack_needed = false
	
	if attack_pattern == 0:
		target = get_tree().get_first_node_in_group("player")
	
		if target != null:
			var direction := global_position.direction_to(target.global_position)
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
			#sprite.flip_h = cos(global_rotation) < 0
	
	if attack_pattern == 1:
		target = get_tree().get_first_node_in_group("Boss 2. attack pattern tracker")
		if target != null:
			var direction := global_position.direction_to(target.global_position)
			velocity = direction * speed
		
	move_and_slide()
