shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 color : source_color = vec4(1.0, 0.85, 0.5, 1.0);
uniform float progress = 0.0;
uniform float fade = 1.0;

void fragment() {
	float along = UV.x;
	float head = progress;
	float trail = smoothstep(head - 0.55, head, along) * step(along, head);
	float edge = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.55, UV.y);
	float core = pow(UV.y, 2.0);
	float a = trail * edge * fade;
	ALBEDO = color.rgb * (1.5 + core * 2.5);
	ALPHA = clamp(a * color.a, 0.0, 1.0);
}
