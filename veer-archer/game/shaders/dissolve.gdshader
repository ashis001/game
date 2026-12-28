shader_type spatial;
render_mode cull_disabled;
// A beaten raider burns away into golden light.
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float k = 0.0; uniform vec4 bright = vec4(1.0);
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x), mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x), f.y); }
void fragment(){
	float v = n(UV*16.0)*0.7 + n(UV*41.0)*0.3; float e = v - k*1.15 + 0.06;
	if (e < 0.0) discard;
	float edge = 1.0 - smoothstep(0.0, 0.13, e);
	ALBEDO = texture(tex, UV).rgb * bright.rgb * (1.0 - k*0.5); ROUGHNESS = 0.85;
	EMISSION = mix(vec3(1.0,0.35,0.05), vec3(1.0,0.85,0.4), edge) * edge * 1.3 * step(0.001, k);
}
