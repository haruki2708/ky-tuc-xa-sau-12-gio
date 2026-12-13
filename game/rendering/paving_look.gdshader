shader_type spatial;
// A thin, broken film on top of the original paving. The near court of
// building A shares the mesh but lies entirely below z=55.
render_mode depth_draw_never;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform bool far_courts = false;
uniform float look_wetness = 0.6;
varying vec3 pos;
varying float up;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = (MODEL_NORMAL_MATRIX * NORMAL).y;
	VERTEX += NORMAL * 0.0004;
}

void fragment() {
	float pool = texture(noise, pos.xz * 0.11).r * 0.6 + texture(noise, pos.xz * 0.37).g * 0.4;
	float damp = smoothstep(0.28, 0.66, pool);
	float coverage = step(0.8, up) * (far_courts ? step(80.0, pos.z) : 1.0);
	ALBEDO = vec3(0.038, 0.034, 0.029);
	ROUGHNESS = mix(0.32, 0.15, damp);
	SPECULAR = 0.58;
	ALPHA = coverage * look_wetness * (0.32 + 0.68 * damp);
}
