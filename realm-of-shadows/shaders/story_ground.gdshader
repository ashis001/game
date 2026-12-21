shader_type spatial;
// The whole valley in one material: lawn and paved plaza inside the walls, meadow, rock and
// snow outside. COLOR.r = steepness is taken from the normal, so nothing needs painting.
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float night = 0.0;
uniform vec3 fire_color : source_color = vec3(1.0, 0.34, 0.10);
varying vec3 wp;
varying vec3 wn;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex() { wp = VERTEX; wn = NORMAL; }
void fragment() {
	vec2 p = wp.xz;
	float n0 = texture(noise_tex, p * 0.006).r;
	float n1 = texture(noise_tex, p * 0.045).r;
	float n2 = texture(noise_tex, p * 0.33).r;
	vec3 grass = mix(vec3(0.075, 0.16, 0.03), vec3(0.20, 0.30, 0.06), smoothstep(0.3, 0.7, n1));
	grass = mix(grass, vec3(0.28, 0.24, 0.075), smoothstep(0.55, 0.75, n0) * 0.55);
	grass *= 0.75 + n2 * 0.5;
	vec3 rock = mix(vec3(0.16, 0.15, 0.16), vec3(0.36, 0.34, 0.34), n2 * 0.5 + n1 * 0.5);
	vec3 col = mix(rock, grass, smoothstep(0.72, 0.86, wn.y + (n1 - 0.5) * 0.1));
	float snow = smoothstep(26.0, 44.0, wp.y + (n1 - 0.5) * 26.0) * smoothstep(0.35, 0.7, wn.y);
	col = mix(col, vec3(0.82, 0.86, 0.95), snow);
	float rough = 0.95;
	// plaza and processional road
	float rd = length(p);
	float onroad = max(step(abs(p.x), 3.0) * step(-13.5, p.y) * step(p.y, 34.0), step(rd, 8.2));
	if (onroad > 0.5 && wp.y > -2.0) {
		vec2 cell; float edge;
		if (rd < 8.2) {
			float ring = floor(rd / 1.02);
			float cnt = max(1.0, floor(ring * 5.5 + 5.0));
			float a = (atan(p.y, p.x) / 6.28318 + 0.5) * cnt + ring * 0.37;
			cell = vec2(floor(a), ring);
			float arc = 6.28318 * max(rd, 0.4) / cnt;
			edge = min(min(fract(a), 1.0 - fract(a)) * arc, min(fract(rd / 1.02), 1.0 - fract(rd / 1.02)) * 1.02);
		} else {
			float row = floor(p.y / 0.95);
			float u = p.x / 1.35 + mod(row, 2.0) * 0.5;
			cell = vec2(floor(u), row);
			edge = min(min(fract(u), 1.0 - fract(u)) * 1.35, min(fract(p.y / 0.95), 1.0 - fract(p.y / 0.95)) * 0.95);
		}
		float near = clamp(1.0 - fwidth(p.y) * 3.0, 0.0, 1.0);
		float joint = smoothstep(0.02, 0.085, edge + (n2 - 0.5) * 0.04);
		vec3 st = mix(vec3(0.30, 0.27, 0.235), vec3(0.50, 0.455, 0.40), hash(cell)) * (0.72 + n2 * 0.5);
		if (rd < 8.2 && mod(floor(rd / 1.02), 4.0) == 3.0) { st *= vec3(0.62, 0.66, 0.78); }
		st = mix(st, mix(st * 0.35, vec3(0.07, 0.10, 0.03), 0.6), (1.0 - joint) * near);
		float worn = smoothstep(0.62, 0.8, n1 + (n2 - 0.5) * 0.3) * 0.5;
		float lim = rd < 8.2 ? 8.2 - rd : 3.0 - abs(p.x);
		float keep = smoothstep(0.0, 0.5, lim + (n2 - 0.5) * 0.9);
		col = mix(col, mix(st, grass, worn * 0.5), keep);
		rough = mix(rough, mix(0.78, 0.42, night), keep);
	}
	col *= mix(1.0, 0.72, night);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.35;
}
