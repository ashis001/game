// Four-layer ground painted by station_splat (grass, dirt, ballast, concrete) with macro variation and damp patches.
shader_type spatial;
// Phones use the plain mipmap filter: cheaper, and some drivers only allow 16 sampler slots.
#if CURRENT_RENDERER == RENDERER_MOBILE
#define TEX_FILTER filter_linear_mipmap
#else
#define TEX_FILTER filter_linear_mipmap_anisotropic
#endif
uniform sampler2D splat : filter_linear, repeat_disable;
uniform sampler2D alb0 : source_color, TEX_FILTER, repeat_enable;
uniform sampler2D alb1 : source_color, TEX_FILTER, repeat_enable;
uniform sampler2D alb2 : source_color, TEX_FILTER, repeat_enable;
uniform sampler2D alb3 : source_color, TEX_FILTER, repeat_enable;
uniform sampler2D nrm0 : hint_normal, TEX_FILTER, repeat_enable;
uniform sampler2D nrm1 : hint_normal, TEX_FILTER, repeat_enable;
uniform sampler2D nrm2 : hint_normal, TEX_FILTER, repeat_enable;
uniform sampler2D nrm3 : hint_normal, TEX_FILTER, repeat_enable;
uniform vec3 tint0; uniform vec3 tint1; uniform vec3 tint2; uniform vec3 tint3;
uniform vec4 tiles; uniform vec4 rect;
uniform sampler2D hmap : filter_linear, repeat_disable; uniform bool hilly = false;
varying vec3 wp;
float hgt_at(vec2 u) { vec2 g = vec2(textureSize(hmap, 0)); return texture(hmap, (u - rect.xy + 0.5) / g).r; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (hilly) {
		vec2 u = vec2(-wp.x, wp.z); float y = hgt_at(u); VERTEX.y += y; wp.y += y;
		NORMAL = normalize(vec3(hgt_at(u + vec2(1, 0)) - hgt_at(u - vec2(1, 0)), 2.0, hgt_at(u - vec2(0, 1)) - hgt_at(u + vec2(0, 1))));
	}
}
void fragment() {
	vec2 u = vec2(-wp.x, wp.z);                       // the level data's x runs the other way
	vec4 s = texture(splat, (u - rect.xy) / rect.zw);
	vec4 w = vec4(s.rgb, max(0.0, 1.0 - s.r - s.g - s.b));
	vec3 a0 = texture(alb0, u / tiles.x).rgb * tint0, a1 = texture(alb1, u / tiles.y).rgb * tint1;
	vec3 a2 = texture(alb2, u / tiles.z).rgb * tint2, a3 = texture(alb3, u / tiles.w).rgb * tint3;
	// let the brighter grains win at the seams instead of a plain cross-fade
	vec4 hgt = vec4(dot(a0, vec3(0.5)), dot(a1, vec3(0.5)), dot(a2, vec3(0.5)), dot(a3, vec3(0.4))) * 0.5 + w;
	float m = max(max(hgt.x, hgt.y), max(hgt.z, hgt.w)) - 0.22;
	w = max(hgt - m, 0.0) * step(0.004, w); w /= max(dot(w, vec4(1.0)), 1e-4);
	float wet = hilly ? smoothstep(-0.3, -1.3, wp.y) : 0.0;
	float macro = noise(u * 0.11) * 0.6 + noise(u * 0.43 + 7.0) * 0.4;
	float damp = smoothstep(0.56, 0.74, noise(u * 0.21 + 31.0) * 0.7 + noise(u * 0.9) * 0.3) * w.w;
	ALBEDO = (a0 * w.x + a1 * w.y + a2 * w.z + a3 * w.w) * mix(0.72, 1.18, macro) * mix(1.0, 0.5, max(damp, wet));
	NORMAL_MAP = texture(nrm0, u / tiles.x).rgb * w.x + texture(nrm1, u / tiles.y).rgb * w.y + texture(nrm2, u / tiles.z).rgb * w.z + texture(nrm3, u / tiles.w).rgb * w.w;
	NORMAL_MAP_DEPTH = mix(1.0, 0.25, damp);
	ROUGHNESS = mix(0.94, 0.22, damp);
	SPECULAR = 0.35;
}
