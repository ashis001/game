shader_type spatial; // a solid body painted like the drawings: three steps of paint, brush strokes in the half shade, a bright rim
render_mode ambient_light_disabled, specular_disabled, cull_back;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D skin : source_color, filter_linear_mipmap, repeat_enable; uniform bool has_skin = false; uniform sampler2D bump : hint_normal, filter_linear_mipmap; uniform bool has_bump = false; uniform vec4 paint : source_color = vec4(1.0); uniform float bright = 1.0; uniform float flat_steps = 0.0;
global uniform vec3 g_mul; global uniform vec3 g_shade; global uniform vec3 g_sun; uniform vec4 flash : source_color = vec4(1.0, 1.0, 1.0, 0.0);
varying vec3 c0; varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() { vec3 c = paint.rgb; if (has_skin) c *= pic(texture(skin, UV).rgb); else c *= COLOR.rgb; if (has_bump) { NORMAL_MAP = texture(bump, UV).rgb; NORMAL_MAP_DEPTH = 0.8; } c = mix(vec3(dot(c, vec3(0.3, 0.6, 0.1))), c, 1.12) * bright; c0 = c; ALBEDO = vec3(0.0); ROUGHNESS = 1.0;
	vec3 n = NORMAL; vec3 L = normalize(vec3(-0.55, 0.72, 0.42)); float d = dot(n, L); float hatch = sin((SCREEN_UV.x * 1.7 + SCREEN_UV.y) * 900.0) * 0.045; float k = smoothstep(-0.10, -0.02, d + hatch) * 0.55 + smoothstep(0.42, 0.52, d) * 0.45;
	vec3 lit = c * g_mul * mix(g_shade * 1.02 + 0.06, g_sun * 1.10, k); float rim = smoothstep(0.62, 0.80, 1.0 - max(dot(n, VIEW), 0.0)) * smoothstep(-0.1, 0.5, n.y * 0.6 - n.x * 0.5 + 0.25); lit += c * g_sun * rim * 0.55 + g_sun * rim * 0.10; EMISSION = seen(mix(lit, flash.rgb, flash.a)); }
void light() { }
