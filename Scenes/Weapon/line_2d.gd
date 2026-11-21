extends Line2D
@onready var harpoon_projectile: Area2D = $"../../../../../Harpoon_Projectile"
@onready var nozzle: Node2D = $".."


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _physics_process(delta: float) -> void:
	global_rotation = 0
	set_point_position(1, harpoon_projectile.global_position-nozzle.global_position)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
