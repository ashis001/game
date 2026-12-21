shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 color : source_color = vec4(0.7, 0.2, 1.0, 1.0);
uniform vec4 color2 : source_color = vec4(1.0, 0.6, 0.9, 1.0);
uniform float power = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float swirl = 0.5 + 0.5 * sin(a * 5.0 + r * 12.0 - TIME * 5.0);
	float core = smoothstep(1.0, 0.0, r);
	float ring = smoothstep(0.7, 0.95, r) * smoothstep(1.0, 0.95, r);
	vec3 c = mix(color.rgb, color2.rgb, swirl * core);
	ALBEDO = c * (core * (0.4 + 0.6 * swirl) + ring * 2.0) * power;
	ALPHA = clamp(core * 0.8 + ring, 0.0, 1.0) * step(r, 1.0);
}
