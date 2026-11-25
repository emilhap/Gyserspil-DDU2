extends "res://Scenes/Interactables/simple_interactable.gd"

@export var scene_path: String

func interact():
	get_tree().change_scene_to_file(scene_path)
