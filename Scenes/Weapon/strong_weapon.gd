extends Node2D

@onready var nozzle: Node2D = $Nozzle
@onready var timer: Timer = $Timer

const STRONG_PROJECTILE = preload("uid://duq5hjruuo8yq")
var shot = true
var shooting = false

func shoot():
	if shot and shooting:
		var projectile = STRONG_PROJECTILE.instantiate()
		projectile.global_position = nozzle.global_position
		projectile.global_rotation = global_rotation
		get_tree().root.add_child(projectile)
		shot = false
		timer.start()

func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	shoot()
	if get_parent() is Node2D:
		if get_parent().flip_h:
			position.x = -abs(position.x)
	else:
		position.x = abs(position.x)
	if Input.is_action_just_pressed("Shoot"):
		shooting = true
	if Input.is_action_just_released("Shoot"):
		shooting = false
	
	if get_parent().flip_h:
			position.x = -abs(position.x)
	else:
		position.x = abs(position.x)


func _on_timer_timeout() -> void:
	shot = true
