shader_type spatial; // the drawn path, lit only so that shadows fall on it
render_mode ambient_light_disabled, specular_disabled;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D path : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform vec3 g_mul; global uniform vec3 g_fog; global uniform vec3 g_shade; global uniform vec3 g_sun; global uniform float g_mist; varying vec3 wp; varying vec3 base; varying vec3 fogged;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c; if (COLOR.r > 0.5) c = pic(texture(earth, vec2((wp.x + wp.z * 0.9) / 9.0, UV.y)).rgb) * mix(1.0, 0.62, UV.y); else { float v = (wp.z + 2.75) / 5.5; if (v < 0.24) { float g = v / 0.24; g = abs(fract(g * 0.5) * 2.0 - 1.0); v = 0.012 + g * 0.225; } c = pic(texture(path, vec2(wp.x / 11.0, v)).rgb); float worn = smoothstep(1.4, 0.2, abs(wp.z)); c *= mix(0.9, 1.06, worn); }
	float dist = -VERTEX.z; float f = clamp((1.0 - exp(-max(dist - 13.0, 0.0) * 0.030 * g_mist)), 0.0, 0.9); base = c * g_mul * (1.0 - f); fogged = g_fog * f; ALBEDO = vec3(1.0); EMISSION = seen(base * g_shade + g_fog * f); ROUGHNESS = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void light() {
	vec3 more = base * max(g_sun * 1.04 - g_shade, vec3(0.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 a = base * g_shade + fogged; more = max(seen(a + more) - seen(a), vec3(0.0)) * 0.42; // light is added after the screen step there
#endif
	DIFFUSE_LIGHT += more * ATTENUATION;
}
