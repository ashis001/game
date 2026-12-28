shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
// Crowns painted in three tones: deep shade, body, sunlit leaves. COLOR: r light in the crown, g its own number, b 0 = the dark heart. Never a leaf between the camera and Dhira.
global uniform vec3 hero; global uniform vec3 lens; global uniform vec3 feet;
uniform sampler2D tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform vec3 deep : source_color = vec3(0.10,0.24,0.20); uniform vec3 mid : source_color = vec3(0.27,0.47,0.16); uniform vec3 high : source_color = vec3(0.66,0.75,0.28); uniform float cut = 0.45; uniform float flutter = 1.0; uniform float low_ = 0.0;
#include "sway.gdshaderinc"
varying vec3 wp; varying vec3 vn; varying float own;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; own = fract(sin(dot(floor(o.xz * 3.0), vec2(12.9,78.2))) * 43758.5); float hs = length(MODEL_MATRIX[1].xyz);
	VERTEX += to_local(MODEL_MATRIX, sway_(o, VERTEX.y * hs, 1.0, TIME)) + NORMAL * sin(TIME * 1.9 + wp.x * 1.3 + wp.y * 1.1 + wp.z * 1.2 + COLOR.g * 6.0) * (0.018 + 0.03 * wind) * COLOR.b * flutter;
	vn = normalize((MODELVIEW_MATRIX * vec4(NORMAL,0.0)).xyz);
}
float dots(vec2 p){ return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
void fragment(){
	vec4 c = texture(tex, UV); vec2 sz = vec2(textureSize(tex, 0)); vec2 dx = dFdx(UV*sz), dy = dFdy(UV*sz); float mip = max(0.0, 0.5 * log2(max(dot(dx,dx), dot(dy,dy)))); float gap = length(wp - lens);
	if (!IN_SHADOW_PASS) { float n = dots(FRAGCOORD.xy); vec3 a = hero + vec3(0.0,0.95,0.0) - lens; float t = dot(wp - lens, a) / max(dot(a,a), 0.01); float off = length(wp - lens - a * t); if (gap < 0.9 + n * 0.7 || (t > -0.2 && t < 0.88 && off < 0.7 + n * 0.5)) discard; }
	float v = COLOR.r * 0.80 + (c.r - 0.62) * 0.75 + (COLOR.g - 0.5) * 0.16 + (c.g - 0.5) * 0.10; vec3 q = mix(deep, mid, smoothstep(0.12, 0.52, v)); q = mix(q, high, smoothstep(0.55, 1.02, v)); q = mix(deep * 0.75, q, COLOR.b); q *= mix(vec3(1.06,0.97,0.88), vec3(0.90,1.0,1.02), own);
	ALBEDO = q; AO = mix(0.45, 1.0, COLOR.r); AO_LIGHT_AFFECT = 0.25; ROUGHNESS = 1.0; SPECULAR = 0.0; NORMAL = normalize(vn); ALPHA = max(c.a * (1.0 + mip * 0.28), 1.0 - COLOR.b); ALPHA_SCISSOR_THRESHOLD = cut; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * sz;
}
void light(){ float w = smoothstep(-0.30, 0.75, dot(NORMAL, LIGHT)); float through = pow(max(dot(VIEW, -LIGHT), 0.0), 3.0) * 0.35; DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(ATTENUATION, 1.0, 0.18) * (w + through * vec3(1.0,1.0,0.35)); }
