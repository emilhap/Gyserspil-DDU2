extends CharacterBody2D

@onready var immunity_timer: Timer = $Immunity_Timer


var target: CharacterBody2D = null

@export var speed: float = 75
@export var stunnable = true
@export var health:float = 10
@export var trackable = true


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
	
	move_and_slide()

# These two functions are for the DETECTION AREA
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null


func _on_immunity_timer_timeout() -> void:
	immune = false
