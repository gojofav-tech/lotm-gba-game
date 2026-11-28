shader_type canvas_item;
render_mode unshaded;

uniform float wharf_y = 599.0;
uniform vec4 pier_edges = vec4(541.0, 713.0, 1094.0, 1320.0);
varying vec2 map_pixel;

void vertex() {
	map_pixel = VERTEX;
}

void fragment() {
	vec2 p = floor(map_pixel * 0.5) * 2.0;
	float downstream = p.x * 0.041 + p.y * 0.031 - TIME * 1.15;
	float wave = sin(p.y * 0.21 + sin(downstream) * 1.2 - TIME * 2.15);
	float breaks = smoothstep(0.1, 0.9, sin(downstream * 2.0 + p.y * 0.061));
	float crest = smoothstep(0.67, 0.98, wave) * breaks;

	// The plank edges diverge slightly in the source artwork.
	float deck_length = clamp((p.y - wharf_y) / 175.0, 0.0, 1.0);
	vec4 edge = pier_edges + vec4(-27.0, 3.0, 28.0, 24.0) * deck_length;
	vec4 distance_to_edge = abs(vec4(p.x) - edge);
	float alongside = min(min(distance_to_edge.x, distance_to_edge.y),
		min(distance_to_edge.z, distance_to_edge.w));
	float bank = min(abs(p.y - wharf_y), alongside + max(0.0, p.y - 799.0) * 0.6);
	float lapping = (1.0 - smoothstep(3.0, 31.0, bank)) * crest;
	COLOR = vec4(0.49, 0.63, 0.65, crest * 0.13 + lapping * 0.17);
}
