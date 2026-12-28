shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D art : source_color, filter_linear_mipmap; global uniform vec3 g_mul; global uniform vec3 g_fog; global uniform vec3 g_sun;
void fragment() { vec4 c = texture(art, UV); c.rgb = pic(c.rgb); ALPHA = c.a * 0.92; ALBEDO = seen(mix(c.rgb * mix(vec3(1.0), g_sun, 0.7) * mix(vec3(1.0), g_mul, 0.9), g_fog, 0.22 + 0.3 * UV.y)); }
