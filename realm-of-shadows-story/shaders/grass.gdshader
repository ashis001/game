shader_type spatial;
render_mode cull_disabled, world_vertex_coords, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.04, 0.12, 0.02);
uniform vec3 mid_color : source_color = vec3(0.17, 0.36, 0.06);
uniform vec3 tip_color : source_color = vec3(0.56, 0.70, 0.22);
uniform vec3 dry_color : source_color = vec3(0.62, 0.54, 0.24);
uniform sampler2D wind_noise : repeat_enable, filter_linear;
uniform float wind_strength = 0.55;
uniform float wind_speed = 1.3;
uniform vec2 wind_dir = vec2(0.85, 0.45);
uniform vec3 player_pos = vec3(0.0, -100.0, 0.0);
uniform float push_radius = 1.5;
uniform float fade_start = 22.0;
uniform float fade_end = 32.0;

varying float v_height;
varying float v_gust;
varying float v_dry;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float cam_d = length(origin - CAMERA_POSITION_WORLD);
	float keep = 1.0 - smoothstep(fade_start, fade_end, cam_d);
	VERTEX = origin + (VERTEX - origin) * keep;

	float h = UV.y;
	float bend = h * h;
	vec2 nuv = VERTEX.xz * 0.035 - wind_dir * TIME * 0.06 * wind_speed;
	float gust = texture(wind_noise, nuv).r;
	float ripple = sin(TIME * wind_speed * 2.3 + VERTEX.x * 0.7 + VERTEX.z * 0.5 + COLOR.a * 6.28) * 0.18;
	float sway = (gust * 1.4 - 0.35) + ripple;
	vec3 wdir = normalize(vec3(wind_dir.x, 0.0, wind_dir.y));
	VERTEX += wdir * sway * wind_strength * bend;
	VERTEX.y -= abs(sway) * wind_strength * bend * 0.25;

	vec3 d = VERTEX - player_pos;
	d.y = 0.0;
	float dist = length(d);
	float push = (1.0 - smoothstep(0.15, push_radius, dist)) * bend;
	VERTEX += normalize(d + vec3(0.0001, 0.0, 0.0)) * push * 0.55;
	VERTEX.y -= push * 0.4;

	v_height = h;
	v_gust = gust;
	v_dry = COLOR.r;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.65));
}

void fragment() {
	vec3 col = mix(base_color, mid_color, smoothstep(0.0, 0.55, v_height));
	col = mix(col, tip_color, smoothstep(0.45, 1.0, v_height));
	col = mix(col, dry_color, v_dry * 0.55 * v_height);
	col *= 0.85 + v_gust * 0.35;
	col *= mix(0.42, 1.0, smoothstep(0.0, 0.35, v_height));
	ALBEDO = col;
	ROUGHNESS = 0.75;
	SPECULAR = 0.25;
	BACKLIGHT = vec3(0.22, 0.3, 0.05) * v_height;
}
