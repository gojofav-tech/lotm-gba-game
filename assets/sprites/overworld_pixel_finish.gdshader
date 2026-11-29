shader_type canvas_item;
global uniform bool original_art;
// Half-world-unit pixels match Klein's 32x48 art displayed at 16x24.
uniform vec4 frame_pixels;
uniform vec2 pixel_grid = vec2(32.0, 48.0);

void fragment() {
	vec2 local_uv = (UV / TEXTURE_PIXEL_SIZE - frame_pixels.xy) / frame_pixels.zw;
	vec2 sample_uv = (floor(local_uv * pixel_grid) + vec2(0.5)) / pixel_grid;
	sample_uv = clamp(sample_uv, vec2(0.5) / pixel_grid, vec2(1.0) - vec2(0.5) / pixel_grid);
	COLOR = texture(TEXTURE, original_art ? (frame_pixels.xy + sample_uv * frame_pixels.zw) * TEXTURE_PIXEL_SIZE : UV);
}
