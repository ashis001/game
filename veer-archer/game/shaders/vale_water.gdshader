shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled, ambient_light_disabled;
// Painted water: clear at the shore, turquoise, then deep blue; bands of foam run to the shore, streaks drift with the stream, trees and sky lie mirrored in it.
// COLOR: r depth, g white water. UV: along and across the stream (0 on the lake).
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable; uniform sampler2D depth_ : hint_depth_texture, filter_nearest, repeat_disable; uniform float mirror = 1.0; uniform float flow = 0.0; uniform vec3 sun = vec3(0.5,0.6,-0.5); uniform vec3 sky_low : source_color = vec3(0.72,0.84,0.93); uniform vec3 sky_high : source_color = vec3(0.34,0.55,0.76);
global uniform vec3 feet; global uniform vec3 lens;
varying vec3 w; uniform float gloom = 0.0;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
float far_at(vec2 uv, mat4 inv){ float d = textureLod(depth_, uv, 0.0).r; vec4 p = inv * vec4(uv * 2.0 - 1.0, d, 1.0); return p.z / p.w; }
void fragment(){
	vec2 p = w.xz; vec2 run = vec2(TIME * 0.9 * flow, 0.0); vec2 f = mix(p, UV, flow); float t = TIME;
	vec3 a = texture(brush, f * vec2(0.055,0.075) + run * 0.055 + vec2(t * 0.006, t * 0.004)).rgb; vec3 b = texture(brush, f * vec2(0.13,0.17) + run * 0.13 - vec2(t * 0.010, t * 0.007) + 0.4).rgb;
	vec2 g = vec2(a.r - 0.5, b.r - 0.5) * 0.10 + vec2(sin(p.x * 1.7 + t * 1.1 + p.y * 0.6), cos(p.y * 1.9 - t * 1.0)) * 0.011; float gap = length(w - lens); vec3 n = normalize(vec3(g.x, 1.0, g.y)); vec3 vd = normalize(w - lens); vec3 r = reflect(vd, n); r.y = abs(r.y);
	vec3 sk = mix(sky_low, sky_high, smoothstep(0.0, 0.55, r.y)); vec3 rf = sk;
	if (mirror > 0.5) { // look along the mirrored ray for something on the screen
		vec3 v0 = (VIEW_MATRIX * vec4(w, 1.0)).xyz; vec3 rv = normalize((VIEW_MATRIX * vec4(normalize(vec3(r.x, max(r.y, 0.03), r.z)), 0.0)).xyz); float st = 0.7; float hit = 0.0; vec2 huv = vec2(0.0);
		for (int i = 0; i < 11; i++) { vec3 q = v0 + rv * st; vec4 k = PROJECTION_MATRIX * vec4(q, 1.0); vec2 u = k.xy / k.w * 0.5 + 0.5; if (k.w <= 0.0 || u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) break; float z = far_at(u, INV_PROJECTION_MATRIX); huv = u; if (z > q.z && z > -400.0) { if (z - q.z < st * 1.1 + 1.0) hit = 1.0; break; } st *= 1.55; }
		vec2 ed = smoothstep(vec2(0.0), vec2(0.09), huv) * smoothstep(vec2(0.0), vec2(0.09), 1.0 - huv); if (hit > 0.5) rf = mix(sk, textureLod(screen, huv, 0.0).rgb, ed.x * ed.y * 0.85);
	}
	float d = COLOR.r + (a.g - 0.5) * 0.10; vec3 c = mix(vec3(0.170,0.400,0.330), vec3(0.036,0.235,0.255), smoothstep(0.10, 0.62, d)); c = mix(c, vec3(0.018,0.115,0.185), smoothstep(0.55, 1.05, d)); c *= mix(1.0, 0.35, gloom);
	float fr = pow(1.0 - clamp(dot(-vd, n), 0.0, 1.0), 3.0); c = mix(c, rf, clamp(0.10 + fr * 0.72, 0.0, 0.82));
	float shore = 1.0 - smoothstep(0.0, 0.20, COLOR.r); float wave = sin(COLOR.r * 46.0 + t * 1.5 + a.g * 5.0) * 0.5 + 0.5; float foam = smoothstep(0.62, 0.70, shore * 0.62 + wave * shore * 0.36 + (b.g - 0.5) * 0.42) + smoothstep(0.045, 0.015, COLOR.r + (b.g - 0.5) * 0.05);
	float line = smoothstep(0.80, 0.86, b.b * 0.55 + a.b * 0.45 + 0.10 * flow + COLOR.g * 0.5) * smoothstep(26.0, 8.0, gap) * mix(0.45, 1.0, flow); foam += line + smoothstep(0.55, 0.75, COLOR.g + (b.g - 0.5) * 0.9 + (a.b - 0.5) * 0.4);
	float fd = length(p - feet.xz); float near = step(abs(feet.y - w.y), 0.9); foam += near * smoothstep(0.10, 0.03, abs(fract(fd * 1.15 - t * 0.9) - 0.5) - 0.03) * smoothstep(1.9, 0.5, fd) * 0.75;
	float sp = smoothstep(0.988, 0.996, dot(r, normalize(sun))) * smoothstep(0.52, 0.66, b.g); foam = clamp(foam, 0.0, 1.0); c = mix(c, vec3(0.90,0.97,0.98) * mix(1.0, 0.35, gloom), foam * 0.88) + vec3(1.0,0.92,0.70) * sp * 1.5 * (1.0 - gloom);
	ALBEDO = vec3(0.0); EMISSION = c; ALPHA = clamp(max(smoothstep(0.0, 0.07, COLOR.r) * mix(0.50, 0.96, smoothstep(0.05, 0.75, d)), foam * smoothstep(-0.01, 0.02, COLOR.r)) + fr * 0.4 * smoothstep(0.0,0.07,COLOR.r), 0.0, 1.0); ROUGHNESS = 1.0;
}
