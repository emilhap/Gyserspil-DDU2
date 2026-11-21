extends Node2D

@onready var try_again_button: Button = $"Try Again Button"

var original_scene = ""

func initiate(original_scene):
	try_again_button.scene_file_path = original_scene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
