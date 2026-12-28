shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, alpha_to_coverage;
// Jungle leaves, soft like a painting: light wraps round every crown and bush, the sun glows through, edges stay smooth, the distance turns into cool haze.
// COLOR.r = how open the spot is to the light (1 outside, 0 deep inside), COLOR.g = 0 for a flower petal, COLOR.b = 0 for the full dark heart of a crown. Never a leaf between the camera and Dhira.
global uniform vec3 hero; global uniform vec3 lens; global uniform vec3 amb; global uniform vec3 feet; global uniform float gust;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D bump : hint_normal, filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0); uniform vec3 petal : source_color = vec3(0.85,0.10,0.05); uniform vec3 heart : source_color = vec3(0.13,0.24,0.09); uniform float sway = 0.04; uniform float cut = 0.42; uniform float tall = 1.0; uniform float far_ = 100.0; uniform float shade = 0.5; uniform float bright = 1.0; uniform float wax = 0.3; uniform float dull = 0.0; uniform float calm = 0.0; uniform float airy = 0.25; uniform float tile = 0.0; uniform vec3 dye : source_color = vec3(0.5); uniform float dyed = 0.0; uniform float some = 0.0; // dye: another leaf or blossom colour, dyed: how much, some: 1 = only part of the leaves
#include "sway.gdshaderinc"
varying vec3 wp; varying vec3 var_; varying float up; varying vec3 vn;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; float v = fract(sin(dot(floor(o.xz*3.0), vec2(12.9,78.2)))*43758.5); var_ = vec3(v, fract(v*7.3), fract(v*31.7));
	up = clamp(VERTEX.y / tall, 0.0, 1.0); vec3 lean = to_local(MODEL_MATRIX, sway_(o, VERTEX.y * length(MODEL_MATRIX[1].xyz), 1.0 + UV2.x, TIME));
	float k = min(max(VERTEX.y, 0.0), 6.0) * sway * COLOR.b * (1.0 + 0.8 * wind); float ph = v * 6.283; // every branch nods slowly by itself, neighbours together
	VERTEX.y += sin(TIME*0.9 + wp.x*0.35 + wp.z*0.28 + ph) * k * 0.7; VERTEX.x += sin(TIME*0.75 + wp.z*0.30 + ph) * k * 0.5;
	VERTEX += NORMAL * sin(TIME*3.4 + wp.x*2.3 + wp.y*1.9 + wp.z*2.1) * (0.006 + 0.014 * wind) * COLOR.b * smoothstep(0.1, 1.0, VERTEX.y); // only the leaves flutter, a finger wide
	vec2 off_ = o.xz - feet.xz; float by = gust * smoothstep(2.2, 0.6, length(off_)) * (1.0 - smoothstep(1.6, 2.4, VERTEX.y)) * smoothstep(0.0, 1.0, VERTEX.y); lean += to_local(MODEL_MATRIX, vec3(off_.x, 0.0, off_.y) / max(length(off_), 0.1) * 0.10 * by); // low plants give way to Dhira
	VERTEX += lean; vn = normalize((MODELVIEW_MATRIX * vec4(NORMAL,0.0)).xyz);
}
float hash_(vec2 g){ return fract(sin(dot(g, vec2(41.3,289.1))) * 9173.7); }
float patch_(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash_(i), hash_(i + vec2(1,0)), f.x), mix(hash_(i + vec2(0,1)), hash_(i + vec2(1,1)), f.x), f.y); }
float dots(vec2 p){ return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
void fragment(){
	vec2 uv = tile > 0.5 ? vec2(UV.x, fract(UV.y)) : UV; vec4 c = texture(tex, uv); vec2 sz = vec2(textureSize(tex, 0)); vec2 dx = dFdx(UV*sz), dy = dFdy(UV*sz); float mip = max(0.0, 0.5 * log2(max(dot(dx,dx), dot(dy,dy)))); float gap = length(wp - lens);
	if (!IN_SHADOW_PASS) {
		float n = dots(FRAGCOORD.xy); vec3 a = hero + vec3(0.0,0.95,0.0) - lens; float t = dot(wp - lens, a) / max(dot(a,a), 0.01); float off = length(wp - lens - a * t);
		if (gap < 0.55 + n * 0.5 || (t > -0.2 && t < 0.88 && off < 0.55 + n * 0.45) || gap > far_ - n * 7.0) discard;
	}
	vec3 q = c.rgb; q = mix(q, textureLod(tex, uv, 4.5).rgb, calm); q = mix(q, vec3(dot(q, vec3(0.33))), dull); q *= tint * mix(vec3(1.02,0.86,0.66), vec3(0.62,0.76,0.70), var_.x) * (0.78 + 0.30 * var_.y) * bright;
	{ float l = dot(c.rgb, vec3(0.30,0.60,0.10)); float pick = mix(1.0, smoothstep(0.36, 0.60, patch_(uv * 6.0 + var_.xy * 7.0) * 0.6 + 0.4 * COLOR.r), some); q = mix(q, dye * l * 3.1 * (0.85 + 0.3 * var_.y), dyed * pick); }
	q = mix(petal * (0.45 + dot(c.rgb, vec3(1.1))), q, COLOR.g); q = mix(mix(heart, dye * 0.42, dyed * (1.0 - some * 0.6)) * mix(0.85, 1.05, up), q, COLOR.b); float ao = mix(shade, 1.0, up) * mix(0.50, 1.0, COLOR.r); q *= mix(ao, 1.0, 0.35);
	float dist = smoothstep(12.0, 60.0, gap); q = mix(q, vec3(dot(q, vec3(0.3,0.55,0.15))) * vec3(0.50,0.86,0.62), dist * 0.6);
	ALBEDO = q; AO = 1.0; ROUGHNESS = mix(0.95, 0.5, wax * (1.0 - dist)); SPECULAR = 0.28 * smoothstep(0.16, 0.5, wax) * ao; vec2 b = (texture(bump, uv).rg - 0.5) * (1.0 - smoothstep(6.0, 26.0, gap)) * COLOR.b; NORMAL = normalize(vn); if (COLOR.b > 0.5) NORMAL = normalize(vn + (TANGENT * b.x - BINORMAL * b.y) * 0.75);
	ALPHA = max(c.a * (1.0 + mip * 0.25), 1.0 - COLOR.b); ALPHA_SCISSOR_THRESHOLD = cut; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * sz;
	float sky = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y * 0.5 + 0.5; EMISSION = ALBEDO * amb * ao * mix(vec3(0.62,0.70,0.50), vec3(1.10,1.16,1.14), sky);
}
void light(){ // no hard edge between light and shade; leaves let some of the sun through
	float w = smoothstep(-0.65, 0.95, dot(NORMAL, LIGHT)); float through = pow(max(dot(VIEW, -LIGHT), 0.0), 3.0) * 0.55; float a = mix(ATTENUATION, 1.0, airy); DIFFUSE_LIGHT += LIGHT_COLOR / PI * a * (w * 0.46 + through * 0.6 * vec3(1.0,1.0,0.35)) * vec3(1.0,0.97,0.84);
	vec3 h = normalize(LIGHT + VIEW); SPECULAR_LIGHT += LIGHT_COLOR / PI * ATTENUATION * pow(max(dot(NORMAL, h), 0.0), 18.0) * SPECULAR_AMOUNT * max(0.84 - ROUGHNESS, 0.0) * 0.30;
}
