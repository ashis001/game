shader_type spatial;
// Procedural skyscraper facade: panel grid + lit windows. UV is in metres (x along facade, y up).
uniform vec4 wall : source_color = vec4(0.16, 0.18, 0.23, 1.0);
uniform vec4 window_lit : source_color = vec4(0.55, 0.8, 1.0, 1.0);
uniform vec4 window_dark : source_color = vec4(0.05, 0.08, 0.12, 1.0);
uniform float lit_amount = 0.35;
uniform float glow = 1.4;
uniform float seed = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7)) + seed) * 43758.5453); }
void fragment() {
	vec2 uv = UV;
	vec2 cell = floor(uv / vec2(1.6, 2.2));
	vec2 f = fract(uv / vec2(1.6, 2.2));
	float win = step(0.14, f.x) * step(f.x, 0.86) * step(0.2, f.y) * step(f.y, 0.85);
	float roofband = step(0.5, COLOR.r); // vertex colour r marks roof/trim faces
	float lit = step(1.0 - lit_amount, h(cell));
	vec3 base = mix(wall.rgb, wall.rgb * 1.35, step(0.95, fract(uv.y / 2.2)));
	vec3 wcol = mix(window_dark.rgb, window_lit.rgb * (0.8 + 0.4 * h(cell + 3.0)), lit);
	ALBEDO = mix(base, wcol, win * (1.0 - roofband));
	METALLIC = mix(0.35, 0.8, win);
	ROUGHNESS = mix(0.7, 0.15, win);
	EMISSION = wcol * lit * win * glow * (1.0 - roofband);
}
