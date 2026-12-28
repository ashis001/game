shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled, ambient_light_disabled;
// The waterfall: long white strokes running down over blue-green. UV.x across, UV.y metres down, COLOR.r 1 at the foot.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform float speed = 1.0; uniform float gloom = 0.0;
void vertex(){ VERTEX += NORMAL * sin(UV.y * 2.2 - TIME * 4.0 + UV.x * 7.0) * 0.05; }
void fragment(){
	float y = UV.y - TIME * 3.1 * speed; float a = texture(brush, vec2(UV.x * 0.55, y * 0.050)).b; float b = texture(brush, vec2(UV.x * 1.10 + 0.3, y * 0.085)).b; float l = a * 0.6 + b * 0.55; vec3 c = mix(vec3(0.20,0.52,0.60), vec3(0.52,0.80,0.84), smoothstep(0.35, 0.55, l)); c = mix(c, vec3(0.96,0.99,1.0), smoothstep(0.55, 0.64, l + COLOR.r * 0.20)); float e = abs(UV.x - 0.5) * 2.0;
	EMISSION = c * mix(0.95, 0.35, gloom); ALBEDO = vec3(0.0); ALPHA = smoothstep(1.0, 0.80, e + (b - 0.5) * 0.7) * mix(0.93, 1.0, COLOR.r) * smoothstep(0.0, 0.15, UV.y);
}
