shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://shaders/same.gdshaderinc"
uniform vec3 top : source_color = vec3(0.3, 0.6, 0.85); uniform vec3 mid : source_color = vec3(0.7, 0.87, 0.9); uniform vec3 low : source_color = vec3(0.98, 0.92, 0.76); uniform vec3 orb : source_color = vec3(1.0, 0.95, 0.75); uniform float night = 0.0; uniform vec2 at = vec2(0.33, 0.30); uniform float ratio = 2.6;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float y = clamp((UV.y - 0.37) * 2.7, 0.0, 1.0) + sin(UV.x * 9.0) * 0.006; float b = floor(y * 22.0 + h(floor(UV * vec2(900.0, 420.0))) * 0.9) / 26.0; y = mix(y, b, 0.55); // broad painted bands
	vec3 c = mix(top, mid, smoothstep(0.05, 0.48, y)); c = mix(c, low, smoothstep(0.40, 0.72, y)); vec2 d = (UV - at) * vec2(ratio, 1.0); float r = length(d);
	c = mix(c, orb, smoothstep(0.30, 0.0, r) * 0.35 + smoothstep(0.13, 0.05, r) * 0.25); c = mix(c, orb * 1.04, smoothstep(0.040, 0.0375, r));
	if (night > 0.01) { c = mix(c, orb * 0.86, night * (1.0 - smoothstep(0.038, 0.036, r)) * smoothstep(0.012, 0.009, min(length(d - vec2(0.014, -0.012)), length(d + vec2(0.016, -0.010)) + 0.003))); vec2 g = UV * vec2(150.0 * ratio * 0.5, 75.0); vec2 q = floor(g); float s = h(q); vec2 w = fract(g) - 0.5 - (vec2(h(q + 3.0), h(q + 7.0)) - 0.5) * 0.7; c += night * step(0.93, s) * smoothstep(0.13 * s, 0.02, length(w)) * (0.6 + 0.4 * sin(TIME * 2.0 + s * 90.0)) * smoothstep(0.6, 0.48, UV.y); }
	ALBEDO = seen(c);
}
