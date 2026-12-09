shader_type spatial;
render_mode cull_disabled;
// Leaves: wind sway, translucency (light through leaves), and a dithered fade when the
// camera gets close so foliage never blocks the view of the hero.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform float alpha_cut = 0.45;
uniform float sway = 0.08;
uniform float near_fade = 2.6;

varying float v_cam_d;
varying float v_h;

void vertex() {
	float phase = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.23;
	float h = max(VERTEX.y - 1.0, 0.0);
	float s = sin(TIME * 1.4 + phase + VERTEX.x * 0.5) * sway * h * 0.25;
	s += sin(TIME * 3.7 + phase * 2.0 + VERTEX.z * 2.0) * sway * 0.15 * h * 0.25;
	VERTEX.x += s;
	VERTEX.z += s * 0.6;
	NORMAL = normalize(mix(NORMAL, normalize(VERTEX - vec3(0.0, 3.0, 0.0)), 0.5));
	v_cam_d = length((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
	v_h = VERTEX.y;
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	// dithered near-camera fade (stable 4x4 Bayer pattern)
	int x = int(FRAGCOORD.x) % 4;
	int y = int(FRAGCOORD.y) % 4;
	float bayer[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	float th = (bayer[y * 4 + x] + 0.5) / 16.0;
	float vis = smoothstep(near_fade * 0.45, near_fade, v_cam_d);
	if (vis < th) {
		discard;
	}
	vec3 c = t.rgb * tint;
	c *= mix(0.72, 1.08, clamp(v_h * 0.25, 0.0, 1.0));
	ALBEDO = c;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ROUGHNESS = 0.8;
	SPECULAR = 0.3;
	BACKLIGHT = c * 0.55;
}
