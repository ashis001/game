shader_type spatial;
render_mode cull_disabled;
// The endless roof of the jungle, seen only from far away. The ring follows Dhira; the shape stays fixed in the world.
uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform sampler2D crowns : filter_linear_mipmap, repeat_enable; varying vec3 wp; varying float hh;
float hgt(vec2 p){ return texture(noise, p*0.0021).r * 26.0 + texture(noise, p*0.017).r * 7.0; }
void vertex(){ vec3 o = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; hh = COLOR.r; o.y -= 40.0 * smoothstep(-122.0, -100.0, o.z) * hh; o.y += (hgt(o.xz) - 14.0) * hh + 9.0 * hh; wp = o; VERTEX = (inverse(MODEL_MATRIX) * vec4(o,1.0)).xyz; }
void fragment(){
	if (wp.z > -100.0) discard; // south of the jungle lies the ridge with its misty valley
	vec2 q = wp.xz + vec2(wp.y*0.9, wp.y*0.7); float a = texture(noise, q*0.045).r, b = texture(noise, q*0.16 + a).r; vec2 e = vec2(1.5,0.0); vec3 n = normalize(vec3(hgt(wp.xz-e.xy) - hgt(wp.xz+e.xy), 2.2, hgt(wp.xz-e.yx) - hgt(wp.xz+e.yx)) + (vec3(b,0.5,a) - 0.5) * 2.4);
	float g = length(wp - CAMERA_POSITION_WORLD); vec3 c = mix(vec3(0.035,0.075,0.032), vec3(0.115,0.185,0.070), smoothstep(0.3,0.75,a*0.5+b*0.5)); float top = 1.0 - texture(crowns, q*0.0105 + a*0.03).r; float small = 1.0 - texture(crowns, q*0.027).r; float dome = smoothstep(0.15, 0.85, top) * 0.7 + smoothstep(0.2, 0.9, small) * 0.3; c = c * mix(0.22, 1.45, dome) * vec3(0.86,0.90,0.62); c = mix(c, vec3(0.045,0.115,0.105), smoothstep(150.0, 620.0, g) * 0.8); ALBEDO = c * mix(0.12, 1.0, hh); NORMAL = normalize((VIEW_MATRIX * vec4(n,0.0)).xyz); ROUGHNESS = 0.95; SPECULAR = 0.1;
}
