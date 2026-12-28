shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
global uniform vec3 g_mul;
void vertex() { float s = sign(VERTEX.x + 0.0001); float a = sin(TIME * 95.0 + float(INSTANCE_ID) * 1.7) * 0.9 + 0.35; float r = abs(VERTEX.x); VERTEX = vec3(s * r * cos(a), VERTEX.y + r * sin(a), VERTEX.z); }
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p); ALBEDO = seen(mix(vec3(0.93, 0.98, 0.98), vec3(0.15, 0.2, 0.2), smoothstep(0.80, 0.92, r)) * g_mul); ALPHA = (1.0 - smoothstep(0.96, 1.0, r)) * 0.75; }
