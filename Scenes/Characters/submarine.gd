extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D

@onready var head: Node2D = $Head
@onready var spotlight: PointLight2D = $Head/Spotlight
@onready var round_light: PointLight2D = $"Head/Round Light"
@onready var forward_light: PointLight2D = $"Head/Forward Light"
@onready var joint: Node2D = $Sprite2D/Joint

@onready var harpoon_projectile: Area2D = $"../Harpoon_Projectile"


@onready var harpoon: Node2D = $Harpoon
@onready var nozzle: Node2D = $Harpoon/Nozzle
@onready var camera_2d: Camera2D = $Camera2D

var in_water = false

const WATER_SPEED = 250.0
const DRAG = 0.01
const SINKINGSPEED = 10

# En række variable og konstanter opstilles til harpunen:
@export var weapon: bool = false
# - Denne fortæller spillet, om spilleren har oplåst harpunen på det givne tidspunkt
const PROJECTILE_SPEED = 500.0
# - Projektilets hastighed
const AIM_DISTANCE = 150
# - Afstanden, som spilleren kan sigte
const harpoon_range = 500
# - Harpunens rækkevidde
var harpoon_ammo = true
# - Hvorvidt spilleren kan skyde igen

# Disse variable er til ubådens rotation, der ændrer sig, når man bevæger sig
var rotation_velocity = 0.0
var max_rotation = 0.2

func _process(delta: float) -> void:
	harpoon.global_position = joint.global_position
	if sprite_2d.flip_h:
		joint.position.x = -abs(joint.position.x)
		harpoon.z_index = 0
		harpoon_projectile.z_index = 0
	else:
		joint.position.x = abs(joint.position.x)
		harpoon.z_index = 3
		harpoon_projectile.z_index = 3
		
	

func _physics_process(delta: float) -> void:
	# Spillerens "hovede" roteres til at vende mod musen.
	# Det er her, lyset er sat fast
	head.look_at(get_global_mouse_position())
	harpoon.look_at(get_global_mouse_position())
	
	# Tjek, om spilleren har oplåst våbenet. Derefter
	# køres koden for harpunen
	if weapon:
		harpoon.visible = true
		# Harpunens rotation ændres, så man kan sigte
		if harpoon_ammo == true:
			harpoon_projectile.captured = true
			# Projektilets position og rotation opdateres til at matche
			# harpunen og rotationen
			harpoon_projectile.global_position = nozzle.global_position
			harpoon_projectile.rotation = harpoon.rotation
		if harpoon_projectile.seeking == true:
			# Projektilet "trækkes" tilbage mod spilleren:
			harpoon_projectile.velocity = PROJECTILE_SPEED*1.5*harpoon_projectile.global_position.direction_to(nozzle.global_position)
			# Tjek, om projektilet er inden for en vis radius,
			# hvor det kan fanges af harpunen
			if harpoon_projectile.global_position.distance_to(nozzle.global_position) < 10:
				harpoon_ammo = true
				harpoon_projectile.seeking = false
		# Træk projektilet tilbage, når det er uden for rækkevidde:
		elif harpoon_projectile.global_position.distance_to(nozzle.global_position) > harpoon_range:
			harpoon_projectile.seeking = true
		# Skyd projektilet ud, når der klikkes:
		if Input.is_action_just_pressed("Shoot"):
			if harpoon_ammo == true:
				harpoon_projectile.captured = false
				harpoon_projectile.global_position = nozzle.global_position
				harpoon_projectile.rotation = harpoon.rotation
				harpoon_projectile.velocity = PROJECTILE_SPEED*joint.global_position.direction_to(get_global_mouse_position())
				harpoon_ammo = false
	else:
		harpoon.visible = false
	
	
	# OBSOLETE | Tilføj tyngdekraften til hastigheden:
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
	
	
	if Input.is_action_pressed("Aim"):
		camera_2d.global_position = position + AIM_DISTANCE*position.direction_to(get_global_mouse_position())
		spotlight.visible = true
		forward_light.visible = false
	if Input.is_action_just_released("Aim"):
		camera_2d.global_position = position
		spotlight.visible = false
		forward_light.visible = true
	
	if direction_x < 0:
		sprite_2d.flip_h = true
	if direction_x > 0:
		sprite_2d.flip_h = false
	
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
	
