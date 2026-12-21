// Short bursts emitted one particle at a time: keeps the colour and size each caller asked for.
shader_type particles;
uniform float size_min = 0.1; uniform float size_max = 0.2; uniform float grav = 0.0; uniform float damp = 1.5; uniform bool streak = false; uniform bool tumble = false;
uniform sampler2D ramp : repeat_disable; uniform sampler2D curve : repeat_disable;
float rand(uint s) { s = (s ^ 61u) ^ (s >> 16u); s *= 9u; s = s ^ (s >> 4u); s *= 0x27d4eb2du; s = s ^ (s >> 15u); return float(s) / 4294967295.0; }
void start() {
	uint s = NUMBER * 7u + RANDOM_SEED + INDEX * 131u;
	USERDATA1 = RESTART_COLOR ? vec4(1.0) : COLOR;
	USERDATA2 = vec4(mix(size_min, size_max, rand(s)) * (RESTART_ROT_SCALE ? 1.0 : length(TRANSFORM[0].xyz)), 0.0, 0.0, 0.0);
	CUSTOM = vec4(rand(s + 1u) * 6.2831, 0.0, floor(rand(s + 2u) * 4.0) / 4.0 + 0.001, 1.0);
	TRANSFORM[0].xyz = vec3(0.001, 0, 0); TRANSFORM[1].xyz = vec3(0, 0.001, 0); TRANSFORM[2].xyz = vec3(0, 0, 0.001); COLOR = vec4(0.0);
}
void process() {
	CUSTOM.y = min(1.0, CUSTOM.y + DELTA / LIFETIME);
	VELOCITY.y -= grav * DELTA; VELOCITY *= max(0.0, 1.0 - damp * DELTA);
	if (grav > 5.0 && TRANSFORM[3].y < 0.06) { VELOCITY = vec3(0.0); TRANSFORM[3].y = 0.06; }
	COLOR = USERDATA1 * texture(ramp, vec2(CUSTOM.y, 0.5));
	float k = max(0.001, USERDATA2.x * texture(curve, vec2(CUSTOM.y, 0.5)).r);
	if (streak) {
		float sp = length(VELOCITY); vec3 z = sp > 0.1 ? VELOCITY / sp : vec3(0, 0, 1); vec3 x = normalize(cross(abs(z.y) > 0.95 ? vec3(1, 0, 0) : vec3(0, 1, 0), z));
		TRANSFORM[0].xyz = x * k; TRANSFORM[1].xyz = cross(z, x) * k; TRANSFORM[2].xyz = z * max(k, sp * 0.045);
	} else if (tumble) {
		float a = CUSTOM.x + TIME * 11.0; vec3 x = vec3(cos(a), sin(a) * 0.6, sin(a) * 0.8); vec3 y = normalize(cross(x, vec3(0.3, 0.2, 0.9))); TRANSFORM[0].xyz = x * k; TRANSFORM[1].xyz = y * k; TRANSFORM[2].xyz = cross(x, y) * k;
	} else { TRANSFORM[0].xyz = vec3(k, 0, 0); TRANSFORM[1].xyz = vec3(0, k, 0); TRANSFORM[2].xyz = vec3(0, 0, k); }
}
