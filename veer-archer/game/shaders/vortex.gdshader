shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// The sky opens: dark clouds turn round a golden eye with rings of light. open 0..1, power = light of the eye.
uniform float open = 0.0; uniform float power = 1.0; uniform vec3 tone : source_color = vec3(1.0, 0.76, 0.34);
float h(vec2 p){ p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p){ float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { s += a * n(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
void fragment(){
	vec2 q = (UV - 0.5) * 2.0; float r = length(q); float turn = TIME * 0.9 + 3.2 / (r + 0.25); mat2 m = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))); vec2 s = m * q;
	float c = fbm(s * 4.0 + 3.0); float arm = smoothstep(0.30, 0.72, c); float eye = 0.30 * open;
	float cloud = smoothstep(1.0, 0.45, r + (c - 0.5) * 0.45) * smoothstep(eye * 0.7, eye * 1.25, r + (c - 0.5) * 0.10);
	float rim = exp(-pow((r - eye * 1.05) / 0.07, 2.0)); float rings = 0.0; for (int i = 1; i < 4; i++) { float w = eye * (0.30 + 0.24 * float(i)); float a = atan(q.y, q.x) + TIME * (i == 2 ? -0.7 : 0.5); float pet = w * (1.0 + 0.07 * abs(sin(a * float(4 + i * 2)))); rings += exp(-pow((r - pet) / 0.008, 2.0)); }
	float core = smoothstep(eye * 1.1, 0.0, r); vec3 dark = mix(vec3(0.05, 0.06, 0.09), vec3(0.30, 0.27, 0.28), arm); vec3 lit = tone * (rim * 1.6 + arm * exp(-r * 3.2) * 1.5) * power;
	vec3 inner = (mix(tone, vec3(1.0, 0.96, 0.84), core) * (0.55 + core * 0.9) + rings * tone * 1.6) * power;
	ALBEDO = mix(inner, dark + lit, clamp(cloud, 0.0, 1.0)); ALPHA = clamp(max(cloud * 0.94, max(core * 0.92, clamp(rings, 0.0, 1.0))), 0.0, 1.0) * smoothstep(0.0, 0.25, open);
}
