extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

# Lys
@onready var light_joint: Node2D = $Sprite/Light_Joint
@onready var round_light: PointLight2D = $"Round Light"
@onready var spotlight: PointLight2D = $Sprite/Light_Joint/Spotlight
@onready var forward_light: PointLight2D = $"Sprite/Light_Joint/Forward Light"
@onready var hp_indicator: PointLight2D = $Sprite/HP_Indicator

# Harpun
@onready var harpoon_projectile: Area2D = $"../Harpoon_Projectile"
@onready var timer: Timer = $Sprite/Harpoon/Timer

@onready var harpoon: Node2D = $Sprite/Harpoon
@onready var nozzle: Node2D = $Sprite/Harpoon/Nozzle

@onready var camera_2d: Camera2D = $Camera2D
@onready var gpu_particles_2d: GPUParticles2D = $Sprite/GPUParticles2D

@onready var death_scene: Control = $Camera2D/Death_Scene
@onready var jumpscare: Control = $Camera2D/Death_Scene/Jumpscare
@onready var video_stream_player: VideoStreamPlayer = $Camera2D/Death_Scene/Jumpscare/VideoStreamPlayer
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $Camera2D/Death_Scene/Jumpscare/AudioStreamPlayer2D

@onready var ui: ColorRect = $Camera2D/UI
@onready var death_ui: Control = $Camera2D/Death_Scene/Death_UI

var in_water = false



var WATER_SPEED = 170.0
var DRAG = 0.015
const SINKINGSPEED = 10

var pre_boost_speed = WATER_SPEED
var pre_boost_acceleration = DRAG

@export var world_text = "TEXT"

@export var max_health: float
var health = max_health

var dead = false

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
var shooting = false
# - hvorvidt spilleren er i gang med at skyde
var cooldown = false
# - hvorvidt timeren tillader, at man kan skyde
var blocked = false
# - hvorvidt spilleren blokeres fra at skyde (bodies i gruppen 'environment')

# Lyd og video til et jumpscare:
@export var video: VideoStreamTheora
@export var audio: AudioStream
@export var jumpscare_enabled = true

@export var maximum_boost = 1200
var amount_of_boost = maximum_boost
var boosting = false
@export var boost_effectivity = 2
@export var boost_regen_rate = 3.5

# Disse variable er til ubådens rotation, der ændrer sig, når man bevæger sig
var rotation_velocity = 0.0
var max_rotation = 0.2

func _ready() -> void:
	health = max_health
	video_stream_player.stream = video
	audio_stream_player_2d.stream = audio

func die():
	if !dead:
		if jumpscare_enabled:
			jumpscare.play()
		if !jumpscare_enabled:
			Engine.time_scale = 0.3
			
		dead = true
		death_scene.visible = true
		round_light.visible = false
		spotlight.visible = false
		forward_light.visible = false
		hp_indicator.visible = false
		ui.visible = false
	
func hurt(damage):
	health -= damage
	health = clamp(health, -1, max_health)
	sprite_2d.update_sprite()
	if health <= 0:
		die()
func heal(healing):
	health += healing
	health = clamp(health, -1, max_health)
	sprite_2d.update_sprite()

func _process(delta: float) -> void:
	if sprite_2d.flip_h:
		harpoon.z_index = -2
		harpoon_projectile.z_index = -1
		gpu_particles_2d.position.x = abs(gpu_particles_2d.position.x)
		gpu_particles_2d.scale.x = -1
	else:
		harpoon.z_index = 1
		harpoon_projectile.z_index = 4
		gpu_particles_2d.position.x = -abs(gpu_particles_2d.position.x)
		gpu_particles_2d.scale.x = 1
	

