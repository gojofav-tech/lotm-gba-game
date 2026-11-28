shader_type canvas_item;
render_mode unshaded;

varying vec2 map_pixel;

void vertex() {
	map_pixel = VERTEX;
}

void fragment() {
	vec2 p = floor(map_pixel / 2.0) * 2.0;
	vec2 downstream = p - vec2(2.0, 13.5) * TIME;
	float crest = sin(downstream.y * 0.29 + sin(downstream.x * 0.047) * 0.64);
	float breaks = sin(downstream.x * 0.085 + sin(downstream.y * 0.19) * 0.9);
	float swell = smoothstep(-0.3, 0.94,
		sin(downstream.y * 0.067 + downstream.x * 0.024)
		+ 0.39 * sin(downstream.x * 0.037 - TIME * 0.59));
	float ripple = smoothstep(0.57, 0.96, crest) * smoothstep(0.22, 0.92, breaks) * swell;
	COLOR = vec4(0.49, 0.65, 0.64, ripple * 0.24);
}
