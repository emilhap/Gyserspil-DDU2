extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var in_water = false

const SPEED = 200.0
const WATER_SPEED = 100.0
const JUMP_VELOCITY = -200.0
const DRAG = 0.01
const SINKINGSPEED = 10


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and not in_water:
		velocity += get_gravity() * delta
	
	if in_water:
		velocity.y *= 0.9
		velocity.x *= 0.9
	
	# Handle jump.
	if Input.is_action_just_pressed("Move_Up") and is_on_floor() and not in_water:
		velocity.y = JUMP_VELOCITY
	
	var direction_y := Input.get_axis("Move_Up", "Move_Down")
	if in_water:
		if velocity.y > SINKINGSPEED:
			pass
		else:
			velocity.y = SINKINGSPEED
		if direction_y:
			velocity.y = direction_y*move_toward(velocity.y, SPEED, SPEED*0.1)
		if !direction_y:
			velocity.y = move_toward(velocity.y, 0, SPEED*DRAG)
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction_x := Input.get_axis("Move_Left", "Move_Right")
	
	if direction_x and in_water:
		if direction_x == -1:
			velocity.x = move_toward(velocity.x, -SPEED, SPEED*DRAG*5)
		else:
			velocity.x = move_toward(velocity.x, SPEED, SPEED*DRAG*5)
	
	elif direction_x:
		if direction_x == -1:
			velocity.x = move_toward(velocity.x, -SPEED, SPEED*DRAG*10)
		else:
			velocity.x = move_toward(velocity.x, SPEED, SPEED*DRAG*10)
	if !direction_x and in_water:
		velocity.x = move_toward(velocity.x, 0, SPEED*DRAG)
	elif !direction_x:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if direction_x == 1:
		animated_sprite_2d.flip_h = false
	elif direction_x == -1:
		animated_sprite_2d.flip_h = true

#Super Jump
	if Input.is_action_just_pressed("SuperJump"):
		velocity.y = JUMP_VELOCITY * 2

	move_and_slide()
	
