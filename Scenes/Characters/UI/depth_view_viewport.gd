extends SubViewport

@onready var submarine: CharacterBody2D = %Submarine
@onready var depth_scale: Sprite2D = $Depth_Scale

var scroll_scale = 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	depth_scale.position.y = -submarine.global_position.y*scroll_scale
