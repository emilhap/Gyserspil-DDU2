extends "res://Scenes/Menus/Buttons/Scene_Button.gd"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scene_path = get_tree().current_scene.scene_file_path


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
