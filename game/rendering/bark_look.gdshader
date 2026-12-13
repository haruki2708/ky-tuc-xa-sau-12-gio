shader_type spatial;
// W7Bark only. Retain the original UV scale and normal detail on the trunks.
uniform sampler2D bark : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color;
varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = UV * 2.5;
	vec3 color = texture(bark, uv).rgb * tint;
	vec2 p = vec2(pos.x + pos.z, pos.y);
	vec4 coarse = texture(noise, p * vec2(0.45, 0.18));
	vec4 fine = texture(noise, p * 2.3);
	float base = 1.0 - smoothstep(-9.9, -6.6, pos.y);
	float moss = smoothstep(0.54, 0.75, coarse.g * 0.65 + fine.r * 0.35 + base * 0.13);
	float lichen = smoothstep(0.64, 0.72, fine.a * 0.45 + fine.g * 0.26 + coarse.r * 0.29);
	color = mix(color, vec3(0.082, 0.108, 0.032) * (0.4 + fine.r), moss * 0.82);
	ALBEDO = mix(color, vec3(0.30, 0.32, 0.215) * (0.54 + fine.g), lichen * 0.79);
	NORMAL_MAP = texture(relief, uv).rgb;
	NORMAL_MAP_DEPTH = 0.7;
	ROUGHNESS = 0.75 + 0.18 * lichen;
}
