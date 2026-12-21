shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_concrete : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_asphalt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D splat_noise : filter_linear_mipmap, repeat_enable;

uniform float uv_scale = 0.22;
uniform float splat_scale = 0.035;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * uv_scale;
	vec2 suv = world_pos.xz * splat_scale;

	float n1 = texture(splat_noise, suv).r;
	float n2 = texture(splat_noise, suv * 2.7 + vec2(0.37, 0.71)).r;

	vec3 c_conc = texture(tex_concrete, uv).rgb * vec3(0.86, 0.86, 0.84);
	vec3 c_asph = texture(tex_asphalt, uv * 1.15).rgb * vec3(0.72, 0.74, 0.76);
	vec3 c_dirt = texture(tex_dirt, uv * 0.9).rgb * vec3(0.55, 0.46, 0.36);

	float w_asph = smoothstep(0.38, 0.62, n1);
	float w_dirt = smoothstep(0.56, 0.76, n2);

	vec3 col = mix(c_conc, c_asph, w_asph);
	col = mix(col, c_dirt, w_dirt * 0.65);

	ALBEDO = col;
	NORMAL_MAP = texture(tex_normal, uv).rgb;
	NORMAL_MAP_DEPTH = 0.95;
	ROUGHNESS = mix(0.88, 0.76, w_asph);
	METALLIC = 0.02;
}
