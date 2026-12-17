shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
// Overlay for loot: gold rim light plus a bright glint band that sweeps across the coin.
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform float phase = 0.0;
varying vec3 v_local;
void vertex() { v_local = VERTEX; }
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float sweep = fract(TIME * 0.6 + phase);
	float band = exp(-pow((v_local.x + v_local.y - mix(-1.2, 1.2, sweep)) * 6.0, 2.0));
	ALBEDO = tint.rgb * (rim * 1.2 + band * 2.2);
	ALPHA = 1.0;
}
