shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Plants: cut-out leaves that sway and let light through.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 leaf : source_color = vec3(0.42,0.80,0.28); uniform float fresh = 0.0;
uniform float sway = 0.05; uniform float cut = 0.4;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; float k = max(VERTEX.y, 0.0) * sway;
	VERTEX.x += sin(TIME * 1.3 + p.x * 0.5 + p.z * 0.4) * k + sin(TIME * 3.1 + p.x * 2.0) * k * 0.25;
}
void fragment(){
	vec4 c = texture(tex, UV); float lum = dot(c.rgb, vec3(0.25,0.60,0.15)); float green = smoothstep(-0.015, 0.01, c.g - max(c.r*0.92, c.b*0.8)); c.rgb = mix(c.rgb, leaf * clamp(0.5 + lum*4.5, 0.5, 1.3), fresh * green); float far = smoothstep(18.0, 85.0, length(VERTEX)); c.rgb *= mix(vec3(1.0), vec3(0.38,0.58,0.46), far); ALBEDO = c.rgb * tint; ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = cut;
	ROUGHNESS = 0.8; SPECULAR = 0.2; BACKLIGHT = c.rgb * tint * 0.55;
	if(!FRONT_FACING) NORMAL = -NORMAL;
}
