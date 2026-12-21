shader_type spatial;
render_mode unshaded;
uniform vec4 color : source_color = vec4(0.45, 0.85, 1.0, 1.0);
uniform float energy = 2.5;
uniform float health = 1.0;
void fragment() {
	float y = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	float flow = 0.55 + 0.45 * smoothstep(0.6, 1.0, fract(y * 0.18 - TIME * 0.9));
	vec3 c = mix(vec3(1.0, 0.25, 0.15), color.rgb, health);
	float flick = mix(0.6 + 0.4 * step(0.5, fract(TIME * 7.3)), 1.0, step(0.3, health));
	ALBEDO = c * energy * flow * flick;
}
