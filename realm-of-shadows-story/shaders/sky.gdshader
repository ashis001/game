shader_type sky;
// Painted-realistic sky: horizon gradient, sun disc + mie halo, drifting fbm clouds,
// stars and a moon for night biomes. Driven per biome from world.gd.

uniform vec3 top_color : source_color = vec3(0.2, 0.38, 0.7);
uniform vec3 horizon_color : source_color = vec3(0.86, 0.74, 0.55);
uniform vec3 ground_color : source_color = vec3(0.16, 0.17, 0.12);
uniform vec3 sun_tint : source_color = vec3(1.0, 0.85, 0.6);
uniform float cloud_cover = 0.55;
uniform float night = 0.0;
uniform float exposure = 1.0;
uniform sampler2D cloud_noise : repeat_enable, filter_linear_mipmap;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float fbm(vec2 uv) {
	float v = 0.0;
	float a = 0.55;
	for (int i = 0; i < 4; i++) {
		v += texture(cloud_noise, uv).r * a;
		uv = uv * 2.03 + vec2(0.17, 0.31);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = EYEDIR;
	float h = dir.y;
	// base gradient with a warm, bright band at the horizon
	float up = clamp(h, 0.0, 1.0);
	vec3 col = mix(horizon_color, top_color, pow(up, 0.55));
	col = mix(col, ground_color, smoothstep(0.0, -0.18, h));

	vec3 sun_dir = LIGHT0_DIRECTION;
	float sd = max(dot(dir, sun_dir), 0.0);
	// mie halo + glow around the sun (also tints the horizon on the sun side)
	vec3 halo = sun_tint * (pow(sd, 6.0) * 0.45 + pow(sd, 48.0) * 0.9);
	col += halo * (1.0 - night * 0.6);
	col += sun_tint * pow(max(dot(normalize(vec3(dir.x, 0.0, dir.z)), normalize(vec3(sun_dir.x, 0.0, sun_dir.z))), 0.0), 3.0) * 0.18 * (1.0 - up);

	// clouds on a virtual plane
	if (h > 0.0) {
		vec2 uv = dir.xz / (h + 0.12) * 0.12 + vec2(TIME * 0.0035, TIME * 0.0012);
		float c = fbm(uv);
		float cov = smoothstep(1.0 - cloud_cover, 1.0 - cloud_cover + 0.35, c);
		float lit = clamp(fbm(uv + sun_dir.xz * 0.02) - c + 0.55, 0.0, 1.0);
		vec3 ccol = mix(horizon_color * 0.55 + top_color * 0.2, mix(vec3(1.0), sun_tint, 0.5) * 1.15, lit);
		ccol += sun_tint * pow(sd, 8.0) * 0.8;
		ccol = mix(ccol, ccol * vec3(0.18, 0.22, 0.35), night);
		col = mix(col, ccol, cov * smoothstep(0.0, 0.12, h) * 0.92);
	}

	// night: stars and a moon (the moon sits where the "sun" light points)
	if (night > 0.0) {
		vec3 sp = floor(dir * 320.0);
		float star = step(0.9965, hash(sp)) * smoothstep(0.02, 0.25, h);
		col += vec3(star) * night * 1.4;
		float moon = smoothstep(0.9993, 0.9996, sd);
		col += vec3(0.85, 0.9, 1.0) * moon * night * 3.0;
		col += vec3(0.3, 0.4, 0.6) * pow(sd, 32.0) * night * 0.5;
	} else {
		col += sun_tint * smoothstep(0.99955, 0.9998, sd) * 18.0;
	}
	COLOR = col * exposure;
}
