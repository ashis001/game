shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 color : source_color = vec4(0.25, 0.7, 1.0, 1.0);
uniform float strength = 0.35;
uniform float hit = 0.0;
void fragment() {
	float fres = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.5);
	vec2 uv = UV * vec2(48.0, 24.0);
	vec2 g = abs(fract(uv + vec2(0.5 * floor(uv.y), 0.0)) - 0.5);
	float hex = smoothstep(0.42, 0.5, max(g.x, g.y));
	float scan = 0.5 + 0.5 * sin(UV.y * 60.0 - TIME * 2.0);
	ALBEDO = color.rgb;
	ALPHA = clamp((fres * 0.9 + hex * 0.25 * (0.4 + 0.6 * scan)) * (strength + hit), 0.0, 1.0);
}
