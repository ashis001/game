shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
// A jungle pool: dark green water, small waves, light rim at the shore.
varying vec3 wp; uniform float size = 6.0;
float w(vec2 p){ return sin(p.x*2.1 + TIME*0.9) * 0.5 + sin(p.y*2.7 - TIME*1.1 + p.x) * 0.35 + sin((p.x+p.y)*5.3 + TIME*1.7) * 0.18; }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 p = wp.xz; vec2 g = vec2(w(p+vec2(0.05,0)) - w(p-vec2(0.05,0)), w(p+vec2(0,0.05)) - w(p-vec2(0,0.05))) * 0.55; vec3 n = normalize(vec3(-g.x, 1.0, -g.y)); NORMAL = normalize((VIEW_MATRIX * vec4(n,0.0)).xyz);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); vec2 e = UV*2.0-1.0; float an = atan(e.y, e.x); float r = length(e) * (1.0 + 0.07*sin(an*3.0+1.0) + 0.05*sin(an*7.0) + 0.02*sin(an*15.0)); if (r > 0.99) discard; vec3 c = mix(vec3(0.010,0.045,0.032), vec3(0.055,0.085,0.040), smoothstep(0.45,1.0,r)); ALBEDO = mix(c, vec3(0.30,0.42,0.33), f*0.38); EMISSION = ALBEDO * 0.75 + vec3(0.9,1.0,0.8) * smoothstep(0.62, 0.95, w(p * 1.7 + w(p.yx * 0.9)) * 0.9) * 0.06; ALPHA = mix(0.94, 0.0, smoothstep(0.80,0.99,r)); ROUGHNESS = 0.16; SPECULAR = 0.4;
}
