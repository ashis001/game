shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 color : source_color = vec4(0.4, 0.85, 1.0, 1.0);
uniform float fade = 1.0;
uniform float width = 0.12;
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float band = smoothstep(1.0 - width, 1.0 - width * 0.4, r) * smoothstep(1.0, 1.0 - width * 0.4, r);
	float fill = smoothstep(1.0, 0.0, r) * 0.15;
	ALBEDO = color.rgb * (band * 2.0 + fill) * fade;
	ALPHA = clamp(band + fill, 0.0, 1.0) * fade;
}
