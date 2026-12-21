shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// The walls of the rift as the prince falls through it: streaks of light rushing past.

uniform vec4 color : source_color = vec4(0.65, 0.25, 1.0, 1.0);
uniform float speed = 1.0;

float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }

void fragment() {
	float lanes = 46.0;
	float x = UV.x * lanes + UV.y * 5.0;
	float id = mod(floor(x), lanes);
	float across = 1.0 - abs(fract(x) - 0.5) * 2.0;
	float run = fract(UV.y * 1.6 + TIME * speed * (0.5 + hash(id) * 1.2) + hash(id + 9.0));
	float streak = smoothstep(0.45, 1.0, run) * pow(across, 2.0) * step(0.35, hash(id + 3.0));
	float ends = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.8, UV.y);
	ALBEDO = mix(color.rgb, vec3(1.0), streak * 0.4) * (streak * 2.2 + 0.10);
	ALPHA = (streak + 0.10) * mix(0.5, 1.0, ends);
}
