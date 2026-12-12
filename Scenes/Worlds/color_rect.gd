extends ColorRect


@onready var camera: Camera2D
@export var fade_out = true
@export var faded = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	color.a = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !camera:
		camera = get_tree().get_first_node_in_group("player") as Camera2D
	if camera:
		global_position = camera.global_position
	if !fade_out: 
		color.a += delta/2
	elif fade_out:
		color.a -= delta/3
