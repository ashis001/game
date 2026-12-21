shader_type sky;
uniform vec3 sky_c; uniform vec3 equator; uniform vec3 ground;
void sky() {
	float y = EYEDIR.y;
	COLOR = y > 0.0 ? mix(equator, sky_c, smoothstep(0.0, 0.5, y)) : mix(equator, ground, smoothstep(0.0, 0.3, -y));
}
