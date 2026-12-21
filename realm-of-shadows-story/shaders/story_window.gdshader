shader_type spatial;
render_mode unshaded, cull_disabled;
// Leaded glass. Dusky blue with a warm hearth behind it by day, burning at night.
uniform float night = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 g = fract(vec2(UV.x + UV.y, UV.x - UV.y) * 1.6);
	float lead = smoothstep(0.0, 0.12, min(g.x, g.y)) * smoothstep(1.0, 0.88, max(g.x, g.y));
	float pane = hash(floor(vec2(UV.x + UV.y, UV.x - UV.y) * 1.6));
	float flick = 0.8 + 0.2 * sin(TIME * 7.0 + COLOR.r * 40.0) * sin(TIME * 11.3 + COLOR.r * 17.0);
	vec3 day = mix(vec3(0.75, 0.46, 0.20), vec3(1.3, 0.85, 0.40), pane) * 0.85;
	vec3 burn = mix(vec3(1.6, 0.35, 0.06), vec3(2.6, 0.95, 0.22), pane) * flick;
	ALBEDO = mix(day, burn, night) * mix(0.22, 1.0, lead);
}
