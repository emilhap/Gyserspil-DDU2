extends SubViewportContainer
@onready var submarine: CharacterBody2D = %Submarine
@onready var depth_scale: Sprite2D = $SubViewport/Depth_Scale

var scroll_scale = 0.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	depth_scale.position.y = -submarine.global_position.y*scroll_scale
