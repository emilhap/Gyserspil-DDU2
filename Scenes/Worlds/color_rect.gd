extends ColorRect


@export var fade_out = true
@export var faded = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	color.a = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !fade_out: 
		color.a += delta/2
	elif fade_out:
		color.a -= delta/3
