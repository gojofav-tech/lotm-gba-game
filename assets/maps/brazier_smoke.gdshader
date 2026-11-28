shader_type canvas_item;
uniform float phase = 0.0;

void fragment() {
	vec2 p = UV;
	float density = 0.0;
	for (int i = 0; i < 7; i++) {
		float age = fract(TIME * 0.19 + float(i) / 7.0 + phase);
		float sway = sin(age * 7.0 + TIME * 0.7 + float(i)) * 0.08;
		vec2 center = vec2(0.5 + age * 0.14 + sway * age, 0.96 - age * 0.89);
		vec2 radius = vec2(0.075 + age * 0.17, 0.055 + age * 0.065);
		float puff = 1.0 - smoothstep(0.25, 1.0, length((p-center) / radius));
		density += puff * sin(age * 3.14159) * 0.22;
	}
	COLOR = vec4(0.62,0.63,0.65,min(density,0.40));
}
