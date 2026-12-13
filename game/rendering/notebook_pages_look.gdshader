shader_type spatial;
// Blank ruled paper. No printed words or mission cues.
void fragment() {
	float margin = 1.0 - smoothstep(0.003, 0.009, abs(UV.x - 0.13));
	float ruled = 1.0 - smoothstep(0.01, 0.075, abs(fract(UV.y * 23.0) - 0.5));
	ruled *= step(0.10, UV.y) * (1.0 - smoothstep(0.04, 0.17, fwidth(UV.y) * 23.0));
	float fold = smoothstep(0.0, 0.015, abs(UV.y - 0.5));
	ALBEDO = COLOR.rgb * (0.73 + 0.27 * fold) * (1.0 - vec3(0.34, 0.24, 0.12) * ruled - vec3(0.06, 0.36, 0.33) * margin);
	ROUGHNESS = 0.94;
}
