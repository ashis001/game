shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// Far mountains: forested folds above, dissolving into the valley mist below.
uniform vec3 tone : source_color; uniform vec3 mist : source_color = vec3(0.56,0.74,0.86); uniform float dark = 0.0; uniform float low = -20.0; uniform float high = 40.0; uniform float far_ = 0.0;
varying vec3 w; varying float top;
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float n2(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }
void vertex(){ w = VERTEX; top = COLOR.r; }
void fragment(){
	float a = atan(w.z, w.x) * 60.0; float f = n2(vec2(a*0.45, w.y*0.09))*0.55 + n2(vec2(a*1.3, w.y*0.26))*0.3 + n2(vec2(a*4.0, w.y*0.8))*0.15;
	vec3 c = tone * (0.72 + f*0.6 + 0.25*smoothstep(0.75,1.0,top)); float m = smoothstep(high, low, w.y + (f-0.5)*16.0);
	c = mix(c, mist, clamp(m*0.95 + far_, 0.0, 1.0)); ALBEDO = mix(c, vec3(0.075,0.09,0.115)*(0.7+f*0.6) + vec3(0.13,0.14,0.16)*m, dark*0.9);
}
