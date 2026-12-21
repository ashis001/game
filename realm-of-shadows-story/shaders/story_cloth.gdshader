shader_type spatial;
render_mode cull_disabled;
// Banners and flags. UV (0,0) is the fixed corner; COLOR.r = how free that point is to move.
uniform vec3 cloth : source_color = vec3(0.05, 0.12, 0.42);
uniform vec3 trim : source_color = vec3(0.95, 0.68, 0.22);
uniform float wind = 1.0;
varying float sh;
void vertex() {
	float ph = TIME * (2.2 + wind) + MODEL_MATRIX[3].x * 0.7 + MODEL_MATRIX[3].z * 0.5 + VERTEX.x * 0.31 + VERTEX.z * 0.4;
	float w = sin(ph + UV.y * 3.4 + UV.x * 5.0) + 0.5 * sin(ph * 1.7 + UV.y * 6.0);
	VERTEX += NORMAL * w * COLOR.r * 0.16 * wind;
	sh = w * COLOR.r;
}
void fragment() {
	vec2 p = UV;
	float edge = min(min(p.x, 1.0 - p.x) * 1.0, min(p.y, 1.0 - p.y) * 2.2);
	float border = step(edge, 0.12) * step(0.05, edge);
	// the royal device: a sun over a point-down chevron
	vec2 c = vec2((p.x - 0.5), (p.y - 0.36) * 2.4);
	float r = length(c);
	float ray = 0.20 + 0.06 * cos(atan(c.y, c.x) * 8.0);
	float sunm = step(r, ray) * (1.0 - step(0.10, r) * step(r, 0.125));
	float chev = step(abs(c.y - 0.62 + abs(c.x) * 0.9), 0.055) * step(abs(c.x), 0.3);
	vec3 col = mix(cloth, trim, clamp(border + sunm + chev, 0.0, 1.0));
	ALBEDO = col * (0.85 + sh * 0.22);
	ROUGHNESS = 0.85;
	BACKLIGHT = col * 0.35;
}
