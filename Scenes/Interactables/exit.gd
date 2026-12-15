extends Area2D

@export var scene_path: String

@onready var label: Label = $Label
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var timer: Timer = $Timer
@onready var color_rect: ColorRect = $"../../../ColorRect"


var exiting = false

var in_proximity = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.visible = false

func interact():
	color_rect.fade_out = false
	exiting = true
	timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if in_proximity:
		label.visible = true
		if Input.is_action_just_pressed("Interact"):
			interact()
	else:
		label.visible = false
	if exiting and color_rect.color.a > 0.99:
		get_tree().change_scene_to_file("res://Scenes/Worlds/world_2.tscn")

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		in_proximity = true

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		in_proximity = false


func _on_timer_timeout() -> void:
	get_tree().change_scene_to_file(scene_path)
