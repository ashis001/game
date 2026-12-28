shader_type spatial;
// The painted ground: meadow, warm earth path, sand at the water, rosy rock on the slopes. COLOR: r path, g noise, b sand, a under water.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform sampler2D path_ : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D soft : filter_linear_mipmap, repeat_enable;
#include "vale.gdshaderinc"
#include "meadow.gdshaderinc"
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = NORMAL; }
float ripple(vec2 p){ vec2 q = p + 0.35 * vec2(sin(p.y * 1.7 + TIME * 0.7), cos(p.x * 1.9 - TIME * 0.6)); float a = abs(sin(q.x * 2.3 + sin(q.y * 1.4 + TIME * 0.5) * 1.3)); float b = abs(sin(q.y * 2.6 - TIME * 0.4 + sin(q.x * 1.6 - TIME * 0.3) * 1.4)); return pow(1.0 - min(a, b), 7.0); }
void fragment(){
	vec3 n = normalize(wn); vec3 s = texture(brush, w.xz * 0.21).rgb; vec3 g = vale_grass(brush, w.xz) * (0.78 + 0.44 * s.g);
	vec3 t = texture(path_, w.xz * 0.27).rgb; t = mix(vec3(dot(t, vec3(0.33))), t, 0.92) * vec3(1.02,0.98,0.94);
	float e = COLOR.r + (s.g - 0.5) * 0.55 * step(0.02, COLOR.r); float path = smoothstep(0.38, 0.52, e); vec3 rim = mix(g, vec3(0.150,0.105,0.048), 0.55); g = mix(g, rim, smoothstep(0.12, 0.42, e));
	vec3 sand = mix(vec3(0.400,0.265,0.140), vec3(0.540,0.385,0.210), s.g) * mix(1.0, 0.70, smoothstep(0.0, 0.25, COLOR.a)); float sd = smoothstep(0.34, 0.50, COLOR.b + (s.g - 0.5) * 0.4 * step(0.02, COLOR.b));
	vec3 c = mix(g, t, path); c = mix(c, sand, sd); c = mix(c, c * vec3(0.42,0.62,0.60), COLOR.a);
	float steep = smoothstep(0.86, 0.74, n.y + (s.r - 0.5) * 0.22) * (1.0 - sd); if (steep > 0.0) c = mix(c, vale_rock(brush, w, n, 0.42 + n.y * 0.4, 0.0, 0.5), steep);
	float big = s.r; float down = smoothstep(-84.0, -96.0, w.z + (big - 0.5) * 8.0 * smoothstep(-95.9, -90.0, w.z)); if (down > 0.0) c = mix(c, mix(meadow(soft, w.xz) * 1.25, vec3(0.225,0.158,0.092), path), down * (1.0 - steep)); // into the forest floor of the jungle
	ALBEDO = c; EMISSION = vec3(0.75,0.95,0.80) * ripple(w.xz) * smoothstep(0.05, 0.4, COLOR.a) * (1.0 - COLOR.a * 0.6) * 0.16; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light(){ float w_ = smoothstep(-0.25, 0.85, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * w_; }
