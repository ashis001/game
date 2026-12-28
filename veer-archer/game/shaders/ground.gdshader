shader_type spatial;
// Grass, leaf floor, trail and cliff blended by the painted colour and the slope.
// Two layered pictures instead of six single ones: cheaper on phones. No anisotropic filter with repeat: the Android emulator on a Mac cannot draw it and it is slow on phones; the -0.7 keeps the ground sharp.
uniform sampler2DArray tones : source_color, filter_linear_mipmap, repeat_enable; // 0 grass, 1 leaf floor, 2 trail, 3 cliff
uniform sampler2DArray bumps : hint_normal, filter_linear_mipmap, repeat_enable; // 0 grass, 1 trail
#include "meadow.gdshaderinc"
uniform sampler2D soft : filter_linear_mipmap, repeat_enable; // the jungle meadow, for the slope behind the tower
uniform vec3 green_a : source_color = vec3(0.20,0.42,0.09); uniform vec3 green_b : source_color = vec3(0.36,0.58,0.16);
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = NORMAL; TANGENT = vec3(1,0,0); BINORMAL = vec3(0,0,1); }
void fragment(){
	vec2 u = w.xz * 0.32; vec3 n = normalize(wn);
	float steep = smoothstep(0.80, 0.62, n.y);
	vec3 g = texture(tones, vec3(u, 0.0), -0.7).rgb; vec3 f = texture(tones, vec3(u * 0.8, 1.0), -0.7).rgb;
	vec3 t = texture(tones, vec3(w.xz * 0.36, 2.0), -0.7).rgb;
	float big = texture(tones, vec3(w.xz * 0.021, 1.0), -0.7).g;
	g = mix(g, f, smoothstep(0.55, 0.8, COLOR.g)) * mix(vec3(0.55,0.66,0.46), vec3(0.95,0.95,0.80), big * 1.6);
	g = mix(g, mix(green_a, green_b, clamp(big*2.2, 0.0, 1.0)) * clamp(0.45 + dot(g, vec3(0.33))*4.5, 0.45, 1.5), 0.85);
	vec3 cl = (abs(n.x) > abs(n.z)) ? texture(tones, vec3(w.zy * 0.14, 3.0), -0.7).rgb : texture(tones, vec3(w.xy * 0.14, 3.0), -0.7).rgb;
	float gr = dot(cl, vec3(0.33)); cl = mix(vec3(gr), cl, 0.35) * vec3(0.78,0.82,0.76); cl = mix(cl, g * 0.75, smoothstep(0.42, 0.62, big + n.y * 0.25));
	float path = smoothstep(0.25, 0.75, COLOR.r + (dot(t, vec3(0.33)) - 0.35) * 0.5 * step(0.05, COLOR.r));
	t = mix(vec3(dot(t, vec3(0.33))), t, 0.55) * vec3(1.0,0.96,0.90); ALBEDO = mix(mix(g, t, path), cl, steep); float far = smoothstep(18.0, 85.0, length(VERTEX)); ALBEDO *= mix(vec3(1.0), vec3(0.42,0.60,0.50), far); // near is bright, far is deep
	float down = smoothstep(-84.0, -96.0, w.z + (big - 0.3) * 8.0 * smoothstep(-95.9, -90.0, w.z)); if (down > 0.0) ALBEDO = mix(ALBEDO, mix(meadow(soft, w.xz) * 1.25, vec3(0.225,0.158,0.092), path), down * (1.0 - steep)); // into the forest floor of the jungle
	NORMAL_MAP = mix(texture(bumps, vec3(u, 0.0)).rgb, texture(bumps, vec3(w.xz * 0.36, 1.0)).rgb, path); NORMAL_MAP_DEPTH = 0.9 * (1.0 - steep);
	ROUGHNESS = 0.95; SPECULAR = 0.25;
}
