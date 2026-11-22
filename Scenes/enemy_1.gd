extends CharacterBody2D

<<<<<<< Updated upstream:Scenes/enemy_1.gd
=======
@onready var immunity_timer: Timer = $Immunity_Timer
@onready var tracking_area = $detection_area/enemy_tracking

>>>>>>> Stashed changes:Scenes/Enemies/Enemy_Template.gd
@export var speed: float = 75
var target: CharacterBody2D = null

func _physics_process(delta: float) -> void:
	if target != null:
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		tracking_area.scale = Vector2(3, 3)
		target = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		tracking_area.scale = Vector2(2, 2)
		target = null
