shader_type spatial;
// Only the red body of the eastern kiosk, cell (6,3) of W7Palette.
// Rotate into its sheet-metal frame so seams turn at the actual corners.
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 local;
varying vec3 facing;

void vertex() {
	vec2 d = VERTEX.xz - vec2(219.4027, 16.9015);
	local = vec3(dot(d, vec2(0.977, -0.213)), VERTEX.y + 0.025, dot(d, vec2(0.213, 0.977)));
	facing = NORMAL;
	VERTEX += NORMAL * 0.001;
}

void fragment() {
	if (any(notEqual(floor(UV * 8.0), vec2(6.0, 3.0)))) {
		discard;
	}
	bool end = abs(facing.x) > 0.7;
	vec2 p = vec2(end ? local.z : local.x, local.y);
	float rim = min((end ? 1.0 : 1.5) - abs(p.x), min(p.y, 2.3 - p.y));
	float join = abs(fract(p.x + 0.5) - 0.5);
	float lip = 1.0 - smoothstep(0.0, 0.018, min(join, rim));
	vec4 fleck = texture(noise, p * 1.9);
	float run = texture(noise, p * vec2(1.4, 0.09)).g;
	float bottom = 1.0 - smoothstep(0.0, 0.42, p.y);
	float rust = smoothstep(0.69, 0.82, 0.48 * fleck.r + 0.24 * fleck.a + 0.28 * run + 0.18 * bottom + 0.24 * lip);
	vec3 red = vec3(0.26, 0.021, 0.015) * (0.53 + 0.57 * run + 0.38 * fleck.g);
	vec3 bare = mix(vec3(0.074, 0.028, 0.011), vec3(0.45, 0.23, 0.09), fleck.r);
	ALBEDO = mix(red, bare, rust) * (1.0 - 0.63 * lip);
	ROUGHNESS = mix(0.31 + 0.16 * fleck.g, 0.84, rust);
	METALLIC = 0.18;
	NORMAL_MAP = texture(relief, p * 0.64).rgb;
	NORMAL_MAP_DEPTH = 0.42 + rust * 0.55;
}
