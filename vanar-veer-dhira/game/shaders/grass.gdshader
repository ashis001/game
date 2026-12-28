shader_type spatial;
render_mode cull_disabled;
// Real grass blades: dark at the root, bright at the tip, bending in the wind.
uniform vec3 base : source_color = vec3(0.10,0.30,0.05); uniform vec3 mid : source_color = vec3(0.27,0.58,0.12); uniform vec3 tip : source_color = vec3(0.66,0.88,0.30);
varying float h; varying vec3 c;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; h = COLOR.r;
	float w = sin(TIME*1.6 + p.x*0.35 + p.z*0.5) * 0.09 + sin(TIME*3.7 + p.x*1.9) * 0.025;
	VERTEX.x += w * h * h; float v = fract(sin(dot(floor(p.xz*0.7), vec2(12.9,78.2)))*43758.5);
	c = vec3(0.85 + v*0.2 + COLOR.g*0.15); NORMAL = vec3(0.0,1.0,0.0);
}
void fragment(){ vec3 g = mix(mix(base, mid, smoothstep(0.0,0.5,h)), tip, smoothstep(0.45,1.0,h)) * c; g *= mix(vec3(1.0), vec3(0.55,0.72,0.60), smoothstep(14.0, 38.0, length(VERTEX))); ALBEDO = g; ROUGHNESS = 0.85; SPECULAR = 0.15; BACKLIGHT = g * h * 0.6; NORMAL = normalize((VIEW_MATRIX * vec4(0.0,1.0,0.0,0.0)).xyz); }
