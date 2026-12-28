shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// An arrow's track of pure light: white in the middle, golden outside. tail 1: fades towards the end behind it.
uniform vec3 tone : source_color = vec3(1.0, 0.82, 0.46); uniform float power = 1.0; uniform float tail = 0.0;
void fragment(){ float s = abs(dot(normalize(NORMAL), normalize(VIEW))); float run = 0.75 + 0.25 * sin(UV.y * 30.0 + TIME * 40.0 + sin(UV.x * 25.0)); ALBEDO = mix(tone, vec3(1.0, 0.97, 0.88), pow(s, 4.0)); ALPHA = clamp(pow(s, 2.0) * run * power * mix(1.0, pow(clamp(UV.y * 2.0, 0.0, 1.0), 1.4), tail), 0.0, 1.0); }
