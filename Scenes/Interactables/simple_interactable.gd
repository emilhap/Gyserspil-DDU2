extends Area2D

@export var text_height: float

@onready var label: Label = $Label
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var sprite_2d: Sprite2D = $Sprite2D

var in_proximity = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.visible = false

func interact():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if in_proximity:
		label.visible = true
		if Input.is_action_just_pressed("Interact"):
			interact()
	else:
		label.visible = false

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		in_proximity = true

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		in_proximity = false
