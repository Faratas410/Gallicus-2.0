shader_type canvas_item;
render_mode unshaded;
uniform float wear : hint_range(0.0, 1.0) = 0.0;
// Pixel-art treatment: 0 keeps the painted source. A value N snaps the image
// to a grid N art pixels tall (360 = 640x360 cells, 2x2 pixels of the
// 1280x720 viewport) and maps every cell to the closed palette strip.
uniform float pixel_rows = 0.0;
uniform sampler2D palette : filter_nearest, repeat_disable;
uniform int palette_size = 32;
varying vec4 tint;

void vertex() {
	// In fragment(), COLOR already includes the texture; keep the bare tint.
	tint = COLOR;
}

vec3 nearest_colour(vec3 colour) {
	vec3 best = colour;
	float best_distance = 1e9;
	for (int i = 0; i < palette_size; i++) {
		vec3 candidate = texture(palette, vec2((float(i) + 0.5) / float(palette_size), 0.5)).rgb;
		vec3 delta = (colour - candidate) * vec3(1.41, 2.0, 1.73);
		float distance = dot(delta, delta);
		if (distance < best_distance) {
			best_distance = distance;
			best = candidate;
		}
	}
	return best;
}

void fragment() {
	vec2 uv = UV;
	vec4 original = texture(TEXTURE, uv);
	float value = dot(original.rgb, vec3(0.299, 0.587, 0.114));
	// Gentle highlight roll-off and warm stone/paper harmony so the painted world
	// stays unified across menu, bench, book, ritual, and verdict without harsh quantization.
	vec3 warm_paper = vec3(value * 1.03, value * 0.99, value * 0.91);
	vec3 pigment = mix(original.rgb, warm_paper, 0.10 + wear * 0.45);
	float highlight = smoothstep(0.76, 1.0, value);
	pigment = mix(pigment, pigment * vec3(0.95, 0.92, 0.87), highlight * 0.35);
	float shadow = 1.0 - smoothstep(0.05, 0.42, value);
	pigment = mix(pigment, pigment * vec3(0.84, 0.86, 0.80), shadow * wear * 0.35);
	pigment *= 1.0 - wear * 0.21;
	// Subtle optional palette tinting only when pixel_rows is explicitly requested.
	if (pixel_rows > 0.0) {
		vec3 quantized = nearest_colour(pigment * tint.rgb);
		pigment = mix(pigment * tint.rgb, quantized, 0.18);
		COLOR = vec4(pigment, original.a * tint.a);
	} else {
		COLOR = vec4(pigment * tint.rgb, original.a * tint.a);
	}
}
