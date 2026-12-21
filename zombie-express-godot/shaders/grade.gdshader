// Final look: cool shadows, warm highlights, vignette, a little film grain, and the red edge when hurt.
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec3 shadows_tone = vec3(1.0); uniform vec3 highlights_tone = vec3(1.0);
uniform float vignette = 0.34; uniform float hurt = 0.0; uniform float low_hp = 0.0; uniform float fade = 0.0;
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c *= mix(shadows_tone, highlights_tone, smoothstep(0.05, 0.75, l));
	vec2 q = SCREEN_UV - 0.5; float r = dot(q, q) * 2.0;
	c *= 1.0 - vignette * smoothstep(0.12, 1.0, r) * 1.6;
	float edge = smoothstep(0.16, 0.95, r);
	c = mix(c, vec3(0.45, 0.02, 0.01), edge * clamp(hurt + low_hp * (0.55 + 0.2 * sin(TIME * 5.0)), 0.0, 0.85));
	c += (fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 91.0, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.016;
	COLOR = vec4(c * (1.0 - fade), 1.0);
}
