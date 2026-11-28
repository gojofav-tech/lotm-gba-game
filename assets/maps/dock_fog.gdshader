shader_type canvas_item;
render_mode unshaded;

void fragment() {
	float time = TIME * 0.14;
	float drift = UV.x * 7.0 - time;
	float bank = 0.73 + sin(drift * 0.89 + 0.9) * 0.045;
	float river = 0.93 + sin(drift * 1.27 - time * 0.47) * 0.054;
	float strands = 0.48 + 0.27 * sin(drift * 1.4 + 2.2)
		+ 0.21 * sin(drift * 2.6 - UV.y * 17.0);
	float bank_fog = 1.0 - smoothstep(0.012, 0.100, abs(UV.y - bank));
	float river_fog = 1.0 - smoothstep(0.018, 0.133, abs(UV.y - river));
	float density = (bank_fog * 0.19 + river_fog * 0.23) * strands;
	COLOR = vec4(0.60, 0.68, 0.73, density);
}
