shader_type spatial;
// Cheap ground for Smooth/Lite presets: same colours and path/arena layout as terrain.gdshader,
// but 2 texture reads instead of 7 and no normal mapping (fill-rate is what kills weak GPUs).
render_mode specular_disabled;

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 grass_a : source_color = vec3(0.05, 0.12, 0.03);
uniform vec3 grass_b : source_color = vec3(0.11, 0.21, 0.05);
uniform vec3 dirt_a : source_color = vec3(0.26, 0.19, 0.12);
uniform vec3 dirt_b : source_color = vec3(0.38, 0.29, 0.18);
uniform vec3 stone : source_color = vec3(0.36, 0.36, 0.34);
uniform float wet = 0.0;

varying vec2 wp;
varying float slope;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	slope = 1.0 - smoothstep(0.62, 0.82, NORMAL.y);
}

void fragment() {
	float n1 = texture(noise_tex, wp * 0.05).r;
	float n3 = texture(noise_tex, wp * 0.6).r;
	vec3 grass = mix(grass_a, grass_b, smoothstep(0.25, 0.75, n1)) * (0.85 + n3 * 0.3);
	vec3 dirt = mix(dirt_a, dirt_b, n3) * (0.85 + n1 * 0.3);
	float path = smoothstep(0.15, 0.85, COLOR.r + (n1 - 0.5) * 0.5);
	vec3 col = mix(grass, dirt, path);
	vec3 rock = mix(stone, grass_b * 2.0, 0.2) * (0.7 + n3 * 0.5);
	col = mix(col, rock, slope);
	vec2 tile = fract(wp * 0.5 + vec2(floor(wp.y * 0.5) * 0.5, 0.0));
	float grout = step(0.05, tile.x) * step(0.05, tile.y) * step(tile.x, 0.95) * step(tile.y, 0.95);
	vec3 stones = stone * (0.7 + n1 * 0.45) * mix(0.5, 1.0, grout);
	col = mix(col, stones, smoothstep(0.2, 0.9, COLOR.g));
	ALBEDO = col;
	ROUGHNESS = mix(0.95, 0.5, wet);
}
