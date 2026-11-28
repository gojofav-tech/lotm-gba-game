shader_type canvas_item;
render_mode unshaded;

void fragment() {
	float distance_from_center = length((UV - vec2(0.5)) * 2.0);
	COLOR = vec4(0.05, 0.045, 0.065, 0.46 * (1.0 - smoothstep(0.05, 1.0, distance_from_center)));
}
