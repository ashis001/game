shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, alpha_to_coverage;
// Soft grass: painted tufts that take their green from the ground they stand on, light at the tips, moving in slow waves of wind and giving way to Dhira's feet.
#include "meadow.gdshaderinc"
global uniform vec3 hero; global uniform vec3 lens; global uniform vec3 amb; global uniform vec3 feet;
global uniform float wind; uniform sampler2D tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D soft : filter_linear_mipmap, repeat_enable; uniform float far_ = 34.0;
varying vec3 wp; varying float h; varying vec3 green; varying float wave; varying vec3 vn;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; h = 1.0 - UV.y; green = meadow(soft, wp.xz); float g = length(o - lens); float s = 1.0 - smoothstep(far_ * 0.62, far_, g + fract(o.x * 7.7 + o.z * 3.1) * 5.0); wp.y = mix(o.y, wp.y, s);
	wave = texture(soft, wp.xz * 0.018 + vec2(TIME * 0.021, TIME * 0.013)).r; vec2 push = wp.xz - feet.xz; float d = length(push); vec2 bend = vec2(0.8, 0.45) * ((wave - 0.5) * 0.75 * (1.0 + 0.8 * wind) + 0.45 * wind + sin(TIME * 2.3 + wp.x * 1.3 + wp.z) * 0.035) + push / max(d, 0.05) * smoothstep(0.85, 0.15, d) * 0.34 * step(abs(feet.y - o.y), 1.0);
	wp.xz += bend * h * h * 0.55; wp.y -= dot(bend, bend) * h * 0.35; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; vn = normalize((VIEW_MATRIX * vec4(normalize(vec3(bend.x * 0.5, 1.0, bend.y * 0.5)), 0.0)).xyz);
}
float dots(vec2 p){ return fract(52.9829189 * fract(dot(floor(p), vec2(0.06711056, 0.00583715)))); }
void fragment(){
	vec4 c = texture(tex, UV); vec2 sz = vec2(textureSize(tex, 0)); vec2 dx = dFdx(UV*sz), dy = dFdy(UV*sz); float mip = max(0.0, 0.5 * log2(max(dot(dx,dx), dot(dy,dy)))); if (length(wp - lens) < 0.7 + dots(FRAGCOORD.xy) * 0.6) discard;
	vec3 q = green * mix(0.92, 1.0, c.r) * mix(vec3(1.0), vec3(1.95,1.80,1.55), smoothstep(0.15, 1.0, h)) * (0.90 + smoothstep(0.45, 0.72, wave) * 0.28 * h); q *= mix(1.0, 0.62 + c.r * 0.5, 0.8);
	ALBEDO = q; ROUGHNESS = 1.0; SPECULAR = 0.0; NORMAL = normalize(vn); ALPHA = c.a * (1.0 + mip * 0.3); ALPHA_SCISSOR_THRESHOLD = 0.4; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * sz; EMISSION = q * amb * vec3(1.02,1.08,1.04);
}
void light(){ float w = smoothstep(-0.4, 0.9, dot(NORMAL, LIGHT)); float through = pow(max(dot(VIEW, -LIGHT), 0.0), 3.0) * 0.5 * h; DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * (w * 0.50 + through * 0.6) * vec3(1.0,0.97,0.82); }
