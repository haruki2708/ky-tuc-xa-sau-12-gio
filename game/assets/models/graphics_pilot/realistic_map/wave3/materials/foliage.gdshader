shader_type spatial;
// T-259: leaf, flower and grass cards. Alpha scissor (no blending), both sides lit with the crown's soft normals.
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.42;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.6;
uniform float specular_value : hint_range(0.0, 1.0) = 0.35;
uniform float translucency : hint_range(0.0, 1.0) = 0.25;
// T-275 (R4): the look of the reference pictures (rendering/map_look.gd), 0 unless that look is on. Their leaves
// are a paler, drier olive than the drawn atlases; a material may also bring an atlas drawn for that look.
global uniform float look_age;
uniform sampler2D look_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool has_look_tex = false;

void fragment() {
	vec4 texel = texture(albedo_tex, UV);
	if (look_age > 0.0) {
		if (has_look_tex) {
			texel = texture(look_albedo_tex, UV);
		}
		// Greens only: flowers keep their colour.
		float leafy = smoothstep(0.0, 0.08, texel.g - texel.r) * look_age;
		vec3 pale = mix(texel.rgb, vec3(dot(texel.rgb, vec3(0.299, 0.587, 0.114))), 0.4) * vec3(1.05, 1.02, 0.78);
		texel.rgb = mix(texel.rgb, pale, leafy);
	}
	ALBEDO = texel.rgb * tint;
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
	BACKLIGHT = texel.rgb * tint * translucency;
	// Godot turns the normal round on the back of a two-sided card; foliage keeps the crown's normal on both sides.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
