shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
// Sword arc: a crisp white-hot leading rim, the weapon colour bleeding inward, thin
// wind streaks through the body, and tapered ends, so it reads as a blade cut, not a smear.

uniform vec4 color : source_color = vec4(1.0, 0.85, 0.5, 1.0);
uniform float progress = 0.0;
uniform float fade = 1.0;
uniform float seed = 0.0;

float hash(float n) { return fract(sin(n * 91.345 + seed * 17.0) * 43758.5453); }

void fragment() {
	float along = UV.x;          // 0..1 around the arc
	float across = UV.y;         // 0 inner .. 1 outer rim
	float head = progress;
	// trail: full at the head, tapering behind it
	float behind = head - along;
	float trail = step(0.0, behind) * (1.0 - smoothstep(0.0, 0.6, behind));
	// tapered tips at both arc ends
	float tips = smoothstep(0.0, 0.12, along) * smoothstep(1.0, 0.85, along);
	// thickness shrinks toward the tail of the trail
	float thick = mix(1.0, 0.35, smoothstep(0.0, 0.6, behind));
	float body = smoothstep(1.0 - thick, 1.0 - thick + 0.25, across) * smoothstep(1.0, 0.9, across);
	// razor rim near the outer edge
	float rim = exp(-pow((across - 0.9) * 22.0, 2.0));
	// wind streaks: thin bands across the arc
	float band = floor(across * 14.0);
	float streak = smoothstep(0.55, 0.95, hash(band)) * smoothstep(0.0, 0.3, behind) * 0.6;
	float a = (body * (0.55 + streak) + rim * 1.4) * trail * tips * fade;
	vec3 hot = mix(color.rgb * 2.2, vec3(1.0, 0.98, 0.92) * 3.0, rim);
	ALBEDO = hot;
	ALPHA = clamp(a * color.a, 0.0, 1.0);
}
