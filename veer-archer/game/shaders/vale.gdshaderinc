// One palette for the whole ridge: every shader of the new look takes its colours from here.
vec3 vale_grass(sampler2D br, vec2 p){ // the green of the meadow at a place; ground and blades use the same, so the grass grows out of the ground without an edge
	float a = texture(br, p * 0.0125).r; float b = texture(br, p * 0.041 + 0.37).r; float k = clamp((a - 0.5) * 1.5 + (b - 0.5) * 0.7 + 0.5, 0.0, 1.0);
	vec3 c = mix(vec3(0.050,0.125,0.026), vec3(0.128,0.215,0.036), smoothstep(0.1,0.6,k)); return mix(c, vec3(0.235,0.250,0.055), smoothstep(0.58,0.95,k) * 0.75);
}
vec3 vale_rock(sampler2D br, vec3 w, vec3 n, float cav, float edge, float tone){ // warm stone in flat dabs of paint: rosy light parts, violet shade, moss on top
	vec3 b = abs(n); b = b * b * b; b /= b.x + b.y + b.z; vec3 s = texture(br, w.zy * 0.085).rgb * b.x + texture(br, w.xz * 0.085).rgb * b.y + texture(br, w.xy * 0.085).rgb * b.z;
	float l = clamp(cav * 0.62 + (s.g - 0.5) * 0.55 + (s.b - 0.5) * 0.45 + 0.20, 0.0, 1.0); vec3 c = mix(vec3(0.075,0.052,0.062), vec3(0.235,0.152,0.120), smoothstep(0.10,0.55,l)); c = mix(c, vec3(0.430,0.300,0.215), smoothstep(0.50,1.0,l)); c = mix(c, vec3(0.560,0.420,0.300), edge * 0.40) * mix(0.86, 1.10, tone);
	float m = n.y + (s.r - 0.5) * 0.55 + (s.g - 0.5) * 0.35; vec3 g = mix(vec3(0.080,0.150,0.028), vec3(0.200,0.290,0.050), clamp(s.g * 0.8 + s.r * 0.5 - 0.15, 0.0, 1.0)); c = mix(c, vec3(0.045,0.075,0.022), smoothstep(0.54,0.62,m) * 0.8); return mix(c, g, smoothstep(0.60,0.68,m));
}
