shader_type spatial;
// Ground: macro/micro colour variation, normal-mapped detail, worn dirt path,
// slope rock and the paved arena. Colours come from the level's biome.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D detail_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 grass_a : source_color = vec3(0.05, 0.12, 0.03);
uniform vec3 grass_b : source_color = vec3(0.11, 0.21, 0.05);
uniform vec3 dirt_a : source_color = vec3(0.26, 0.19, 0.12);
uniform vec3 dirt_b : source_color = vec3(0.38, 0.29, 0.18);
uniform vec3 stone : source_color = vec3(0.36, 0.36, 0.34);
uniform float wet = 0.0;

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = NORMAL;
}

void fragment() {
	vec2 p = world_pos.xz;
	float n0 = texture(noise_tex, p * 0.012).r;
	float n1 = texture(noise_tex, p * 0.05).r;
	float n2 = texture(noise_tex, p * 0.31).r;
	float n3 = texture(noise_tex, p * 1.7).r;
	vec3 grass = mix(grass_a, grass_b, smoothstep(0.25, 0.75, n1));
	grass *= 0.75 + n0 * 0.45;
	grass *= 0.88 + n3 * 0.22;
	vec3 dirt = mix(dirt_a, dirt_b, n2) * (0.82 + n1 * 0.3) * (0.9 + n3 * 0.2);
	float path = smoothstep(0.15, 0.85, COLOR.r + (n2 - 0.5) * 0.55);
	// wheel/foot ruts: darker, damp strips along the path
	float ruts = path * smoothstep(0.55, 0.7, n3) * 0.25;
	vec3 col = mix(grass, dirt, path) * (1.0 - ruts);
	vec3 rock = texture(rock_tex, p * 0.12).rgb * mix(vec3(0.85), grass_b * 3.0, 0.15);
	float slope = 1.0 - smoothstep(0.62, 0.82, world_nrm.y);
	col = mix(col, rock, slope);
	float arena = smoothstep(0.2, 0.9, COLOR.g);
	vec2 tile = fract(p * 0.5 + vec2(floor(p.y * 0.5) * 0.5, 0.0));
	float grout = smoothstep(0.0, 0.06, tile.x) * smoothstep(0.0, 0.06, tile.y) * smoothstep(1.0, 0.94, tile.x) * smoothstep(1.0, 0.94, tile.y);
	vec3 stones = stone * (0.7 + n2 * 0.45) * mix(0.45, 1.0, grout) * (0.9 + n3 * 0.2);
	col = mix(col, stones, arena);
	ALBEDO = col;
	vec3 nm = texture(detail_normal, p * 0.35).rgb;
	vec3 nm2 = texture(detail_normal, p * 0.09).rgb;
	NORMAL_MAP = mix(nm, nm2, 0.5);
	NORMAL_MAP_DEPTH = mix(0.9, 1.6, max(path, arena));
	float damp = clamp(ruts * 3.0 + wet, 0.0, 1.0);
	ROUGHNESS = mix(mix(0.95, 0.75, arena), 0.45, damp);
	SPECULAR = 0.35;
	AO = mix(1.0, 0.55, (1.0 - grout) * arena) * (0.85 + n3 * 0.15);
	AO_LIGHT_AFFECT = 0.4;
}
