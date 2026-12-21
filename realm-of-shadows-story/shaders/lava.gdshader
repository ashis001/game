shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;
// Molten lava for the Cinder Caldera lakes: slow churning flow, a dark cooling crust that
// cracks into glowing seams, a white-hot core in the deep parts and a bright burning rim
// where it meets the shore. Depth comes from the same baked map as the water shader.

uniform sampler2D depth_tex : filter_linear, repeat_disable;
uniform sampler2D flow_a : filter_linear_mipmap, repeat_enable;
uniform sampler2D flow_b : filter_linear_mipmap, repeat_enable;
uniform float map_half = 90.0;
uniform float max_depth = 1.0;
uniform vec3 crust : source_color = vec3(0.10, 0.04, 0.03);
uniform vec3 glow_lo : source_color = vec3(0.95, 0.20, 0.02);
uniform vec3 glow_hi : source_color = vec3(1.0, 0.72, 0.22);
uniform float energy = 2.0;

varying vec3 wpos;

float depth_at(vec2 xz) {
	return texture(depth_tex, (xz + map_half) / (2.0 * map_half)).r * max_depth;
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = depth_at(w.xz);
	// a slow heave, calm at the shore
	VERTEX.y += sin(w.x * 0.35 + TIME * 0.6) * sin(w.z * 0.3 - TIME * 0.45) * 0.05 * smoothstep(0.0, 0.5, d);
	wpos = w;
}

void fragment() {
	float d = depth_at(wpos.xz);
	vec2 uv = wpos.xz * 0.045;
	float a = texture(flow_a, uv + vec2(TIME * 0.012, TIME * 0.007)).r;
	float b = texture(flow_b, uv * 2.1 - vec2(TIME * 0.02, -TIME * 0.014) + a * 0.18).r;
	float n = a * 0.55 + b * 0.45;
	// crust plates: dark where the noise is high, glowing seams in between
	float seam = 1.0 - smoothstep(0.34, 0.46, n);
	float deep = smoothstep(0.1, 0.8, d);
	float heat = clamp(seam * 0.9 + deep * 0.15 + (1.0 - smoothstep(0.0, 0.1, d)) * 0.8, 0.0, 1.0);
	float pulse = 0.85 + 0.15 * sin(TIME * 1.7 + n * 9.0);
	vec3 hot = mix(glow_lo, glow_hi, smoothstep(0.55, 1.0, heat));
	ALBEDO = mix(crust, hot * 0.6, heat);
	EMISSION = hot * heat * heat * energy * pulse;
	ROUGHNESS = mix(0.85, 0.35, heat);
	METALLIC = 0.0;
	SPECULAR = 0.3;
}
