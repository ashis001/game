shader_type spatial;
// Castle masonry. UV is in metres. COLOR.rgb tints, COLOR.a picks the pattern:
// 1.0 = coursed stone blocks, 0.5 = slate roof tiles, 0.0 = plain (trim, gold, wood).
uniform float night = 0.0;
uniform vec3 fire_color : source_color = vec3(1.0, 0.32, 0.08);
varying vec3 wp;
varying vec3 wn;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 col = COLOR.rgb;
	float rough = 0.9;
	float far = clamp(1.0 - fwidth(UV.y) * 2.2, 0.0, 1.0);   // pattern melts away before it can shimmer
	float big = vn(vec2(wp.x + wp.z, wp.y) * 0.16) * 0.6 + vn(vec2(wp.x - wp.z, wp.y * 0.7) * 0.5) * 0.4;
	if (COLOR.a > 0.75) {
		float row = floor(UV.y / 0.62);
		float w = 1.25 + hash(vec2(row, 3.0)) * 0.35;
		float u = UV.x / w + hash(vec2(row, 9.0));
		vec2 id = vec2(floor(u), row);
		vec2 f = vec2(fract(u) * w, fract(UV.y / 0.62) * 0.62);
		float edge = min(min(f.x, w - f.x), min(f.y, 0.62 - f.y));
		float mortar = smoothstep(0.015, 0.07, edge);
		float tone = hash(id);
		col *= mix(1.0, mix(0.80, 1.14, tone) * mix(0.52, 1.0, mortar), far);
		col = mix(col, col * vec3(1.08, 1.0, 0.88), step(0.8, hash(id + 7.0)) * far);
		// weather: rain-dark streaks, pale sunbaked patches, moss creeping up from the ground
		col *= mix(0.74, 1.12, big);
		col *= 0.86 + 0.18 * vn(vec2((wp.x + wp.z) * 1.4, wp.y * 0.12));
		float moss = (1.0 - smoothstep(0.0, 5.5, wp.y + (big - 0.5) * 7.0)) * smoothstep(0.35, 0.7, vn(wp.xz * 0.8 + wp.y));
		col = mix(col, vec3(0.13, 0.17, 0.06), moss * 0.55);
	} else if (COLOR.a > 0.25) {
		float row = floor(UV.y / 0.55);
		float u = UV.x / 0.55 + mod(row, 2.0) * 0.5;
		float fx = abs(fract(u) - 0.5) * 2.0;
		float fy = fract(UV.y / 0.55);
		float lip = smoothstep(0.0, 0.28, fy + (1.0 - fx * fx) * 0.25);
		col *= mix(1.0, mix(0.7, 1.25, hash(vec2(floor(u), row))) * mix(0.45, 1.0, lip), far);
		col *= mix(0.8, 1.15, big);
		rough = 0.55;
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	// firelight washing up the walls once the castle burns
	float glow = night * (0.6 + 0.4 * vn(vec2(TIME * 2.5, wp.x * 0.05))) * smoothstep(30.0, 0.0, wp.y) * (0.35 + 0.65 * big);
	EMISSION = col * fire_color * glow * 0.55 * clamp(0.75 - wn.y * 0.5, 0.0, 1.0);
}
