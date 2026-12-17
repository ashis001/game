shader_type spatial;
render_mode cull_back;
// KayKit Forest Nature Pack: one gradient atlas. The top quarter of the atlas (UV.y < 0.25)
// is leaves, the next quarter bark, the next rock. Leaves are recoloured to the biome tint
// (keeping the pack's soft top-to-bottom shading), sway in the wind, and fade out with a
// dither when the camera gets close so foliage never hides the hero.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec3 leaf_tint : source_color = vec3(0.42, 0.80, 0.28);
uniform vec3 bark_tint : source_color = vec3(1.0);
uniform vec3 rock_tint : source_color = vec3(1.0);
uniform float leaf_gain = 0.82;
uniform float sway = 0.06;
uniform float near_fade = 2.6;
uniform float fade_leaves_only = 1.0;

varying float v_cam_d;
varying float v_leaf;

void vertex() {
	v_leaf = UV.y < 0.25 ? 1.0 : 0.0;
	float phase = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.23;
	float h = max(VERTEX.y - 1.0, 0.0);
	float s = sin(TIME * 1.3 + phase + VERTEX.x * 0.4) * sway * h * 0.22;
	s += sin(TIME * 3.4 + phase * 2.0 + VERTEX.z * 1.6) * sway * 0.12 * h * 0.22 * v_leaf;
	VERTEX.x += s;
	VERTEX.z += s * 0.6;
	v_cam_d = length((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
}

void fragment() {
	vec3 t = texture(albedo_tex, UV).rgb;
	int x = int(FRAGCOORD.x) % 4;
	int y = int(FRAGCOORD.y) % 4;
	float bayer[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	float th = (bayer[y * 4 + x] + 0.5) / 16.0;
	float vis = smoothstep(near_fade * 0.45, near_fade, v_cam_d);
	if (vis < th && (fade_leaves_only < 0.5 || v_leaf > 0.5)) {
		discard;
	}
	vec3 c;
	if (UV.y < 0.25) {
		// the pack's green runs ~0.55 (top) to ~0.25 (bottom) in luminance: keep that shading
		float l = dot(t, vec3(0.3, 0.59, 0.11));
		// deep underside, bright crown: the pack's gradient pushed further, plus world-up light
		float up = clamp(dot((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0)) * 0.5 + 0.5, 0.0, 1.0);
		c = leaf_tint * mix(0.3, 1.15, smoothstep(0.03, 0.4, l)) * mix(0.75, 1.1, up) * leaf_gain;
	} else if (UV.y < 0.5) {
		c = t * bark_tint;
	} else {
		c = t * rock_tint;
	}
	ALBEDO = c;
	ROUGHNESS = 0.75;
	SPECULAR = 0.35;
	BACKLIGHT = c * 0.35 * v_leaf;
}
