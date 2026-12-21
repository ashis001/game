shader_type canvas_item;
// Film finish: subtle sharpen, chromatic fringe at the edges, vignette and grain.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette = 0.38;
uniform float grain = 0.035;
uniform float aberration = 0.0015;
uniform float sharpen = 0.35;
uniform float hurt = 0.0;
uniform float fade = 0.0;

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	float r2 = dot(c, c);
	vec2 off = c * aberration * (1.0 + r2 * 4.0) * (1.0 + hurt * 3.0);
	vec3 col;
	col.r = texture(screen_tex, uv + off).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - off).b;
	if (sharpen > 0.0) {
		vec2 px = SCREEN_PIXEL_SIZE;
		vec3 blur = (texture(screen_tex, uv + vec2(px.x, 0.0)).rgb + texture(screen_tex, uv - vec2(px.x, 0.0)).rgb
			+ texture(screen_tex, uv + vec2(0.0, px.y)).rgb + texture(screen_tex, uv - vec2(0.0, px.y)).rgb) * 0.25;
		col += (col - blur) * sharpen;
	}
	float v = smoothstep(0.85, 0.18, r2 * (1.0 + vignette * 1.6));
	col *= mix(1.0, v, vignette * 1.6);
	col = mix(col, col * vec3(1.0, 0.25, 0.2) + vec3(0.12, 0.0, 0.0), hurt * smoothstep(0.05, 0.45, r2));
	col += (rnd(uv * 811.0 + fract(TIME * 7.3)) - 0.5) * grain;
	col = mix(col, vec3(0.0), fade);
	COLOR = vec4(col, 1.0);
}
