shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Mouth of a ground rift: a bottomless dark well with energy swirling down into it and
// a hot crackling rim (the opening film's copy of portal.gdshader, without its seam). `open` 0..1 grows it from nothing to full size.

uniform vec4 color : source_color = vec4(0.65, 0.25, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.75, 1.0, 1.0);
uniform float open = 0.0;
uniform float spin = 1.0;
uniform float energy = 2.2;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p, float per) {   // repeats every `per` cells in x, so there is no seam round the ring
	vec2 i = floor(p); float x0 = mod(i.x, per); float x1 = mod(i.x + 1.0, per); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec2(x0, i.y)), hash(vec2(x1, i.y)), f.x), mix(hash(vec2(x0, i.y + 1.0)), hash(vec2(x1, i.y + 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p) / max(open, 0.001);
	if (r > 1.25) discard;
	float a = atan(p.y, p.x);
	float t = TIME * spin;
	// polar noise twisted toward the centre: energy draining into the well
	float tw = a + 2.6 / (r + 0.25) - t * 2.2;
	float n = vnoise(vec2(tw * 14.0 / 6.2831853, r * 3.0 - t * 1.5), 14.0) * 0.65 + vnoise(vec2(tw * 31.0 / 6.2831853, r * 7.0 - t * 3.0), 31.0) * 0.35;
	float swirl = smoothstep(0.45, 0.95, n);
	float depth = smoothstep(0.05, 0.9, r);          // dark at the centre
	vec3 col = color.rgb * swirl * energy * depth * 1.3;
	col += color.rgb * 0.25 * depth;
	// crackling rim and a soft outer glow on the ground
	float crack = vnoise(vec2(a * 57.0 / 6.2831853, t * 3.0), 57.0);
	float rim = exp(-pow((r - 0.98) * 14.0, 2.0)) * (0.7 + crack * 0.6);
	float glow = exp(-pow((r - 1.0) * 4.5, 2.0)) * 0.5 * (1.0 - step(r, 1.0));
	col += rim_color.rgb * rim * energy * 1.5 + color.rgb * glow * energy;
	ALBEDO = col;
	float inside = 1.0 - smoothstep(0.96, 1.02, r);
	// the glow must die out before the edge of its square, or it ends in a straight line
	vec2 e = abs(p);
	float edge = 1.0 - smoothstep(0.84, 0.99, max(max(e.x, e.y), length(p) * 0.97));
	ALPHA = clamp(max(inside * 0.97, max(rim, glow)), 0.0, 1.0) * edge;
}
