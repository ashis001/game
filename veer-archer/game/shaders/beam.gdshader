shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A soft beam of light: bright in the middle, no hard sides, fading upwards.
uniform vec3 tone : source_color = vec3(1.0,0.75,0.3); uniform float power = 0.6;
void fragment(){ float s = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 3.0); float up = pow(clamp(UV.y * 2.0, 0.0, 1.0), 1.6); float streak = 0.8 + 0.2 * sin(UV.x * 60.0 + TIME * 2.0); ALBEDO = tone; ALPHA = s * up * streak * power * smoothstep(1.5, 4.0, length(VERTEX)); }
