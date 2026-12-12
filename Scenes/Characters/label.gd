extends Label

@onready var submarine: CharacterBody2D = %Submarine
@onready var initial_timer: Timer = $Initial_Timer
@onready var timer_2: Timer = $Timer2


var clear = false
var appearing = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initial_timer.start()
	modulate.a = 0
	text = get_tree().get_first_node_in_group("world").world_text


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if !appearing:
		modulate.a -= delta/4
	elif appearing and clear:
		modulate.a += delta/3

func _on_timer_timeout() -> void:
	clear = true
	timer_2.start()


func _on_timer_2_timeout() -> void:
	appearing = false
