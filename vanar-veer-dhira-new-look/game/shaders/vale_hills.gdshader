shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Far hills covered with round tree crowns, each one lit from the sun side, dissolving into the morning mist below.
uniform vec3 tone : source_color; uniform vec3 mist : source_color = vec3(0.66,0.79,0.88); uniform float dark = 0.0; uniform float low = -20.0; uniform float high = 40.0; uniform float far_ = 0.0; uniform float grain = 1.0; uniform vec3 sun = vec3(0.5,0.6,-0.5); uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
varying vec3 w; varying float top; varying float face;
void vertex(){ w = VERTEX; top = COLOR.r; face = COLOR.g; }
vec2 h2(vec2 p){ return fract(sin(vec2(dot(p, vec2(127.1,311.7)), dot(p, vec2(269.5,183.3)))) * 43758.5453); }
void fragment(){
	float R = length(w.xz); vec2 p = vec2(atan(w.z, w.x) * R, w.y * 1.9) / (4.6 * grain); p += (texture(brush, p * 0.013).rg - 0.5) * 9.0; p.x += p.y * 0.37; vec2 c = floor(p); float best = 9.0; vec2 off = vec2(0.0); float id = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = c + vec2(float(x), float(y)); vec2 r = h2(g); vec2 q = g + r - p; float d = length(q) - r.x * 0.30; if (d < best) { best = d; off = -q; id = r.y; } }
	float az = atan(w.z, w.x); vec2 tang = vec2(-sin(az), cos(az)); float side = dot(tang, normalize(sun.xz)); float l = clamp(0.48 + off.y * 0.75 + off.x * side * 0.55 - best * 0.30, 0.0, 1.0); float big = texture(brush, p * 0.011).r; float slope = clamp(0.5 + face * side * 0.9, 0.0, 1.0);
	vec3 t = mix(tone * vec3(0.50,0.62,0.80), tone * vec3(1.45,1.35,0.95), smoothstep(0.15, 0.85, l * 0.55 + slope * 0.45 + (id - 0.5) * 0.22 + (big - 0.5) * 0.35)); float m = smoothstep(high, low, w.y + (big - 0.5) * 22.0); t = mix(t, mist, clamp(m * 0.92 + far_, 0.0, 1.0)); ALBEDO = mix(t, vec3(0.075,0.09,0.115) * (0.7 + l * 0.6) + vec3(0.13,0.14,0.16) * m, dark * 0.9);
}
