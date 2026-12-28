shader_type sky;
// Clear morning: pale and warm at the edge of the land, deep blue above, heaps of painted cloud. "dark" rises when the chariot comes.
uniform float dark = 0.0; uniform vec3 sun = vec3(0.5,0.25,-0.8); uniform sampler2D clouds : filter_linear, repeat_disable; uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
void sky(){
	vec3 d = EYEDIR; float y = max(d.y, 0.0); float s = max(dot(d, normalize(sun)), 0.0); vec3 col = mix(vec3(0.74,0.66,0.54), vec3(0.30,0.47,0.60), smoothstep(0.0,0.30,y)); col = mix(col, vec3(0.075,0.20,0.36), smoothstep(0.18,0.85,y)); col += vec3(1.0,0.66,0.32) * pow(s, 5.0) * 0.45 + vec3(1.0,0.86,0.62) * pow(s, 1100.0) * 6.0;
	float az = atan(d.x, -d.z); float el = asin(clamp(d.y, -1.0, 1.0));
	for (int i = 0; i < 13; i++) { // each cloud: where, how high, how big, which picture
		float f = float(i); float h1 = fract(sin(f * 12.99) * 437.5), h2 = fract(sin(f * 78.23) * 917.3), h3 = fract(sin(f * 39.34) * 271.7); float c = -3.1416 + 6.2832 * (f + 0.5 + (h1 - 0.5) * 0.8) / 13.0 + TIME * 0.0011 * (1.0 + h2); float e = mix(0.10, 0.50, h2 * h2); float w = mix(0.26, 0.62, h3) * mix(0.8, 1.15, e);
		float x = mod(az - c + 3.1416, 6.2832) - 3.1416; vec2 q = vec2(x * cos(el) / w + 0.5, 0.66 - (el - e) / w); if (q.x < 0.01 || q.x > 0.99 || q.y < 0.01 || q.y > 0.99) continue; vec4 k = textureLod(clouds, (q + vec2(mod(f, 2.0), mod(floor(f * 0.5), 2.0))) * 0.5, 0.0);
		vec3 cc = mix(vec3(0.46,0.49,0.60), vec3(0.98,0.87,0.73), smoothstep(0.22,0.68,k.r)); cc += vec3(0.30,0.18,0.08) * pow(s, 4.0) * k.r; col = mix(col, mix(cc, col, 0.30 * (1.0 - smoothstep(0.0, 0.35, y))), k.a * 0.96); }
	float n = texture(brush, d.xz / (y + 0.35) * 0.22 + TIME * 0.0009).r; vec3 dk = mix(vec3(0.30,0.27,0.29), vec3(0.05,0.065,0.10), smoothstep(0.0,0.35,y)) * (0.6 + n * 0.9); COLOR = mix(col, dk, dark * 0.94);
}
