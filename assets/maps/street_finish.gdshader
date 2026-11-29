shader_type canvas_item;
global uniform bool original_art;

float rim(vec2 p, vec2 center, vec2 width) {
	return 1.0 - smoothstep(0.18, 1.0, length((p - center) / width));
}

void fragment() {
	vec2 steps = vec2(960.0, 480.0);
	vec2 uv = original_art ? (floor(UV * steps) + 0.5) / steps : UV;
	vec4 ink = texture(TEXTURE, uv);
	float gray = dot(ink.rgb, vec3(0.24, 0.68, 0.08));
	ink.rgb = mix(ink.rgb, vec3(gray), 0.14);
	// Moon-facing roof courses, sills and brick edges stay separate from lamp pools.
	vec2 p = uv * vec2(1774.0, 887.0);
	float moon = rim(p, vec2(575, 104), vec2(109, 12))
		+ rim(p, vec2(797, 181), vec2(30, 7))
		+ rim(p, vec2(1078, 212), vec2(39, 10))
		+ rim(p, vec2(1288, 181), vec2(33, 8))
		+ rim(p, vec2(1488, 165), vec2(9, 99))
		+ rim(p, vec2(1733, 87), vec2(38, 13))
		+ rim(p, vec2(671, 277), vec2(30, 8));
	ink.rgb += vec3(0.23, 0.037, 0.066) * moon * smoothstep(0.10, 0.44, gray);
	COLOR = ink;
}
