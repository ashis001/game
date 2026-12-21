shader_type canvas_item;
// Phone/tablet version of post.gdshader: the same vignette, low-health tint and fade to black,
// drawn as a see-through overlay. It never reads back the rendered screen, which on a
// Retina-size display costs a full copy of every frame.

uniform float vignette = 0.38;
uniform float hurt = 0.0;
uniform float fade = 0.0;
uniform float grain = 0.0;
uniform float aberration = 0.0;
uniform float sharpen = 0.0;

void fragment() {
	vec2 c = UV - 0.5;
	float r2 = dot(c, c);
	float v = 1.0 - smoothstep(0.85, 0.18, r2 * (1.0 + vignette * 1.6));
	float dark = v * vignette * 1.6;
	float red = hurt * smoothstep(0.05, 0.45, r2);
	vec3 col = mix(vec3(0.0), vec3(0.45, 0.0, 0.0), red / max(dark + red, 0.001));
	float a = clamp(max(dark, red * 0.75), 0.0, 1.0);
	a = mix(a, 1.0, fade);
	col = mix(col, vec3(0.0), fade);
	COLOR = vec4(col, a);
}
