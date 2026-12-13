extends Button

@onready var shape: Polygon2D = $Shape

@export var slant := 16.0
@export var button_color := Color("#bd85bd")

func _ready():
	size = Vector2(280, 80)
	custom_minimum_size = Vector2(280, 80)

	# Keep the button background transparent
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())

	add_theme_color_override("font_color", Color.WHITE)

	# Draw the polygon behind the button text
	shape.show_behind_parent = true

	resized.connect(update_shape)
	update_shape()

func update_shape():
	var w = size.x
	var h = size.y

	shape.color = button_color

	shape.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(w, slant),
		Vector2(w - 4, h),
		Vector2(0, h - slant * 0.6)
	])

# Make the clickable area match the polygon
func _has_point(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point, shape.polygon)
