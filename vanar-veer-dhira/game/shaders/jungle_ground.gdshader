shader_type spatial;
render_mode ambient_light_disabled;
// The floor of the jungle: soft grass green, darker moss under the trees, a smooth trodden trail with small stones. COLOR.r trail, COLOR.g green, COLOR.b shadow under trees.
#include "meadow.gdshaderinc"
uniform sampler2D soft : filter_linear_mipmap, repeat_enable; uniform sampler2D soil : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D soil_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D rock : source_color, filter_linear_mipmap, repeat_enable;
global uniform vec3 amb;
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = NORMAL; TANGENT = vec3(1,0,0); BINORMAL = vec3(0,0,1); }
void fragment(){
	vec2 p = w.xz; vec3 n = normalize(wn); vec3 a = texture(soft, p * 0.13, -0.7).rgb; vec3 b = texture(soft, p * 0.41 + 0.2, -0.7).rgb; float brush = (a.b - 0.5) * 0.55 + (b.b - 0.5) * 0.45;
	vec3 g = meadow(soft, p) * (1.0 + brush * 0.9); vec3 wood = mix(vec3(0.050,0.072,0.026), vec3(0.120,0.112,0.050), a.g) * (1.0 + brush * 1.2); g = mix(g, wood, smoothstep(0.30, 0.02, COLOR.g + (a.g - 0.5) * 0.35) * 0.8);
	vec3 t = texture(soil, p * 0.30, -0.7).rgb; float tl = dot(t, vec3(0.33)); vec3 earth = mix(vec3(0.150,0.098,0.055), vec3(0.290,0.205,0.120), clamp(a.g * 0.9 + (a.r - 0.5) * 0.5 + brush * 0.5, 0.0, 1.0)); earth *= mix(1.0, 0.45 + tl * 3.4, 0.45);
	float edge = COLOR.r + ((a.g - 0.5) * 0.5 + brush * 0.5) * step(0.02, COLOR.r); float path = smoothstep(0.34, 0.58, edge); g *= 1.0 - 0.25 * smoothstep(0.12, 0.40, edge) * (1.0 - path); vec3 c = mix(g, earth, path);
	float steep = smoothstep(0.80, 0.62, n.y); vec3 k = (abs(n.x) > abs(n.z)) ? texture(rock, w.zy * 0.16).rgb : texture(rock, w.xy * 0.16).rgb; c = mix(c, mix(vec3(dot(k, vec3(0.33))), k, 0.5) * vec3(0.62,0.62,0.52), steep * 0.75);
	float gap = length(VERTEX); float far = smoothstep(18.0, 75.0, gap); float dark = 1.0 - COLOR.b; c = mix(c, vec3(dot(c, vec3(0.3,0.55,0.15))) * vec3(0.55,0.88,0.66), far * 0.55); ALBEDO = c * mix(vec3(0.42,0.52,0.50), vec3(1.0), dark); AO = 1.0;
	NORMAL_MAP = mix(vec3(0.5,0.5,1.0), texture(soil_n, p * 0.30, -0.7).rgb, path * 0.8 + 0.1); NORMAL_MAP_DEPTH = 0.9; ROUGHNESS = 0.95; SPECULAR = 0.12;
	EMISSION = ALBEDO * amb * mix(0.72, 1.0, dark) * vec3(1.02,1.08,1.04);
}
void light(){ float s = smoothstep(-0.30, 0.95, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * s * 0.52 * vec3(1.0,0.97,0.86); }
