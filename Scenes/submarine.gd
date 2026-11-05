extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D

@onready var head: Node2D = $Head
@onready var spotlight: PointLight2D = $Head/Spotlight
@onready var round_light: PointLight2D = $"Head/Round Light"
@onready var forward_light: PointLight2D = $"Head/Forward Light"

@onready var harpoon_projectile: Area2D = $"../Harpoon_Projectile"


@onready var harpoon: Node2D = $Harpoon
@onready var nozzle: Node2D = $Harpoon/Nozzle
@onready var camera_2d: Camera2D = $Camera2D

@export var in_water = false

const WATER_SPEED = 250.0
const DRAG = 0.01
const SINKINGSPEED = 10

const PROJECTILE_SPEED = 500.0
const AIM_DISTANCE = 150
const harpoon_range = 500
var harpoon_ammo = true


var rotation_velocity = 0.0
var max_rotation = 0.2

func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	head.look_at(get_global_mouse_position())
	harpoon.rotation = head.rotation
	if harpoon_ammo == true:
		harpoon_projectile.captured = true
		harpoon_projectile.global_position = nozzle.global_position
		harpoon_projectile.rotation = head.rotation
	if harpoon_projectile.seeking == true:
		harpoon_projectile.velocity = PROJECTILE_SPEED*1.5*harpoon_projectile.global_position.direction_to(nozzle.global_position)
		if harpoon_projectile.global_position.distance_to(nozzle.global_position) < 10:
			harpoon_ammo = true
			harpoon_projectile.seeking = false
	elif harpoon_projectile.global_position.distance_to(nozzle.global_position) > harpoon_range:
		harpoon_projectile.seeking = true	
	if not is_on_floor() and not in_water:
		velocity += get_gravity() * delta
	
	if in_water:
		velocity.y *= 0.9
		velocity.x *= 0.9
	
	
	
	var direction_y := Input.get_axis("Move_Up", "Move_Down")
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction_x := Input.get_axis("Move_Left", "Move_Right")
	
	var pre_vel_x: float
	var pre_vel_y: float
	
	var leg = 1/sqrt(abs(direction_x)+abs(direction_y))
	if Input.is_action_just_pressed("Shoot"):
		if harpoon_ammo == true:
			harpoon_projectile.captured = false
			harpoon_projectile.global_position = nozzle.global_position
			harpoon_projectile.rotation = head.rotation
			harpoon_projectile.velocity = PROJECTILE_SPEED*position.direction_to(get_global_mouse_position())
			harpoon_ammo = false
	
	if Input.is_action_pressed("Aim"):
		camera_2d.global_position = position + AIM_DISTANCE*position.direction_to(get_global_mouse_position())
		spotlight.visible = true
		forward_light.visible = false
	if Input.is_action_just_released("Aim"):
		camera_2d.global_position = position
		spotlight.visible = false
		forward_light.visible = true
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
		
		if abs(velocity.x) < abs(pre_vel_x):
			velocity.x += WATER_SPEED*direction_x*DRAG*5
		elif abs(velocity.x) > abs(pre_vel_x):
			velocity.x -= WATER_SPEED*direction_x*DRAG*5
		if abs(velocity.y) < abs(pre_vel_y):
			velocity.y += WATER_SPEED*direction_y*DRAG*5
		elif abs(velocity.y) > abs(pre_vel_y):
			velocity.y -= WATER_SPEED*direction_y*DRAG*5
	
	
	
	if !direction_x and in_water:
		velocity.x = move_toward(velocity.x, 0, WATER_SPEED*DRAG*2)

	move_and_slide()
	
