shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled;
// Inverted-hull ink outline for characters: the mesh pushed out along its normals and
// drawn back-faces only. Width grows with distance so the line stays about the same
// thickness on screen, and it takes the same light fog as the toon body.

uniform vec4 line_color : source_color = vec4(0.06, 0.05, 0.09, 1.0);
uniform float width = 0.012;
uniform vec4 fog_color : source_color = vec4(0.5, 0.55, 0.6, 1.0);
uniform float fog_density = 0.01;

void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float d = -v.z;
	VERTEX += NORMAL * width * clamp(d * 0.16, 0.7, 3.2);
}

void fragment() {
	ALBEDO = line_color.rgb;
	float d = length(VERTEX);
	FOG = vec4(fog_color.rgb, clamp(1.0 - exp(-d * fog_density), 0.0, 0.85));
}
