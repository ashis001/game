shader_type spatial;
render_mode ambient_light_disabled, cull_back;
// Trunks and stalks: rough bark, moss on the root and the weather side, wet and dark near the ground. COLOR tints, COLOR.a = how much moss.
global uniform vec3 hero; global uniform vec3 lens;
uniform sampler2D bark : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D bark_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D soft : filter_linear_mipmap, repeat_enable; uniform float far_ = 110.0;
#include "sway.gdshaderinc"
global uniform vec3 amb;
varying vec3 wp; varying float h; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; h = VERTEX.y; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); VERTEX += to_local(MODEL_MATRIX, sway_(MODEL_MATRIX[3].xyz, VERTEX.y * length(MODEL_MATRIX[1].xyz), 1.0 + UV2.x, TIME)); }
void fragment(){
	float gap = length(wp - lens); if (gap > far_) discard;
	vec3 b = mix(texture(bark, UV, -0.7).rgb, textureLod(bark, UV, 4.0).rgb, 0.45); float l = dot(b, vec3(0.33)); float n = texture(soft, wp.xz * 0.09 + wp.y * 0.05).g; float n2 = texture(soft, UV * vec2(0.8,0.5) + wp.y * 0.11).b;
	float k = COLOR.a * smoothstep(0.52, 0.86, n * 0.8 + n2 * 0.25 + 0.34 * exp(-max(h, 0.0) * 0.75) + (wn.x * 0.7 - wn.z * 0.5) * 0.16 + wn.y * 0.25);
	vec3 q = mix(vec3(l), b, 0.6) * COLOR.rgb * vec3(1.02,0.96,0.88) * (0.72 + l * 0.95); q *= 0.84 + 0.32 * texture(soft, wp.yy * 0.02 + wp.xz * 0.02).r; vec3 m = mix(vec3(0.060,0.105,0.030), vec3(0.165,0.250,0.065), clamp(n2 * 0.8 + l * 0.5, 0.0, 1.0)); q = mix(q, m, k * 0.8);
	float foot = smoothstep(-0.3, 1.6, h); q *= mix(0.62, 1.0, foot); q = mix(q, vec3(dot(q, vec3(0.33))) * vec3(0.62,0.86,0.80), smoothstep(14.0, 70.0, gap) * 0.5); ALBEDO = q; AO = 1.0; NORMAL_MAP = texture(bark_n, UV, -0.7).rgb; NORMAL_MAP_DEPTH = 0.9 * (1.0 - k * 0.5); ROUGHNESS = mix(0.72, 0.92, k); SPECULAR = 0.25;
	EMISSION = ALBEDO * amb * mix(0.70, 1.0, foot) * (0.92 + 0.25 * (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
}
void light(){ float w = smoothstep(-0.45, 1.0, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * w * 0.62; }
