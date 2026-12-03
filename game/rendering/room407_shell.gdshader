shader_type spatial;
// T-222 shell of room 407: a tiled CC0 scan on UV (metric) aged by a mask atlas on UV2 that was painted for
// this exact room (art_source/graphics_upgrade/room407_shell/make_shell_masks.py).
//   kind 0 (paint on plaster: walls, ceiling, exterior)  mask R paint loss, G grime, B water stain, A mould
//   kind 1 (glazed tiles: floors, skirting)              mask R grout dirt, G grime, B wet,          A wear
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform int kind = 0;
uniform sampler2D base_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D base_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D base_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 base_tint : source_color = vec3(1.0);
uniform float normal_strength = 0.8;
// What shows where the paint is gone (kind 0), on UV * layer_scale.
uniform sampler2D layer_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float layer_scale = 1.0;
uniform sampler2D mask : hint_default_black, filter_linear, repeat_disable;
// R fine, G medium, B large, A cells; tiles every metre or so on UV.
uniform sampler2D noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 grime_color : source_color = vec3(0.55, 0.47, 0.36);
uniform vec3 stain_color : source_color = vec3(0.78, 0.62, 0.36);
uniform vec3 mould_color : source_color = vec3(0.09, 0.10, 0.08);
uniform float grime_strength = 1.0;
uniform float stain_strength = 1.0;
uniform float mould_strength = 1.0;
uniform float peel_strength = 1.0;
uniform float wet_strength = 1.0;
uniform float wear_strength = 1.0;
uniform float grout_strength = 1.0;
// Review aid: 0..3 shows that mask channel as the albedo.
uniform int debug_channel = -1;
// T-273 (R0): the look of the reference pictures, set map-wide by rendering/map_look.gd. Both are 0
// (surface as built) unless that look is on. They read the same noise in world space, so they need no mask.
global uniform float look_age;
global uniform float look_wet;
// T-275 (R4): how much lighter (or, below 0, darker) this material is in the pictures than its scan (asphalt: grey,
// not black). T-276 (R5): on every face of the material, not only the ones that hold water.
uniform float look_lift = 0.0;
// T-275 (R4): 1 on walls that stand in the weather. The pictures have them faded in patches, with dark run-off
// down from ledges and a dirty foot where rain splashes up from the ground (campus ground level, y = -9.9).
uniform float look_weather = 0.0;
// T-278 (R3): the paint of this material in the pictures, as a tint over its own (the dados of building B are a
// deep bottle green there, the scenes have a pale sage). White: no change.
uniform vec3 look_tint : source_color = vec3(1.0);
// T-278 (R3): paint knocked and flaked off in chips, in patches (kind 0), over what the mask already peels: the
// bare plaster under it shows in look_bare. 0: none.
uniform float look_chips = 0.0;
uniform vec3 look_bare : source_color = vec3(0.80, 0.77, 0.69);
// T-278 (R3): how much less of look_wet this floor takes (0: all of it, glazed tiles; near 1: a dry floor).
// Polished concrete and terrazzo have a broad soft sheen in the pictures, not the mirror of a wet tile.
uniform float look_dry = 0.0;
varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 m = texture(mask, UV2);
	vec4 nf = texture(noise, UV * 2.3);
	vec3 albedo = texture(base_albedo, UV).rgb * base_tint;
	albedo = mix(albedo, albedo * look_tint, look_age);
	vec3 arm = texture(base_arm, UV).rgb;
	vec3 nrm = texture(base_normal, UV).rgb;
	float rough = arm.g;
	float ao = arm.r;
	float grime = clamp(m.g * grime_strength * (0.7 + 0.6 * nf.g), 0.0, 1.0);

	if (kind == 0) {
		// Paint loss: the painted edge follows the scan's own flakes and a little noise, with a dirty rim.
		vec2 luv = UV * layer_scale;
		vec2 nuv = UV * 0.41 + vec2(0.31, 0.77);
		// Most of the room keeps its paint and has no stain or mould (D-132): the layer and the coarse
		// noise are read only where they show, with gradients taken here so their mip level is unchanged.
		vec2 luv_dx = dFdx(luv);
		vec2 luv_dy = dFdy(luv);
		vec2 nuv_dx = dFdx(nuv);
		vec2 nuv_dy = dFdy(nuv);
		float edge = m.r * peel_strength + (nf.r - 0.5) * 0.3 + (nf.a - 0.5) * 0.3;
		vec3 bare_tint = base_tint;
		if (look_chips * look_age > 0.0) {
			vec2 chip_uv = vec2(world_position.x + world_position.z, world_position.y);
			float patches = smoothstep(0.42, 0.74, texture(noise, chip_uv * 0.17).r);
			float flakes = texture(noise, chip_uv * 0.71).a * 0.6 + texture(noise, chip_uv * 2.7).g * 0.4;
			edge = max(edge, (0.12 + 0.06 * patches + 0.55 * flakes * (0.72 + 0.28 * patches)) * look_chips * look_age);
			bare_tint = mix(base_tint, look_bare, look_age);
		}
		float peel = smoothstep(0.42, 0.5, edge);
		float rim = smoothstep(0.3, 0.42, edge) * (1.0 - peel);
		if (peel > 0.0) {
			albedo = mix(albedo, textureGrad(layer_albedo, luv, luv_dx, luv_dy).rgb * bare_tint, peel);
			nrm = mix(nrm, textureGrad(layer_normal, luv, luv_dx, luv_dy).rgb, peel);
			vec3 larm = textureGrad(layer_arm, luv, luv_dx, luv_dy).rgb;
			rough = mix(rough, larm.g, peel);
			ao = mix(ao, larm.r, peel);
		}
		albedo *= 1.0 - 0.3 * rim;
		albedo = mix(albedo, albedo * grime_color, grime);
		rough = min(rough + 0.12 * grime, 1.0);
		if (m.b > 0.0 || m.a >= 0.02) {
			vec4 nc = textureGrad(noise, nuv, nuv_dx, nuv_dy);
			// Water: yellow-brown, tide lines drawn into the mask darker than the body.
			float stain = clamp(m.b * stain_strength * (0.85 + 0.3 * nc.r), 0.0, 1.0);
			albedo = mix(albedo, albedo * stain_color, stain);
			albedo *= 1.0 - 0.18 * smoothstep(0.75, 1.0, m.b) * stain_strength;
			// Mould: speckles that thicken into patches.
			float spores = nf.r * 0.55 + nf.a * 0.25 + nc.g * 0.2;
			float mould = smoothstep(1.0 - m.a * mould_strength, 1.12 - m.a * mould_strength, spores) * step(0.02, m.a);
			albedo = mix(albedo, mould_color, mould * 0.85);
			rough = mix(rough, 0.95, mould);
		}
	} else {
		// Grout lines are the dark creases of the scan's AO.
		float grout = smoothstep(0.985, 0.82, ao);
		albedo *= 1.0 - 0.55 * grout * m.r * grout_strength - 0.06 * m.r * grout_strength;
		albedo = mix(albedo, albedo * grime_color, grime);
		rough = min(rough + 0.1 * grime, 1.0);
		float wear = m.a * wear_strength;
		rough = mix(rough, rough * 0.55, wear);
		albedo = mix(albedo, mix(albedo, vec3(dot(albedo, vec3(0.333))), 0.25) * 1.06, wear * 0.6);
		float wet = clamp(m.b * wet_strength, 0.0, 1.0);
		albedo *= 1.0 - 0.5 * wet;
		rough = mix(rough, 0.04, wet);
		nrm = mix(nrm, vec3(0.5, 0.5, 1.0), wet * 0.7);
	}
	if (look_age > 0.0 && kind == 0 && world_normal.y <= 0.5) {
		// Along the wall (one of x, z is constant on an axis-aligned wall) and up it; ceilings use the plan.
		float along = world_position.x + world_position.z;
		bool flat_face = abs(world_normal.y) > 0.5;
		vec2 blotch_uv = flat_face ? world_position.xz * 0.23 : vec2(along, world_position.y) * 0.27;
		vec2 streak_uv = flat_face ? world_position.xz * 0.61 : vec2(along * 0.83, world_position.y * 0.055);
		vec2 gate_uv = flat_face ? world_position.zx * 0.09 : vec2(along * 0.11, world_position.y * 0.19);
		float blotch = smoothstep(0.46, 0.8, texture(noise, blotch_uv).a * 0.6 + texture(noise, blotch_uv * 3.3).r * 0.4);
		float streak = smoothstep(0.5, 0.78, texture(noise, streak_uv).r) * smoothstep(0.35, 0.7, texture(noise, gate_uv).g);
		// Ceilings take the damp from the slab above: darker, with mould where the blotches are densest.
		float overhead = step(world_normal.y, -0.5);
		albedo *= 1.0 - 0.35 * overhead * look_age;
		albedo = mix(albedo, albedo * grime_color, blotch * (0.32 + 0.5 * overhead) * look_age);
		albedo = mix(albedo, albedo * stain_color * 0.78, streak * 0.8 * look_age);
		albedo = mix(albedo, mould_color, overhead * smoothstep(0.7, 0.95, texture(noise, blotch_uv * 1.9).r * blotch) * 0.6 * look_age);
		rough = min(rough + 0.1 * (blotch + streak) * look_age, 1.0);
		float weather = look_weather * look_age * (flat_face ? 0.0 : 1.0);
		if (weather > 0.0) {
			float fade = smoothstep(0.3, 0.65, texture(noise, vec2(along, world_position.y) * 0.047).a);
			albedo = mix(albedo, mix(vec3(dot(albedo, vec3(0.299, 0.587, 0.114))), albedo, 0.45) * 1.1, fade * 0.75 * weather);
			float run = smoothstep(0.47, 0.72, texture(noise, vec2(along * 0.93, world_position.y * 0.043)).g)
					* smoothstep(0.38, 0.7, texture(noise, vec2(along * 0.071, world_position.y * 0.13)).r);
			albedo = mix(albedo, albedo * vec3(0.3, 0.29, 0.27), run * 0.75 * weather);
			float foot = smoothstep(1.3, 0.0, world_position.y + 9.9) * (0.6 + 0.4 * texture(noise, vec2(along * 0.37, 0.5)).a);
			albedo = mix(albedo, albedo * vec3(0.42, 0.41, 0.36), foot * 0.8 * weather);
			rough = min(rough + 0.15 * run * weather, 1.0);
		}
	}
	if (look_wet > 0.0 && world_normal.y > 0.5) {
		// Damp, foot-polished floor: glossy everywhere, with pooled patches that are darker and flat.
		float pool = texture(noise, world_position.xz * 0.11).r * 0.6 + texture(noise, world_position.xz * 0.37).g * 0.4;
		// A coarse surface (asphalt, pavers) holds less standing water than glazed tiles.
		float damp = smoothstep(0.3, 0.62, pool) * smoothstep(1.0, 0.55, rough);
		rough = mix(rough, mix(max(rough * 0.5, 0.22), 0.16, damp), look_wet * (1.0 - look_dry));
		albedo = mix(albedo, vec3(dot(albedo, vec3(0.299, 0.587, 0.114))), 0.35 * look_wet);
		albedo *= 1.0 - 0.12 * damp * look_wet;
		nrm = mix(nrm, vec3(0.5, 0.5, 1.0), damp * 0.65 * look_wet * (1.0 - look_dry));
	}
	albedo *= 1.0 + look_lift * max(look_age, look_wet);
	if (debug_channel >= 0) {
		albedo = vec3(m[debug_channel]);
	}
	ALBEDO = albedo;
	ROUGHNESS = clamp(rough, 0.03, 1.0);
	AO = ao;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = normal_strength;
}
