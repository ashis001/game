// River and sea: two drifting ripple fields, colour by depth, foam where it meets land.
shader_type spatial;
render_mode cull_disabled, depth_draw_always;
uniform vec3 deep; uniform vec3 shallow; uniform vec2 flow = vec2(1.0, 0.0); uniform float waves = 0.0; uniform float night = 0.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;
varying vec3 wp; varying float crest;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float h(vec2 p) { vec2 d = flow * TIME; return noise(p * 0.55 - d * 0.45) * 0.55 + noise(p * 1.7 - d * 0.9 + 7.0) * 0.28 + noise(p * 4.6 + d.yx * 1.3) * 0.12; }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float s = sin(wp.x * 0.22 + TIME * 0.8 + noise(wp.xz * 0.05) * 5.0) * 0.5 + sin(wp.x * 0.11 - wp.z * 0.07 + TIME * 0.5) * 0.5;
	VERTEX.y += s * 0.22 * waves; crest = s;
}
void fragment() {
	float far = smoothstep(20.0, 120.0, -VERTEX.z); float e = mix(0.12, 0.5, far); float c = h(wp.xz); vec3 n = normalize(vec3(c - h(wp.xz + vec2(e, 0)), e * mix(2.6, 5.0, far), c - h(wp.xz + vec2(0, e))));
	float d = texture(depth_tex, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); float thick = max(0.0, VERTEX.z - v.z / v.w);
	float k = smoothstep(0.0, 4.5, thick); float edge = 1.0 - smoothstep(0.0, 0.7, thick); float lap = 0.5 + 0.5 * sin(thick * 5.0 - TIME * 1.6 + noise(wp.xz * 0.7) * 5.0);
	float foam = 0.6 * smoothstep(0.6, 1.0, edge * (0.35 + 0.6 * lap) + noise(wp.xz * 3.2 + TIME * 0.15) * 0.45 * edge) + smoothstep(0.75, 1.0, crest * noise(wp.xz * 1.1 + TIME * 0.2) * 1.5) * waves * 0.35 * (1.0 - far);
	ALBEDO = mix(mix(shallow, deep, k), vec3(0.5, 0.53, 0.5), clamp(foam, 0.0, 0.85));
	ALPHA = clamp(mix(0.5, 0.97, k) + foam * 0.4, 0.0, 1.0);
	ROUGHNESS = mix(mix(0.07, 0.2, far), 0.8, clamp(foam, 0.0, 1.0)); SPECULAR = 0.32; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
