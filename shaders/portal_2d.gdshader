shader_type canvas_item;
render_mode blend_disabled;
// Ground rift drawn flat into a texture that a Decal paints onto the ground, so it hugs
// every bump and tile and takes the scene's light.

uniform vec4 color : source_color = vec4(0.65, 0.25, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.75, 1.0, 1.0);
uniform float open = 0.0;
uniform float spin = 1.0;
uniform float energy = 2.2;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * 1.2;   // the canvas spans 1.2 radii so the glow can spread
	float r = length(p) / max(open, 0.001);
	float a = atan(p.y, p.x);
	float t = TIME * spin;
	// polar noise twisted toward the centre: energy draining into the well
	float tw = a + 2.6 / (r + 0.25) - t * 2.2;
	float n = vnoise(vec2(tw * 2.2, r * 3.0 - t * 1.5)) * 0.65 + vnoise(vec2(tw * 5.0, r * 7.0 - t * 3.0)) * 0.35;
	float swirl = smoothstep(0.45, 0.95, n);
	float depth = smoothstep(0.05, 0.9, r);          // dark at the centre
	vec3 col = color.rgb * swirl * energy * depth * 1.3;
	col += color.rgb * 0.25 * depth;
	// crackling rim and a soft outer glow on the ground
	float crack = vnoise(vec2(a * 9.0, t * 3.0));
	float rim = exp(-pow((r - 0.98) * 14.0, 2.0)) * (0.7 + crack * 0.6);
	float glow = exp(-pow((r - 1.0) * 4.5, 2.0)) * 0.5 * (1.0 - step(r, 1.0));
	col += rim_color.rgb * rim * energy * 1.5 + color.rgb * glow * energy;
	float inside = 1.0 - smoothstep(0.96, 1.02, r);
	float al = clamp(max(inside * 0.97, max(rim, glow)), 0.0, 1.0) * (1.0 - smoothstep(1.15, 1.25, r));
	COLOR = vec4(col * al, al);
}
