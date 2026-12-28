shader_type spatial;
render_mode cull_disabled;
// Grass, reeds, ferns, flowers, lotus: no pictures, only painted colours. COLOR: r light (0 root, 1 tip), g 0 leaf, .5 middle, .75 seed head, 1 petal, b its own number.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform vec3 petal : source_color = vec3(1.0); uniform vec3 petal2 : source_color = vec3(1.0); uniform vec3 leaf_ : source_color = vec3(0.0); uniform float far_ = 40.0; uniform float still = 0.0; uniform float lit = 1.0; global uniform vec3 lens; global uniform vec3 feet; global uniform float wind;
#include "vale.gdshaderinc"
varying vec3 c; varying float h;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; h = COLOR.r; float up = max(VERTEX.y, 0.0); float gap = length(o - lens); float s = 1.0 - smoothstep(far_ * 0.7, far_, gap + fract(o.x * 7.7 + o.z * 3.1) * 5.0); s *= mix(0.12, 1.0, smoothstep(1.0, 2.6, gap)); p.y = mix(o.y, p.y, s);
	float g = texture(brush, p.xz * 0.012 + vec2(TIME * 0.018, TIME * 0.011)).r; vec2 push = p.xz - feet.xz; float d = length(push); vec2 bend = vec2(0.85,0.40) * ((g - 0.5) * 0.9 * (1.0 + wind) + 0.35 * wind + sin(TIME * 1.7 + o.x * 1.1 + o.z) * 0.04) + push / max(d, 0.05) * smoothstep(0.95, 0.2, d) * 0.7 * step(abs(feet.y - o.y), 1.0);
	p.xz += bend * up * (1.0 - still); p.y -= dot(bend, bend) * up * 0.35 * (1.0 - still); if (still > 0.5) p.y += sin(TIME * 1.1 + o.x * 0.9 + o.z * 1.3) * 0.012; VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
	vec3 gr = vale_grass(brush, o.xz); vec3 tip = gr * vec3(2.35,2.0,1.75) + vec3(0.030,0.030,0.0); c = mix(gr * 0.80, tip, smoothstep(0.05, 1.0, h)) * mix(0.86, 1.14, COLOR.b) * (0.92 + 0.30 * smoothstep(0.5, 0.75, g) * h); if (dot(leaf_, vec3(1.0)) > 0.01) c = leaf_ * mix(0.45, 1.25, h) * mix(0.85, 1.15, COLOR.b);
	if (COLOR.g > 0.9) c = mix(petal, petal2, COLOR.b) * mix(0.55, 1.05, h); else if (COLOR.g > 0.6) c = vec3(0.30,0.17,0.075); else if (COLOR.g > 0.3) c = vec3(0.90,0.56,0.08);
	NORMAL = vec3(0.0,1.0,0.0);
}
void fragment(){ ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0,1.0,0.0,0.0)).xyz); AO = mix(0.6, 1.0, h); AO_LIGHT_AFFECT = 0.3; }
void light(){ float through = pow(max(dot(VIEW, -LIGHT), 0.0), 3.0) * 0.5 * h; DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * (smoothstep(-0.25, 0.85, dot(NORMAL, LIGHT)) + through); }
