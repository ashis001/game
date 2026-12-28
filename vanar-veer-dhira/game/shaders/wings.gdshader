shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color; uniform float beat = 5.0; uniform float amount = 0.5;
void vertex(){ // the wings and cape sit behind the body: swing them round the back
	float k = smoothstep(0.02,-0.10,VERTEX.z) * smoothstep(0.16,0.42,abs(VERTEX.x)) * step(-0.75, VERTEX.y);
	float a = sin(TIME*beat) * amount * k; float x = abs(VERTEX.x) - 0.15; VERTEX.z += -sin(a) * x * 1.1; VERTEX.x = sign(VERTEX.x) * (0.15 + x * (1.0 + 0.7*k) * cos(a)); VERTEX.y += k * x * 0.3;
}
void fragment(){ vec3 c = texture(tex, UV).rgb; ALBEDO = mix(vec3(dot(c,vec3(0.33))), c, 0.8) * 0.9; ROUGHNESS = 0.6; float r = pow(1.0 - clamp(dot(NORMAL, VIEW),0.0,1.0), 3.0); EMISSION = vec3(0.45,0.55,0.75) * r * 0.14; }
