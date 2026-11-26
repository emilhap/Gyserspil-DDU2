extends Node2D

@onready var cutscene: VideoStreamPlayer = $Control/Cutscene
@onready var canvas_modulate: CanvasModulate = $CanvasModulate



func play():
	cutscene.play()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play()

func fade(delta):
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_cutscene_finished() -> void:
	pass # Replace with function body.
