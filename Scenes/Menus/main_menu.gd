extends Node2D





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_play_button_button_down() -> void:
	get_tree().change_scene_to_file("res://Scenes/Menus/play_menu.tscn")


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		get_tree().quit()

func _on_quit_button_button_down() -> void:
	get_tree().quit()
