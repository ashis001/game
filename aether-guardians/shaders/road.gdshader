shader_type spatial;
// Asphalt with lane markings and kerbs. UV.x across the road (0..1), UV.y along it in metres.
uniform vec4 asphalt : source_color = vec4(0.11, 0.115, 0.13, 1.0);
uniform vec4 marking : source_color = vec4(0.9, 0.75, 0.3, 1.0);
uniform vec4 guide : source_color = vec4(0.25, 0.75, 1.0, 1.0);
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float x = UV.x;
	float dash = step(0.5, fract(UV.y / 4.0));
	float centre = step(abs(x - 0.5), 0.012) * dash;
	float edge = step(abs(x - 0.08), 0.01) + step(abs(x - 0.92), 0.01);
	float kerb = step(x, 0.03) + step(0.97, x);
	float grain = n(floor(UV * vec2(80.0, 20.0))) * 0.04;
	vec3 c = asphalt.rgb + grain;
	c = mix(c, marking.rgb, centre);
	c = mix(c, vec3(0.75), clamp(edge, 0.0, 1.0) * 0.7);
	c = mix(c, vec3(0.32, 0.33, 0.36), clamp(kerb, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = 0.8 - centre * 0.3;
	float flow = step(abs(x - 0.5), 0.05) * smoothstep(0.85, 1.0, fract(UV.y / 6.0 + TIME * 0.4)) * 0.0;
	EMISSION = guide.rgb * flow;
}
