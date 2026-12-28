shader_type spatial;
// Trunks: long strokes of paint, moss at the foot and on the weather side.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform vec3 tone : source_color = vec3(0.47,0.36,0.29); global uniform vec3 lens; global uniform vec3 hero;
#include "sway.gdshaderinc"
varying vec3 wp; varying vec3 wn; varying float h;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); h = VERTEX.y; VERTEX += to_local(MODEL_MATRIX, sway_(MODEL_MATRIX[3].xyz, VERTEX.y * length(MODEL_MATRIX[1].xyz), 1.0, TIME)); }
float dots(vec2 p){ return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
void fragment(){
	if (!IN_SHADOW_PASS) { float n = dots(FRAGCOORD.xy); vec3 a = hero + vec3(0.0,0.95,0.0) - lens; float t = dot(wp - lens, a) / max(dot(a,a), 0.01); if (length(wp - lens) < 0.5 || (t > 0.0 && t < 0.85 && length(wp - lens - a * t) < 0.45 + n * 0.35)) discard; }
	vec3 s = texture(brush, UV * vec2(0.55,0.42)).rgb; float l = clamp((s.b - 0.5) * 1.4 + (s.g - 0.5) * 0.5 + 0.5, 0.0, 1.0); vec3 c = tone * mix(vec3(0.52,0.48,0.55), vec3(1.35,1.28,1.12), l); float m = 0.55 * exp(-max(h, 0.0) * 0.9) + wn.y * 0.45 + (s.r - 0.5) * 0.9 + wn.x * 0.12; c = mix(c, mix(vec3(0.075,0.135,0.028), vec3(0.175,0.250,0.050), s.g), smoothstep(0.42, 0.56, m)); ALBEDO = c * mix(0.60, 1.0, COLOR.r); ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light(){ float w = smoothstep(-0.25, 0.85, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * w; }
