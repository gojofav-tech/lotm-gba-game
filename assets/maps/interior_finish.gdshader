shader_type canvas_item;
global uniform bool original_art;
uniform bool light_pixelation = false;
uniform vec2 sample_grid = vec2(480.0, 320.0);
uniform vec4 detail_region = vec4(-1.0);
uniform vec2 detail_grid = vec2(680.0, 340.0);
uniform float edge_darkness : hint_range(0.0, 0.5) = 0.18;
uniform vec2 light_center = vec2(0.5, 0.5);
uniform bool preserve_desk_and_chair = false;
uniform float ambient_dimming : hint_range(0.0, 0.6) = 0.0;
uniform float distant_desaturation : hint_range(0.0, 1.0) = 0.0;
uniform int wind_canopy_count = 0;
uniform vec4 wind_canopies[8]; // Center and inverse radii in source pixels.

float inside_rect(vec2 p, vec4 rect) {
	return step(rect.x, p.x) * step(rect.y, p.y) * step(p.x, rect.z) * step(p.y, rect.w);
}

vec2 foliage_motion(vec2 pixel) {
	for (int index = 0; index < wind_canopy_count; index++) {
		vec4 canopy = wind_canopies[index];
		vec2 relative = (pixel - canopy.xy) * canopy.zw;
		float radius_squared = dot(relative, relative);
		if (radius_squared < 1.0) {
			float falloff = 1.0 - smoothstep(0.18, 1.0, radius_squared);
			float phase = TIME * 1.55 - canopy.x * 0.009 + relative.y * 0.8;
			float gust = sin(phase) + 0.26 * sin(phase * 2.1 + relative.x);
			return vec2(7.0 * gust, 2.1 * sin(phase + 0.9)) * falloff;
		}
	}
	return vec2(0.0);
}

void fragment() {
	vec2 sample_uv = UV;
	if (wind_canopy_count > 0) {
		vec2 motion = foliage_motion(UV / TEXTURE_PIXEL_SIZE);
		if (dot(motion, motion) > 0.001) {
			vec3 base = texture(TEXTURE, UV).rgb;
			float leaf_color = smoothstep(0.015, 0.15, base.g - base.b);
			sample_uv -= motion * TEXTURE_PIXEL_SIZE * leaf_color;
		}
	}
	vec2 uv = sample_uv;
	float protected_area = max(inside_rect(UV, vec4(0.369, 0.265, 0.631, 0.466)),
		inside_rect(UV, vec4(0.468, 0.434, 0.531, 0.563)));
	if (original_art && light_pixelation && !(preserve_desk_and_chair && protected_area > 0.5)) {
		vec2 grid = inside_rect(UV, detail_region) > 0.5 ? detail_grid : sample_grid;
		uv = (floor(sample_uv * grid) + vec2(0.5)) / grid;
	}
	vec4 color = texture(TEXTURE, uv);
	float edge = pow(abs(UV.x - 0.5) * 2.0, 2.0);
	float outside_light = smoothstep(0.18, 0.48, distance(UV, light_center));
	color.rgb *= 1.0 - edge_darkness * edge * outside_light;
	float lamp_distance = length((UV - light_center) * vec2(1.5, 1.0));
	float unlit = smoothstep(0.07, 0.46, lamp_distance);
	float luminance = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
	color.rgb = mix(color.rgb, vec3(luminance), distant_desaturation * unlit);
	color.rgb *= 1.0 - ambient_dimming * unlit;
	COLOR = color;
}
