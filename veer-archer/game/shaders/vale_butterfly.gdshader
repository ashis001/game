shader_type spatial;
render_mode cull_disabled;
// Butterflies over the flowers: two wings, each one wanders on its own small round. INSTANCE_CUSTOM is not needed, the place gives the number.
varying vec3 c; varying vec2 u;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; float s = fract(sin(dot(o.xz, vec2(12.9,78.2))) * 43758.5); float t = TIME * (0.45 + 0.3 * s) + s * 40.0; float f = sin(TIME * (13.0 + 5.0 * s) + s * 9.0) * 0.95 + 0.25; u = UV; float x = abs(VERTEX.x); vec3 v = vec3(sign(VERTEX.x) * x * cos(f), x * sin(f), VERTEX.z);
	vec2 d = normalize(vec2(cos(t) * 1.3 + cos(t * 2.3) * 0.7, -sin(t) * 1.1 + cos(t * 1.7) * 0.6) + 0.001); v = vec3(v.x * d.y + v.z * d.x, v.y, -v.x * d.x + v.z * d.y); vec3 p = o + v + vec3(sin(t) * 1.3 + sin(t * 2.3) * 0.3, 0.55 + 0.35 * sin(t * 1.4) + 0.08 * sin(t * 6.0), cos(t) * 1.1 + sin(t * 1.7) * 0.35);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz; NORMAL = vec3(0.0,1.0,0.0); c = s < 0.35 ? vec3(0.95,0.62,0.12) : (s < 0.7 ? vec3(0.95,0.93,0.86) : vec3(0.30,0.55,0.92));
}
void fragment(){ vec2 q = vec2(abs(u.x - 0.5) * 2.0, u.y); float a = min(length((q - vec2(0.50,0.68)) / vec2(0.50,0.32)), length((q - vec2(0.36,0.28)) / vec2(0.36,0.26))); if (a > 1.0) discard; ALBEDO = c * mix(1.0, 0.18, smoothstep(0.72, 0.86, a)); ROUGHNESS = 1.0; SPECULAR = 0.0; EMISSION = ALBEDO * 0.15; }
