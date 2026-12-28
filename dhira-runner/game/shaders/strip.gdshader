shader_type spatial; // an endless drawn backdrop, always behind everything nearer
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D art : source_color, filter_linear_mipmap, repeat_enable; uniform float metres = 60.0; uniform float haze = 0.3; uniform float drift = 0.0;
global uniform vec3 g_mul; global uniform vec3 g_fog; global uniform vec3 g_sun; varying float wx;
void vertex() { wx = (MODEL_MATRIX * vec4(VERTEX, 1.0)).x; }
void fragment() { vec4 c = texture(art, vec2((wx + TIME * drift) / metres, clamp(UV.y, 0.004, 0.996))); c.rgb = pic(c.rgb); ALPHA = c.a; float l = dot(c.rgb, vec3(0.33)); ALBEDO = seen(mix(c.rgb * g_mul * mix(vec3(1.0), g_sun, l), g_fog, clamp(haze + smoothstep(0.35, 1.0, UV.y) * (0.25 + haze), 0.0, 1.0))); }