func _physics_process(delta: float) -> void:
#region harpoon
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
			harpoon_projectile.global_rotation = harpoon.global_rotation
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
			if harpoon_ammo:
				shooting = true
			else:
				harpoon_projectile.seeking = true
		elif Input.is_action_just_released("Shoot"):
			shooting = false
		
		if harpoon_ammo == true and shooting and !cooldown and !blocked:
			cooldown = true
			timer.start()
			harpoon_projectile.captured = false
			harpoon_projectile.global_position = nozzle.global_position
			harpoon_projectile.global_rotation = harpoon.global_rotation
			harpoon_projectile.velocity = PROJECTILE_SPEED*harpoon.global_position.direction_to(get_global_mouse_position())
			harpoon_ammo = false
		
	else:
		harpoon.visible = false
	
	var direction_y := Input.get_axis("Move_Up", "Move_Down")
	var direction_x := Input.get_axis("Move_Left", "Move_Right")
	var direction = Vector2(direction_x,direction_y)
	
	if direction.x < 0 and velocity.x < 0:
		gpu_particles_2d.emitting = true
	elif direction.x > 0 and velocity.x > 0:
		gpu_particles_2d.emitting = true
	else:
		gpu_particles_2d.emitting = false
	
	if direction:
		velocity = velocity.move_toward(direction*WATER_SPEED, DRAG*WATER_SPEED)
	else:
		velocity = velocity.move_toward(Vector2(0,SINKINGSPEED), DRAG*WATER_SPEED*1.5)
	
#region aim
	if Input.is_action_pressed("Aim"):
		if !dead:
			camera_2d.global_position = (global_position+get_global_mouse_position())/2
			spotlight.visible = true
			forward_light.visible = false
	if Input.is_action_just_released("Aim"):
		camera_2d.global_position = position
		if !dead:
			spotlight.visible = false
			forward_light.visible = true
	
	if velocity.x < 0:
		sprite_2d.flip_h = true
	elif velocity.x > 0:
		sprite_2d.flip_h = false
	
	if amount_of_boost < 0 or Input.is_action_just_released("Boost"):
		boosting = false
	elif Input.is_action_just_pressed("Boost") and amount_of_boost > 400:
		boosting = true
	if boosting == true and amount_of_boost > 0:
		WATER_SPEED = pre_boost_speed*boost_effectivity
		DRAG = pre_boost_acceleration*boost_effectivity
		gpu_particles_2d.amount_ratio = 2*boost_effectivity
		amount_of_boost -= 10
	else:
		WATER_SPEED = pre_boost_speed
		DRAG = pre_boost_acceleration
		velocity = velocity.clamp(-Vector2(WATER_SPEED,WATER_SPEED),Vector2(WATER_SPEED,WATER_SPEED))
		amount_of_boost += boost_regen_rate
		gpu_particles_2d.amount_ratio = 2
	
	amount_of_boost = clamp(amount_of_boost,-10,maximum_boost)
	
	sprite_2d.rotate(rotation_velocity)
	collision_shape_2d.rotation = sprite_2d.rotation + PI*0.5
	
	if direction.y < 0:
		if sprite_2d.flip_h == true:
			rotation_velocity = deg_to_rad(0.5)
		if sprite_2d.flip_h == false:
			rotation_velocity = -deg_to_rad(0.5)
	elif direction.y > 0:
		if !sprite_2d.flip_h:
			rotation_velocity = deg_to_rad(0.5)
		else:
			rotation_velocity = -deg_to_rad(0.5)
	else:
		sprite_2d.rotation = move_toward(sprite_2d.rotation, 0, deg_to_rad(1))
		
	sprite_2d.rotation = clamp(sprite_2d.rotation, -max_rotation, max_rotation)
	
	
	move_and_slide()
	


func _on_timer_timeout() -> void:
	cooldown = false


func _on_block_detecter_body_entered(body: Node2D) -> void:
	if body.is_in_group("environment"):
		blocked = true


func _on_block_detecter_body_exited(body: Node2D) -> void:
	if body.is_in_group("environment"):
		blocked = false
