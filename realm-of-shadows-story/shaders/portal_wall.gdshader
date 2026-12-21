shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// The swirling wall of a ground rift: streaks of energy spiral up an open cylinder and
// fade out with height, brightest where they leave the ground.

uniform vec4 color : source_color = vec4(0.65, 0.25, 1.0, 1.0);
uniform float open = 0.0;
uniform float energy = 2.0;

void fragment() {
	float h = 1.0 - UV.y;                 // 0 at the ground, 1 at the top
	float a = UV.x * 6.2831853;
	float t = TIME;
	float s1 = pow(sin(a * 4.0 + h * 9.0 - t * 6.0) * 0.5 + 0.5, 6.0);
	float s2 = pow(sin(a * 7.0 - h * 5.0 - t * 4.3 + 1.7) * 0.5 + 0.5, 10.0);
	float streak = s1 * 0.8 + s2 * 0.6;
	float fade = pow(1.0 - h, 2.2) * smoothstep(0.0, 0.04, h + 0.02);
	float f = (streak * 0.9 + 0.12) * fade * open;
	ALBEDO = color.rgb * energy * f + vec3(1.0) * s2 * fade * open * 0.6;
	ALPHA = clamp(f, 0.0, 1.0);
}
