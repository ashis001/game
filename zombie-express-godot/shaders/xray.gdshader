// Second pass on the player: an orange silhouette wherever something hides them.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 color : source_color = vec4(1.0, 0.62, 0.2, 0.55);
void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	if (-v.z / v.w > -VERTEX.z - 1.6) discard;
	float rim = 1.0 - abs(dot(NORMAL, VIEW));
	ALBEDO = color.rgb; ALPHA = color.a * (0.35 + 0.65 * rim);
}
