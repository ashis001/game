shader_type spatial;
render_mode unshaded;
uniform float energy = 2.2;
uniform float pulse = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
void fragment() {
	float p = 1.0 + pulse * sin(TIME * 4.0);
	ALBEDO = COLOR.rgb * tint.rgb * energy * p;
}
