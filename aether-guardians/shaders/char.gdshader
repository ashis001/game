shader_type spatial;
// Armour/suit: albedo from vertex colour, PBR params, cool rim light for readability from the iso camera.
uniform float metallic = 0.7;
uniform float roughness = 0.35;
uniform vec4 rim_color : source_color = vec4(0.55, 0.8, 1.0, 1.0);
uniform float rim_strength = 0.45;
uniform vec4 tint : source_color = vec4(1.0);
void fragment() {
	ALBEDO = COLOR.rgb * tint.rgb;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = rim_color.rgb * r * rim_strength;
}
