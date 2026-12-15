extends AnimatedSprite2D

@onready var timer: Timer = $Timer

var value: int
var cooldown = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	value = randi_range(0,20)
	if value == 0 and cooldown == false:
		play()
		cooldown = true
		timer.start()


func _on_animation_looped() -> void:
	stop()


func _on_timer_timeout() -> void:
	cooldown = false
