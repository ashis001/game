// One explosion puff: burns from white through orange to dark smoke, eaten away by noise as it ages.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 smoke_c = vec3(0.05, 0.047, 0.043);
uniform float heat = 1.0;
varying float life; varying float seed;
void vertex() {
	life = INSTANCE_CUSTOM.y; seed = INSTANCE_CUSTOM.x;
	float s = length(MODEL_MATRIX[0].xyz); float a = seed + life * 0.7 * (seed > 3.14 ? 1.0 : -1.0);
	mat2 r = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; c.xy += r * VERTEX.xy * s; c.z += s * 0.25;
	POSITION = PROJECTION_MATRIX * vec4(c, 1.0);
}
void fragment() {
	vec2 u = UV - 0.5; float r = length(u) * 2.0; vec2 o = vec2(seed * 1.7, seed * 0.9);
	float n = texture(noise, UV * 0.30 + o).r * 0.62 + texture(noise, UV * 0.75 - o + vec2(0.0, life * 0.25)).r * 0.38;
	float body = 1.0 - r + (n - 0.5) * 1.25;
	float cut = mix(0.08, 0.62, life * life); float d = smoothstep(cut, cut + 0.28, body);
	float h = clamp(n * 1.1 + (1.0 - r) * 0.75 - life * 3.1, 0.0, 1.0) * heat;
	vec3 fire = mix(vec3(0.9, 0.06, 0.004), vec3(2.3, 0.95, 0.2), h * h) * smoothstep(0.02, 0.35, h);
	float lit = 0.6 + 0.9 * clamp(n + u.y * -0.8, 0.0, 1.0);
	float a = d * (1.0 - smoothstep(0.5, 1.0, life)) * COLOR.a;
	ALBEDO = (fire + smoke_c * lit * (1.0 - h * 0.7)) * a * COLOR.rgb; ALPHA = a * mix(0.68, 0.92, h);
}
