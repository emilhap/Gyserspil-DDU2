extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var point_light_2d: PointLight2D = $PointLight2D

@export var in_water = false

const SPEED = 200.0
const WATER_SPEED = 250.0
const JUMP_VELOCITY = -200.0
const DRAG = 0.01
const SINKINGSPEED = 10

var rotation_velocity = 0.0
var max_rotation = 0.2

func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	point_light_2d.look_at(get_global_mouse_position())
	
	if not is_on_floor() and not in_water:
		velocity += get_gravity() * delta
	
	if in_water:
		velocity.y *= 0.9
		velocity.x *= 0.9
	
	# Handle jump.
	if Input.is_action_just_pressed("Move_Up") and is_on_floor() and not in_water:
		velocity.y = JUMP_VELOCITY
	
	
	
	var direction_y := Input.get_axis("Move_Up", "Move_Down")
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction_x := Input.get_axis("Move_Left", "Move_Right")
	
	var pre_vel_x: float
	var pre_vel_y: float
	
	var leg = 1/sqrt(abs(direction_x)+abs(direction_y))
	
	if in_water:
		sprite_2d.rotate(rotation_velocity)
		if leg:
			pre_vel_x = direction_x*WATER_SPEED*leg
			pre_vel_y = direction_y*WATER_SPEED*leg
			
			if direction_x > 0 and sprite_2d.rotation < max_rotation:
				rotation_velocity = deg_to_rad(0.5)
			elif direction_x < 0 and sprite_2d.rotation > -max_rotation:
				rotation_velocity = deg_to_rad(-0.5)
			else:
				if sprite_2d.rotation < 0:
					rotation_velocity = deg_to_rad(0.5)
				if sprite_2d.rotation > 0:
					rotation_velocity = deg_to_rad(-0.5)
				if sprite_2d.rotation == 0:
					rotation_velocity = 0
		else:
			pre_vel_x = 0
			pre_vel_y = 0
		
		if !direction_x and !direction_y:
			velocity.y = move_toward(velocity.y, SINKINGSPEED, 20)
		
		if !direction_y:
			velocity.y = move_toward(velocity.y, 0, WATER_SPEED*DRAG)
		# move_toward(velocity.x, pre_vel_x, SPEED*DRAG*5)
		# move_toward(velocity.y, pre_vel_y, SPEED*DRAG*5)
		if abs(velocity.x) < abs(pre_vel_x):
			velocity.x += WATER_SPEED*direction_x*DRAG*5
		elif abs(velocity.x) > abs(pre_vel_x):
			velocity.x -= WATER_SPEED*direction_x*DRAG*5
		if abs(velocity.y) < abs(pre_vel_y):
			velocity.y += WATER_SPEED*direction_y*DRAG*5
		elif abs(velocity.y) > abs(pre_vel_y):
			velocity.y -= WATER_SPEED*direction_y*DRAG*5
	
	elif direction_x:
		velocity.x = move_toward(velocity.x, direction_x*SPEED, WATER_SPEED*DRAG*100)
	else:
		velocity.x = move_toward(velocity.x, 0, WATER_SPEED*DRAG*0.5)
	
	
	
	if !direction_x and in_water:
		velocity.x = move_toward(velocity.x, 0, WATER_SPEED*DRAG*2)
	elif !direction_x:
		velocity.x = move_toward(velocity.x, 0, SPEED)

#Super Jump
	if Input.is_action_just_pressed("SuperJump"):
		velocity.y = JUMP_VELOCITY * 2

	move_and_slide()
	
