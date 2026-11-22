extends CharacterBody2D

@onready var immunity_timer: Timer = $Immunity_Timer
@onready var tracking_area = $detection_area/enemy_tracking
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D

var direction_y := Input.get_axis("Move_Up", "Move_Down")
var direction_x := Input.get_axis("Move_Left", "Move_Right")

@export var speed: float = 75
var target: CharacterBody2D = null

@export var stunnable = true
@export var health:float = 10
@export var rotation_speed = 5
var immune = false

func _ready() -> void:
	pass

func die():
	queue_free()

func on_attack(damage):
	if !immune:
		health -= damage
		if health <= 0:
			die()
	immunity_timer.start()
	immune = true

func _physics_process(delta: float) -> void:
	if target != null:
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	
	if is_instance_valid(player):
		#Makes a vector towards the player
		var target_angle := global_position.direction_to(player.global_position).angle()
		#rotates the shark towards the player
		global_rotation = rotate_toward(global_rotation, target_angle, rotation_speed * delta)
		print("player: ", player, " | rotation speed: ", rotation_speed)
		
		sprite.flip_v = cos(global_rotation) < 0
		
	move_and_slide()

# These two functions are for the DETECTION AREA
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		tracking_area.scale = Vector2(2, 2)
		target = body
		sprite.play("movement")

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		tracking_area.scale = Vector2(1, 1)
		target = null


func _on_immunity_timer_timeout() -> void:
	immune = false
