shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, specular_schlick_ggx;
// Marsh water: rolling waves in the vertex stage, two scrolling ripple normal maps,
// sky reflection at grazing angles, shallow-to-deep colour and animated shore foam.
// Depth comes from a baked map of the terrain under the water (`depth_tex`, 0..1 = 0..max_depth m),
// so it works the same on Forward+ and the mobile Compatibility renderer.

uniform vec4 shallow_color : source_color = vec4(0.30, 0.62, 0.62, 1.0);
uniform vec4 deep_color : source_color = vec4(0.06, 0.24, 0.36, 1.0);
uniform vec4 sky_color : source_color = vec4(0.70, 0.84, 0.96, 1.0);
uniform vec4 foam_color : source_color = vec4(0.95, 0.98, 1.0, 1.0);
uniform sampler2D depth_tex : filter_linear, repeat_disable;
uniform sampler2D ripple_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D ripple_b : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D foam_noise : filter_linear_mipmap, repeat_enable;
uniform float map_half = 90.0;
uniform float max_depth = 1.0;
uniform float wave_height = 0.07;
uniform float ripple_strength = 0.55;
uniform bool lite = false;

varying vec3 wpos;
varying float vdepth;

float depth_at(vec2 xz) {
	return texture(depth_tex, (xz + map_half) / (2.0 * map_half)).r * max_depth;
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = depth_at(w.xz);
	// waves calm down toward the shore so the edge never lifts off the bank
	float amp = wave_height * smoothstep(0.0, 0.5, d);
	vec2 d1 = normalize(vec2(1.0, 0.35));
	vec2 d2 = normalize(vec2(-0.45, 1.0));
	vec2 d3 = normalize(vec2(0.8, -0.9));
	float p1 = dot(w.xz, d1) * 0.55 + TIME * 1.1;
	float p2 = dot(w.xz, d2) * 0.9 + TIME * 1.6;
	float p3 = dot(w.xz, d3) * 1.7 + TIME * 2.3;
	float h = sin(p1) * amp + sin(p2) * amp * 0.55 + sin(p3) * amp * 0.25;
	vec2 g = d1 * cos(p1) * amp * 0.55 + d2 * cos(p2) * amp * 0.55 * 0.9 + d3 * cos(p3) * amp * 0.25 * 1.7;
	VERTEX.y += h;
	NORMAL = normalize(vec3(-g.x, 1.0, -g.y));
	wpos = w;
	vdepth = d;
}

void fragment() {
	float d = depth_at(wpos.xz);
	vec2 uv = wpos.xz * 0.06;
	vec3 n1 = texture(ripple_a, uv + vec2(TIME * 0.018, TIME * 0.011)).rgb;
	vec3 n2 = texture(ripple_b, uv * 1.9 + vec2(-TIME * 0.025, TIME * 0.02)).rgb;
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = ripple_strength;

	float deep = smoothstep(0.05, 0.85, d);
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, deep);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	col = mix(col, sky_color.rgb, clamp(fres * 0.5, 0.0, 0.5));

	// shore foam: lines that lap in and out along the bank, broken up by noise
	float foam = 0.0;
	if (!lite) {
		float fn = texture(foam_noise, wpos.xz * 0.12 + vec2(TIME * 0.03, 0.0)).r;
		float lap = sin(d * 40.0 - TIME * 2.2) * 0.5 + 0.5;
		float band = 1.0 - smoothstep(0.0, 0.22, d);
		foam = band * smoothstep(0.45, 0.75, lap * 0.6 + fn * 0.7);
		foam = max(foam, (1.0 - smoothstep(0.0, 0.05, d)) * 0.9);
	} else {
		foam = (1.0 - smoothstep(0.0, 0.08, d)) * 0.7;
	}
	col = mix(col, foam_color.rgb, foam);

	ALBEDO = col;
	ROUGHNESS = mix(0.04, 0.6, foam);
	METALLIC = 0.0;
	SPECULAR = 0.7;
	ALPHA = clamp(mix(0.5, 0.92, deep) + foam, 0.0, 1.0);
}
