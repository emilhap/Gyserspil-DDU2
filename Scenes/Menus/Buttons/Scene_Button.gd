extends Button

@export var scene_path = ""



func _on_pressed() -> void:
	get_tree().change_scene_to_file(scene_path)
