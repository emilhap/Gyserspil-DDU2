extends Control

@onready var cutscene: VideoStreamPlayer = $Cutscene
@onready var cutscene_corner: VideoStreamPlayer = $Cutscene/Cutscene_Corner

func play():
	cutscene.play()
	cutscene_corner.play()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_cutscene_finished() -> void:
	pass # Replace with function body.
