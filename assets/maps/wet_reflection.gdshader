shader_type canvas_item;

uniform float phase = 0.0;

void fragment() {
	vec2 shape = UV * 2.0 - 1.0;
	float edge = 1.0 - smoothstep(0.28, 1.0, length(shape));
	vec2 p = floor(UV * vec2(28.0, 22.0));
	float grain = sin(p.x * 1.9 + p.y * 2.8) * sin(p.y * 1.7 + p.x * 0.4);
	float ripples = sin(p.y * 0.94 - TIME * 2.6 + sin(p.x * 0.39 + phase));
	float flicker = 0.74 + 0.16 * sin(TIME * 4.3 + phase) + 0.10 * sin(TIME * 7.1 - phase);
	float surface = smoothstep(0.36, 0.94, ripples * 0.67 + grain * 0.33);
	COLOR.a *= edge * surface * flicker;
}
