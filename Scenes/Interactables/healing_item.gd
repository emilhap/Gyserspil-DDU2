extends "res://Scenes/Interactables/simple_interactable.gd"

var submarine: CharacterBody2D

func interact():
	submarine = get_tree().get_first_node_in_group("player")
	submarine.heal(2)
	queue_free()
