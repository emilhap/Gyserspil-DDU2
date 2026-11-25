extends ProgressBar
@onready var submarine: CharacterBody2D = %Submarine

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_value = submarine.maximum_boost


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	value = submarine.amount_of_boost
