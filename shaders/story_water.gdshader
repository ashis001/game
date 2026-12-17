shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec3 deep : source_color = vec3(0.05, 0.12, 0.16);
uniform vec3 sky : source_color = vec3(1.0, 0.72, 0.48);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float w = sin(wp.x * 0.9 + TIME) * sin(wp.z * 0.7 - TIME * 0.8) + 0.5 * sin(wp.x * 2.3 - wp.z * 1.9 + TIME * 1.6);
	vec3 n = normalize(vec3(w * 0.02, 1.0, w * 0.03));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = deep;
	EMISSION = sky * (0.15 + 0.75 * fr);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
}
