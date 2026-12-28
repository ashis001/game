shader_type spatial; // a drawn piece standing in the world: sways, takes the colour of the hour, fades into mist with distance
render_mode unshaded, cull_disabled, depth_draw_opaque, alpha_to_coverage, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D art : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
global uniform vec3 g_mul; global uniform vec3 g_fog; global uniform vec3 g_sun; global uniform float g_mist; global uniform float g_glow; global uniform vec3 g_feet;
// every card carries its own numbers: COLOR = tint, UV2 = sway and glow, alpha = push (browsers allow very few numbers per object)
varying flat vec3 tint; varying flat float glow;
varying float dist; varying vec3 wp; varying float up;
void vertex() {
	tint = COLOR.rgb * 1.1; glow = UV2.y; float sway = UV2.x; float push = COLOR.a;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = 1.0 - UV.y; vec3 o = MODEL_MATRIX[3].xyz; float t = TIME * 0.9 + o.x * 0.21 + o.z * 0.5;
	float s = (sin(t) * 0.6 + sin(t * 2.3 + 1.0) * 0.25 + sin(TIME * 4.1 + wp.x * 2.0 + wp.y * 3.0) * 0.10) * sway * up * up;
	float near = push * smoothstep(1.7, 0.0, abs(wp.x - g_feet.x)) * up * up * 0.35 * sign(wp.x - g_feet.x + 0.001);
	wp.x += s + near; wp.y -= abs(s) * 0.12; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; dist = -(VIEW_MATRIX * vec4(wp, 1.0)).z;
}
void fragment() {
	vec4 c = texture(art, UV); ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = 0.42; ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(art, 0));
	vec3 k = pic(c.rgb) * tint; float l = dot(k, vec3(0.3, 0.6, 0.1)); vec3 day = k * g_mul * mix(vec3(0.94), g_sun * 1.12, smoothstep(0.15, 0.75, l) * (0.35 + 0.65 * up));
	k = mix(day, k * 1.35 + vec3(0.12, 0.07, 0.0) * step(0.55, l), clamp(glow * g_glow, 0.0, 1.0));
	float f = (1.0 - exp(-max(dist - 13.0, 0.0) * 0.030 * g_mist)) * mix(1.0, 0.62, clamp(up, 0.0, 1.0)); ALBEDO = seen(mix(k, g_fog, clamp(f, 0.0, 0.9)));
}
