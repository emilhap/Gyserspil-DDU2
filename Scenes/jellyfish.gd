extends CharacterBody2D

@onready var immunity_timer: Timer = $Immunity_Timer
@onready var tracking_area = $detection_area/enemy_tracking

@export var speed: float = 75
var target: CharacterBody2D = null
var chase_cooldown = 0

@export var stunnable = true
@export var health:float = 10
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
		if chase_cooldown <= 0:
			chase_cooldown = 100
		velocity = direction * speed * (chase_cooldown)
	else:
		velocity = Vector2.ZERO
	
	$Label.text = str(chase_cooldown)
	
	move_and_slide()

# These two functions are for the DETECTION AREA
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		tracking_area.scale = Vector2(3, 3)
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		tracking_area.scale = Vector2(2, 2)
		target = null


func _on_immunity_timer_timeout() -> void:
	immune = false
