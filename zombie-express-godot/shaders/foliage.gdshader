// Grass, weeds, bushes and trees: cut-out, two-sided, gusting wind, light through the leaves.
// Anything standing between the camera and the player dissolves so the fight stays readable.
shader_type spatial;
// Phones use the plain mipmap filter: cheaper, and some drivers only allow 16 sampler slots.
#if CURRENT_RENDERER == RENDERER_MOBILE
#define TEX_FILTER filter_linear_mipmap
#else
#define TEX_FILTER filter_linear_mipmap_anisotropic
#endif
render_mode world_vertex_coords, cull_disabled, depth_prepass_alpha, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D albedo_tex : source_color, TEX_FILTER;
uniform vec3 tint = vec3(1.0);            // linear
uniform float cutoff = 0.4;
uniform bool clip_alpha = true;
uniform float bend = 0.35;
uniform float flutter = 0.0;
uniform float translucency = 0.5;
uniform float up_normal = 0.0;
uniform float variation = 0.4;
uniform bool dissolve = false;
global uniform vec4 ze_wind;
global uniform vec3 ze_player;
varying float shade;
varying vec3 wpos;
varying vec3 vnormal;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 w = VERTEX;
	float h = max(0.0, w.y - root.y);
	float gust = smoothstep(0.25, 0.8, noise(root.xz * 0.16 - ze_wind.xy * ze_wind.w * 0.16));
	float lean = bend * h * (0.12 + gust) * ze_wind.z;
	w.xz += ze_wind.xy * lean;
	w.y -= lean * lean * 0.5 / max(h, 0.05);
	vec3 ph = w * 2.3 + TIME * vec3(2.1, 2.7, 1.9);
	w += (sin(ph.yzx) + sin(ph.zxy * 1.7)) * 0.5 * flutter * clamp(h, 0.0, 1.0) * (0.4 + gust) * ze_wind.z;
	wpos = w;
	VERTEX = w;
	vec3 wn = normalize(mix(normalize(NORMAL), vec3(0.0, 1.0, 0.0), up_normal));
	NORMAL = wn;
	vnormal = (VIEW_MATRIX * vec4(wn, 0.0)).xyz;
	shade = mix(1.0 - variation * 0.75, 1.0 + variation * 0.5, hash(root.xz));
}
void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (clip_alpha && t.a < cutoff) discard;
	if (dissolve && !IN_SHADOW_PASS) {
		vec3 a = CAMERA_POSITION_WORLD, b = ze_player + vec3(0.0, 1.0, 0.0), ab = b - a;
		float k = clamp(dot(wpos - a, ab) / dot(ab, ab), 0.0, 1.0);
		float d = distance(wpos, a + ab * k);
		float keep = max(smoothstep(1.6, 4.2, d), smoothstep(0.90, 0.97, k));
		float dith = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (keep < dith + 0.02) discard;
	}
	ALBEDO = t.rgb * tint * shade;
	NORMAL = normalize(vnormal);
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	BACKLIGHT = ALBEDO * translucency;
}
