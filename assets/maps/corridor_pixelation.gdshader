shader_type canvas_item;

// Two samples per world unit: mild pixelation, without moving any geometry.
uniform vec2 sample_grid = vec2(960.0, 320.0);

void fragment() {
	vec2 pixel_uv = (floor(UV * sample_grid) + vec2(0.5)) / sample_grid;
	COLOR = texture(TEXTURE, pixel_uv);
}
