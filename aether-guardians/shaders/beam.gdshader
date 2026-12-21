shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 color : source_color = vec4(0.4, 0.8, 1.0, 1.0);
uniform float intensity = 3.0;
uniform float fade = 1.0;
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float core = smoothstep(1.0, 0.0, x);
	float hot = smoothstep(0.35, 0.0, x);
	float flow = 0.75 + 0.25 * sin(UV.y * 30.0 - TIME * 30.0);
	ALBEDO = (color.rgb * core + vec3(1.0) * hot) * intensity * flow * fade;
	ALPHA = core * fade;
}
