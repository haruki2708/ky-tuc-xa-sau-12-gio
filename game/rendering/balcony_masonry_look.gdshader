shader_type spatial;
// T-222 backdrop only. Bake a cool sky term into the concrete and render,
// with a deep shadow in each bay behind the parapet. Never applied to glass.
render_mode unshaded, fog_disabled;

uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D plaster : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool slab = false;
varying vec3 pos;
varying vec3 facing;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	// build_outside.py: the opposite parapet is at z -30.55, floor pitch 3.2 m.
	float inset = abs(pos.z + 30.55) < 5.0 ? -pos.z - 30.55 : pos.z + 8.55;
	float sky = mix(1.0, 0.68, smoothstep(0.0, 1.45, inset));
	float y = fract((pos.y + 0.2) / 3.2);
	float shade = 1.0 - 0.51 * smoothstep(0.74, 1.0, y);
	vec2 wall = vec2(pos.x + pos.z, pos.y);
	float streaks = texture(noise, wall * vec2(0.39, 0.044)).g;
	float wear = texture(noise, wall * 0.18).r;
	float runoff = smoothstep(0.47, 0.76, streaks * 0.72 + wear * 0.28);
	float plaster_luma = dot(texture(plaster, UV).rgb, vec3(0.4, 0.47, 0.13));
	float value = slab ? 0.012 : 0.048 * plaster_luma;
	value *= (1.0 - 0.70 * runoff) * (0.68 + wear * 0.66) * sky * shade;
	value *= 0.58 + 0.42 * abs(facing.z) + 0.88 * max(facing.y, 0.0);
	ALBEDO = vec3(0.79, 0.86, 1.0) * value;
}
