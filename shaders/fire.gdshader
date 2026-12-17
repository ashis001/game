shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Procedural flame on an upright, camera-turning quad: two scrolling noise layers lick
// the outline upward, the shape narrows to flickering tongues, and the colour runs from
// a white-yellow core through orange to deep red at the edges.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float intensity = 2.2;
uniform float seed = 0.0;
uniform float speed = 1.0;
uniform vec3 hot : source_color = vec3(1.0, 0.82, 0.42);
uniform vec3 mid : source_color = vec3(1.0, 0.5, 0.08);
uniform vec3 cool : source_color = vec3(0.85, 0.12, 0.02);

void vertex() {
	// turn around the vertical axis to face the camera, keep the node's scale
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	vec3 fwd = normalize(cross(right, vec3(0.0, 1.0, 0.0)));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(right * sc.x, 0.0), vec4(0.0, sc.y, 0.0, 0.0), vec4(fwd, 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);            // y: 0 at the base, 1 at the top
	float t = TIME * speed + seed * 13.7;
	float n1 = texture(noise_tex, vec2(uv.x * 1.1 + seed, uv.y * 0.8 - t * 0.85)).r;
	float n2 = texture(noise_tex, vec2(uv.x * 2.4 - seed, uv.y * 1.7 - t * 1.6)).r;
	float n = n1 * 0.62 + n2 * 0.38;
	float x = (uv.x - 0.5) * 2.0;
	x += (n - 0.5) * 0.7 * uv.y;                  // the flame sways more toward the tips
	float w = mix(0.85, 0.05, pow(uv.y, 0.9));
	float shape = 1.0 - smoothstep(w * 0.45, w, abs(x));
	float body = smoothstep(0.0, 0.08, uv.y) * (1.0 - smoothstep(0.35, 1.0, uv.y + (n - 0.5) * 0.8));
	float f = clamp(shape * body * (0.55 + n * 1.0), 0.0, 1.0);
	f = smoothstep(0.1, 0.85, f);
	vec3 c = mix(cool, mid, smoothstep(0.1, 0.45, f));
	c = mix(c, hot, smoothstep(0.55, 0.95, f));
	ALBEDO = c * intensity * f;
	ALPHA = f;
}
