shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.15, 0.1, 0.8);
uniform float fill = 0.0;
uniform float alpha_mult = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float ring = smoothstep(0.86, 0.92, d) * smoothstep(1.0, 0.95, d);
	float inner = step(d, fill) * 0.35 * smoothstep(1.0, 0.0, abs(d - fill) * 6.0 + 0.2);
	float disk = step(d, 1.0) * 0.12;
	ALBEDO = color.rgb;
	ALPHA = clamp((ring + inner + disk) * color.a * alpha_mult, 0.0, 1.0);
}
