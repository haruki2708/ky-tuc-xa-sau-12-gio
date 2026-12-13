shader_type spatial;
// Only mounted as a second pass on the painted wall itself. Outlets,
// signs, the stair crack and the objects in front never receive it.
render_mode depth_draw_never, cull_back;

uniform sampler2D loss : filter_linear_mipmap, repeat_enable;
uniform bool dust = false;
varying vec3 position;

void vertex() {
	position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * 0.0006;
}

void fragment() {
	if (dust) {
		float powder = texture(loss, UV * vec2(1.4, 0.4)).b;
		float fade = smoothstep(0.0, 0.1, min(UV.x, 1.0 - UV.x));
		ALPHA = fade * smoothstep(0.0, 0.41, powder - UV.y * 0.78) * 0.67;
		ALBEDO = vec3(0.49, 0.417, 0.31);
	} else {
		vec2 plane = vec2(position.x + position.z, position.y);
		vec3 patch = texture(loss, plane / vec2(6.6, 5.7)).rgb;
		float grit = texture(loss, plane * 0.97).g;
		float edge = patch.r + (grit - 0.5) * 0.091;
		float lip = smoothstep(0.655, 0.68, edge);
		float mortar = smoothstep(0.682, 0.70, edge);
		vec3 chalk = mix(vec3(0.34, 0.27, 0.19), vec3(0.055, 0.046, 0.036), lip);
		vec3 sand = mix(vec3(0.12, 0.099, 0.078), vec3(0.32, 0.282, 0.24), patch.b);
		ALBEDO = mix(chalk, sand, mortar) * (0.38 + 0.7 * patch.g + 0.36 * grit);
		ALPHA = smoothstep(0.62, 0.655, edge);
	}
	ROUGHNESS = 0.94;
}
