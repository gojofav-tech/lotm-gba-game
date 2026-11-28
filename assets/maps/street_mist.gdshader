shader_type canvas_item;
render_mode unshaded;

uniform float low_haze = 0.0;

void fragment() {
	float drift = UV.x * 15.0 - TIME * 0.22;
	float layers = 0.55 + 0.23 * sin(drift + UV.y * 17.0)
		+ 0.13 * sin(drift * 2.3 - UV.y * 29.0);
	float edges = (1.0 - smoothstep(0.01, 0.22, UV.y))
		+ smoothstep(0.79, 1.0, UV.y);
	float bank = 0.69 + 0.048 * sin(UV.x * 10.0 - TIME * 0.46);
	float ground_mist = (1.0 - smoothstep(0.02, 0.21, abs(UV.y - bank))) * low_haze;
	COLOR = vec4(0.55, 0.59, 0.67, layers * (edges * 0.16 + ground_mist));
}
