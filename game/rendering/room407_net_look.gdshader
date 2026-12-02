shader_type spatial;
// T-274 (R1): the mosquito nets in the look of the reference pictures (scenes/levels/room407/room407_look.gd),
// used only while MapLook is on. The glTF material is one even weave on flat panels, which reads as frosted
// glass. Tulle is nearly clear face-on, white where it gathers and where it is seen edge-on: vertical folds
// (a little real displacement, the rest shading and density) and denser at grazing angles.
render_mode blend_mix, cull_disabled, depth_draw_never, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D weave : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(0.84, 0.85, 0.84);
uniform float base_alpha = 0.15;
uniform float fold_alpha = 0.07;
uniform float fold_depth = 0.012;
uniform float fold_shade = 0.9;
uniform float weave_scale = 1.0;

varying vec3 model_pos;
varying vec3 model_normal;
varying vec3 fold_tangent;

// Along-the-cloth coordinate on a side panel (x or z, whichever the panel runs along) and how much of a side it is.
vec3 cloth(vec3 pos, vec3 normal) {
	vec3 an = abs(normal);
	float along_x = step(an.x, an.z);
	return vec3(mix(pos.z, pos.x, along_x), along_x, 1.0 - smoothstep(0.45, 0.85, an.y));
}

// The folds hang straight but not evenly spaced: their phase drifts along the cloth and a little with height.
float wobble(float s, float y) {
	return sin(s * 3.1 + y * 0.9) * 1.6 + sin(s * 7.3 - y * 0.5) * 0.9;
}

// x: fold height -1..1, y: its slope along the cloth.
vec2 folds(float s, float y) {
	float w = wobble(s, y);
	float a = s * 27.0 + w;
	float b = s * 61.0 + w * 1.6 + 1.7;
	return vec2(sin(a) * 0.65 + sin(b) * 0.35, cos(a) * 0.65 + cos(b) * 0.8);
}

void vertex() {
	model_pos = VERTEX;
	model_normal = NORMAL;
	vec3 c = cloth(VERTEX, NORMAL);
	fold_tangent = (MODELVIEW_MATRIX * vec4(mix(vec3(0.0, 0.0, 1.0), vec3(1.0, 0.0, 0.0), c.y), 0.0)).xyz;
	VERTEX += NORMAL * sin(c.x * 27.0 + wobble(c.x, VERTEX.y)) * fold_depth * c.z;
}

void fragment() {
	vec3 c = cloth(model_pos, normalize(model_normal));
	vec2 f = folds(c.x, model_pos.y) * c.z;
	vec3 n = normalize(NORMAL + normalize(fold_tangent) * f.y * fold_shade * 0.5);
	float facing = abs(dot(n, VIEW));
	// Seen edge-on a layer of net covers more of what is behind it.
	float thickness = 1.0 / max(facing, 0.4);
	float gathered = smoothstep(0.25, 1.0, abs(f.y) * 0.75);
	float thread = texture(weave, UV * weave_scale).a / 0.145;
	float density = (base_alpha + fold_alpha * gathered) * thickness * mix(1.0, thread, 0.55);
	ALBEDO = tint * (0.86 + 0.14 * f.x);
	ALPHA = clamp(density, 0.0, 0.5);
	NORMAL = n;
	ROUGHNESS = 1.0;
	BACKLIGHT = vec3(0.3);
}
