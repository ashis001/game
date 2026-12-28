shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform sampler2D art : source_color, filter_linear_mipmap, repeat_enable; global uniform vec3 g_mul; global uniform vec3 g_fog; global uniform vec3 g_sun; varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { vec2 u = wp.xz * vec2(0.055, 0.11); vec3 a = pic(texture(art, u + vec2(TIME * 0.012, 0.0)).rgb); vec3 b = pic(texture(art, u * 1.7 + vec2(-TIME * 0.02, 0.3)).rgb); vec3 c = mix(a, b, 0.5); float l = smoothstep(0.52, 0.62, dot(max(a, b), vec3(0.33))); c = c * g_mul + g_sun * l * 0.28; float d = -VERTEX.z; ALBEDO = seen(mix(c, g_fog, clamp((d - 14.0) * 0.022, 0.0, 0.85))); }
