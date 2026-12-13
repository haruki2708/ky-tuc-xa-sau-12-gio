shader_type spatial;
// Brushed steel under the short R6 tubes. Preserve the baked occlusion
// and break up the long highlight across the counter's front panels.
uniform sampler2D steel : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap_anisotropic;
uniform sampler2D noise : filter_linear_mipmap;
uniform vec3 look_tint : source_color = vec3(1.0);
uniform float look_roughness = 0.31;
varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = UV * 2.0;
	vec3 maps = texture(orm, uv).rgb;
	float grain = texture(noise, vec2(pos.x + pos.z, pos.y * 14.0)).g;
	ALBEDO = texture(steel, uv).rgb * look_tint * (0.81 + 0.36 * grain);
	AO = maps.r;
	ROUGHNESS = clamp(look_roughness + 0.18 * (maps.g - 0.5) + 0.16 * (grain - 0.5), 0.18, 0.53);
	METALLIC = 0.24;
	SPECULAR = 0.63;
}
