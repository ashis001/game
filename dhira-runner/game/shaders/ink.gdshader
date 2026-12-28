shader_type spatial; // the ink line round a body: the same body, a little larger, seen from inside
render_mode unshaded, cull_front, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform float width = 0.012; uniform vec4 ink : source_color = vec4(0.10, 0.14, 0.13, 1.0); global uniform vec3 g_mul;
void vertex() { vec4 p = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec3 n = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL); p.xyz += n * width * clamp(-p.z * 0.11, 0.35, 2.0); POSITION = PROJECTION_MATRIX * p; }
void fragment() { ALBEDO = seen(pic(ink.rgb) * mix(vec3(1.0), g_mul, 0.6)); }
