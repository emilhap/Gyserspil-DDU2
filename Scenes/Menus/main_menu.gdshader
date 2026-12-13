shader_type canvas_item;

// Controls how much narrower the right side is compared to the left (0.0 to 0.5)
uniform float perspective_taper : hint_range(0.0, 0.5) = 0.15;

void vertex() {
	// Check if the vertex is on the right side of the control node
	if (VERTEX.x > 0.0) {
		// Calculate the center height of the container
		// Note: In Godot 4 shaders, VERTEX is local to the control node layout.
	}
}

void fragment() {
	// Normalize UV coordinates to handle perspective mapping mapping
	vec2 uv = UV;
	
	// Linearly interpolate the Y scale from left (1.0) to right (1.0 - perspective_taper)
	float scale_y = mix(1.0, 1.0 - perspective_taper, uv.x);
	
	// Shift the UV vertically so it scales evenly from the center line
	uv.y = (uv.y - 0.5) / scale_y + 0.5;
	
	// Keep pixels transparent if they are warped outside the original texture bounds
	if (uv.y < 0.0 || uv.y > 1.0) {
		discard;
	}
	
	// Output the final warped pixels
	COLOR = texture(TEXTURE, uv);
}
