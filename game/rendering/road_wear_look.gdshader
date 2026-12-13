shader_type spatial;
// The existing shell pass supplies the aggregate and wet reflections.
// This pass deposits fresh tar, ragged seams and fissures in world metres.
render_mode depth_draw_never;
uniform sampler2D wear : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stripe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool paint = false;
varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	if (!paint) {
		VERTEX.y += 0.0005;
	}
}

void fragment() {
	vec2 uv = ground * 0.07143;
	vec3 marks = texture(wear, uv + vec2(0.14, 0.41)).rgb;
	float grain = texture(wear, ground * 0.48).b;
	if (paint) {
		vec4 old = texture(stripe, UV);
		float flake = smoothstep(0.27, 0.52, 0.54 * marks.b + 0.46 * grain);
		ALPHA = old.a * flake * (1.0 - marks.r) * (1.0 - marks.g);
		ALBEDO = old.rgb * mix(vec3(0.24, 0.22, 0.17), vec3(0.61, 0.56, 0.46), grain);
		ROUGHNESS = 0.57;
	} else {
		float seam = 1.0 - smoothstep(0.0, 0.032, abs(marks.g - 0.38));
		float crack = max(seam, marks.r * (1.0 - marks.g));
		float tar = smoothstep(0.31, 0.51, marks.g);
		ALBEDO = mix(vec3(0.044, 0.043, 0.042) * (0.4 + grain), vec3(0.006), crack);
		ROUGHNESS = mix(0.32 + 0.18 * grain, 0.92, crack);
		ALPHA = max(0.75 * tar, 0.97 * crack);
	}
}
