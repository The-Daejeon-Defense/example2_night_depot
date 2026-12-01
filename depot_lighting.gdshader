shader_type canvas_item;
render_mode unshaded;

uniform vec2 flashlight_position;
uniform vec2 flashlight_direction = vec2(1.0, 0.0);

float pool(vec2 point, vec2 center, float radius) {
	return 1.0 - smoothstep(0.06, 1.0, distance(point, center) / radius);
}

void fragment() {
	vec2 point = UV * vec2(880.0, 360.0);
	vec2 ray = point - flashlight_position;
	float distance_to_player = length(ray);
	float forward = dot(ray / max(0.001, distance_to_player), flashlight_direction);
	float beam = smoothstep(0.76, 0.97, forward)
		* (1.0 - smoothstep(30.0, 236.0, distance_to_player));
	float spill = pool(point, flashlight_position, 75.0);
	float lamps = max(
		max(pool(point, vec2(69.0, 97.0), 150.0), pool(point, vec2(463.0, 229.0), 147.0)),
		pool(point, vec2(820.0, 179.0), 154.0)
	);
	float edges = smoothstep(0.23, 0.70, length(UV - vec2(0.5)));
	float shadow = clamp(0.30 + 0.27 * edges - beam * 0.45 - spill * 0.30 - lamps * 0.33, 0.0, 0.65);
	vec3 night = vec3(0.023, 0.036, 0.048);
	vec3 tungsten = vec3(0.83, 0.60, 0.34);
	float warmth = lamps * 0.13;
	float flashlight_tint = max(beam, spill * 0.5) * 0.145;
	float opacity = shadow + warmth + flashlight_tint;
	vec3 tint = (night * shadow + tungsten * warmth + vec3(0.84, 0.87, 0.80) * flashlight_tint)
		/ max(opacity, 0.001);
	COLOR = vec4(tint, opacity);
}
