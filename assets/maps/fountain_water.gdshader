shader_type canvas_item;
render_mode unshaded;

uniform vec2 splash_center = vec2(880.0, 552.0);
varying vec2 map_pixel;

void vertex() {
	map_pixel = VERTEX;
}

void fragment() {
	vec2 pixel = floor(map_pixel / 2.0) * 2.0;
	vec2 position = pixel - splash_center;
	float radius = length(position * vec2(1.0, 2.6));
	float crest = sin(radius * 0.32 - TIME * 5.7);
	float glint = sin(pixel.x * 0.16 + pixel.y * 0.11 + TIME * 1.7);
	float reflection = smoothstep(0.67, 0.99, crest) * smoothstep(0.2, 0.93, glint);
	COLOR = vec4(0.62, 0.81, 0.75, reflection * 0.38);
}
