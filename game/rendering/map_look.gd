class_name MapLook
extends Node
## T-273 (R0 of docs/design/MAP_REALISM_PLAN.md, D-200): the look of the 208 reference pictures the owner
## approved, laid over the scenes as the ten waves built them. One node per chapter scene (chapter1_main.gd
## adds it). It changes light and surface response only: night ambient, contact shadow, glow, warm lamps, a
## soft torch, and, through two shader globals, age on painted plaster and damp gloss on tiled floors
## (rendering/room407_shell.gdshader). Geometry, collision and every story state stay as they are.
## Off until the owner approves it in game: `-- --look=1` turns it on, `--look-ssr=1` adds screen reflections.

const ARG := "--look="
const SSR_ARG := "--look-ssr="
## Shader globals at full look (0 when off).
const AGE := 1.0
const WET := 1.0
## The night as the pictures have it. "indoor" is chapters 1-2 (floor 4 alone), "campus" chapters 3-4: the
## pictures keep the grounds about as bright as they were (walls readable from afar) and darken the rooms.
const WORLDS := {
	"indoor": {"background_color": Color(0.004, 0.006, 0.010), "ambient_light_color": Color(0.36, 0.42, 0.56),
		"ambient_light_energy": 0.10, "fog_light_color": Color(0.020, 0.028, 0.036), "adjustment_saturation": 0.86},
	"campus": {"background_color": Color(0.006, 0.008, 0.014), "ambient_light_color": Color(0.40, 0.44, 0.52),
		"ambient_light_energy": 0.78, "fog_light_color": Color(0.016, 0.020, 0.030), "adjustment_saturation": 1.0,
		"tonemap_exposure": 1.2},
}
const SCREEN := {"ssao_enabled": true, "ssao_radius": 1.2, "ssao_intensity": 2.2, "ssao_power": 1.6,
	"ssao_detail": 0.5, "ssao_light_affect": 0.25, "glow_enabled": true, "glow_intensity": 0.12,
	"glow_bloom": 0.02, "glow_hdr_threshold": 1.1, "glow_blend_mode": Environment.GLOW_BLEND_MODE_SCREEN,
	"tonemap_exposure": 1.05, "tonemap_white": 4.0, "adjustment_enabled": true, "adjustment_contrast": 1.1,
	"fog_sky_affect": 0.25}
const REFLECTIONS := {"ssr_enabled": true, "ssr_max_steps": 48, "ssr_fade_in": 0.15, "ssr_fade_out": 2.0,
	"ssr_depth_tolerance": 0.3}
## Lamps: tubes and bulbs turn from green-white to plain white and reach further.
## D-202 (owner chose fix A, T-273 FPS report): lamps that cast shadows keep their range and hard shadow. Their
## shadow maps were most of the cost (range x 1.6 put more in them, a soft shadow samples each point many times).
## To still light the corridor ends (the duty desk), they shine brighter and fade out later within that range.
const SHADOWED_ENERGY := 1.3
const SHADOWED_ATTENUATION := 0.7
## The duty desk lamp is one of them, and the east end of the corridor behind it went dark: one plain lamp there,
## in Floor4 space, short enough to stay out of room 407 (no shadow, so it costs about nothing).
const EAST_FILL := {"position": Vector3(42.3, 1.8, 1.8), "omni_range": 4.2, "light_energy": 1.0,
	"omni_attenuation": 1.2, "light_color": Color(1.0, 0.98, 0.94), "light_specular": 0.3}
const LAMP_TINT := Color(1.0, 0.98, 0.94)
const LAMP_TINT_WEIGHT := 0.85
const LAMP_ENERGY := 1.3
const LAMP_RANGE := 1.6
const LAMP_ATTENUATION := 1.2
const LAMP_SIZE := 0.12
## Glossy floors answer every lamp with a glare; at full strength the glare burns out.
const LAMP_SPECULAR := 0.3
## Coloured lights (the moon through a window, LEDs) keep their colour: saturation above this is left alone.
const LAMP_MAX_SATURATION := 0.34
## Chapter 3-4's shadowless "Dawn" sun: the pictures have it plain white on the walls, not blue. It still reaches into rooms
## (no shadow): each indoor wave has to deal with that for its own rooms.
const DAWN_ENERGY := 1.0
const DAWN_COLOR := Color(0.72, 0.72, 0.70)
## Its mirror-like glint on the damp paving reads as white glare over the whole yard: keep only a trace.
const DAWN_SPECULAR := 0.04
const SKY_SHADER := preload("res://rendering/night_sky.gdshader")
const SKY_NOISE := preload("res://assets/textures/graphics_pilot/room407_shell/noise.png")
## The phone torch: a bright core with a soft, wide edge (D-133 keeps it no brighter overall).
## T-275 (R4): outdoors the pictures have its pool reach the grass 8-12 m away.
## A slow fall-off and a longer range do that; the energy came down so that at room distances (about 3 m) it is
## as bright as before, and nearer than that it is dimmer (less burn-out on a wall at arm's length).
const TORCH := {"light_color": Color(1.0, 0.95, 0.86), "light_energy": 0.7, "spot_angle": 34.0,
	"spot_angle_attenuation": 2.4, "spot_attenuation": 0.25, "spot_range": 20.0}
## Room 407 blends the torch to its own values at the door (room407.gd ROOM_TORCH, D-133) but leaves the fall-off
## alone: inside it the torch keeps the fall-off the owner approved with R0, over the same 0.35 s.
const TORCH_ROOM407_ATTENUATION := 1.25
## D-207 (owner, 03/12/2026): TORCH is the outdoor torch of chapters 3-4. In the indoor world (chapters 1-2, all on
## floor 4) the phone torch keeps its own beam (D-133): its round pool on the walls is what the reference pictures
## show, and TORCH's wide, flat beam lost it. Only TORCH's warm colour is used there (as in the pictures, and as room
## 407 was approved with in R1). Room 407 still blends to TORCH_ROOM407_ATTENUATION inside.
const TORCH_BLEND_TIME := 0.35
## T-275 (R4): every street light post lights the road, the verge and the trees under it, as in the pictures
## (the scenes lit 6 of the 21 posts, orange). One plain lamp per post at its glass (lamp_steel.glb: 7.07 m up,
## 1.475 m out along the arm), no shadow, faded out with distance. The lights already in Props/Lights that sit
## on a post take the same colour and reach; the flickering ones keep their own energy (campus/flicker.gd).
const REST_REAL := preload("res://scenes/levels/campus/rest_real.gd")
const POST_GLASS := Vector3(0.0, 6.9, 1.475)
const POST_LIGHT := {"light_color": Color(1.0, 0.94, 0.82), "light_energy": 3.4, "omni_range": 22.0,
	"omni_attenuation": 1.0, "light_specular": 0.25, "shadow_enabled": false, "distance_fade_enabled": true,
	"distance_fade_begin": 75.0, "distance_fade_length": 25.0}
## An existing light this close (in plan) to a post is that post's light.
const POST_TAKEN := 4.0
## T-276 (R5): the six garden lamp posts. The scene has a dim flickering light in each globe (campus/flicker.gd,
## energy 0.35, range 5 m); the pictures have a steady pool under every post. One plain lamp at each globe; the
## flicker stays on top of it.
const GARDEN_LIGHT := {"light_color": Color(1.0, 0.93, 0.80), "light_energy": 3.4, "omni_range": 12.0,
	"omni_attenuation": 1.0, "light_specular": 0.25, "shadow_enabled": false, "distance_fade_enabled": true,
	"distance_fade_begin": 60.0, "distance_fade_length": 20.0}
## Chapters 1-2 see the garden and house A from floor 4 as a backdrop that only ambient light reached. With the
## night ambient it would be black: a moon that lights the backdrop alone (its own render layer) keeps it.
const BACKDROP_LAYER := 1 << 10
const MOON := {"light_color": Color(0.62, 0.68, 0.82), "light_energy": 0.55, "light_specular": 0.1,
	"rotation_degrees": Vector3(-32, 150, 0)}
## Room 407 keeps its own lighting (D-113, D-133) until its wave (R1); the ending ward keeps its own until R8 (its
## environment is built late and has none of this look, so brighter lamps would burn it out).
const KEEP_UNDER: Array[StringName] = [&"Room407", &"HospitalRoom"]
## D-104: only lamps whose light reaches into room 407 cast shadows to keep it out. A longer reach must stop at the
## room, or light from an unshadowed lamp would come through its walls.
const ROOM407_INSIDE := AABB(Vector3(0.1, -0.5, -6.95), Vector3(7.8, 4.0, 6.95))
const ROOM407_MARGIN := 0.05
## T-277 (R2): rooms 401-406 and 408 in Floor4 space (data/floor4_rooms/rooms.json), so unshadowed corridor and
## washroom lamps do not expand their reach into any floor-4 room. Room 407 keeps ROOM407_INSIDE unchanged.
const FLOOR4_ROOM_BOXES: Array[AABB] = [
	AABB(Vector3(6.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(10.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(14.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(18.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(22.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(26.1, -0.5, -6.925), Vector3(3.8, 4.0, 6.825)),
	AABB(Vector3(38.1, -0.5, -6.925), Vector3(5.74, 4.0, 6.825)),
]

## T-278 (R3): the insides of the campus buildings at night (chapters 3-4). The campus world is lit for the outdoors
## (WORLDS.campus: ambient 0.78, and Dawn, a directional light with no shadow), so indoors every wall was evenly bright
## and the torch's pool was lost; the pictures have the insides dark between their lamps. While the camera is inside
## one of INTERIORS (world space; the campus sits at the origin) the ambient light and Dawn go down to these, and the
## torch goes back to the phone's own beam (D-207), blended over INTERIOR_BLEND_TIME at the doors. Looking out from
## inside, the grounds are then lit by their lamps only, as in the pictures.
## Building B: stairs at both ends (x -5..49), ground floor y -9.9 to floor 4's ceiling, rooms' back wall z -7 to the
## galleries' rail z 3.4.
## T-279 (R6): the canteen (campus/canteen.tscn): the hall (walls x 170 and 210, front z 20, back z 44, roof y -5.3),
## then the kitchen (x 186-198) and the store (x 198-210) behind it to z 52. Two boxes: the strip behind the hall's
## west part (x 170-186, z 44-52) is outdoors.
const INTERIORS: Array[AABB] = [
	AABB(Vector3(-5.2, -10.2, -7.1), Vector3(54.4, 13.6, 10.5)),
	AABB(Vector3(169.8, -10.2, 19.8), Vector3(40.4, 5.0, 24.4)),
	AABB(Vector3(185.8, -10.2, 44.0), Vector3(24.4, 5.0, 8.2)),
	# T-280 (R7): the library (library/library.tscn at (45, -9.9, 195)): walls x 0-40, z 0-30, roof 9.95 in its space.
	AABB(Vector3(44.8, -10.1, 194.8), Vector3(40.4, 10.3, 30.4)),
]
const INTERIOR_AMBIENT := 0.26
const INTERIOR_DAWN := 0.12
const INTERIOR_BLEND_TIME := 0.6
## A camera that moved this far in one frame was placed, not walked (captures, cutscenes): no blend.
const CAMERA_JUMP := 3.0
## The torch's properties that TORCH replaces outdoors; indoors they are the torch's own (kept in its meta).
const TORCH_BEAM: Array[String] = ["light_energy", "spot_angle", "spot_angle_attenuation", "spot_attenuation", "spot_range"]

static var enabled := false
static var ssr := false
static var _args_read := false
## Room 407 inside, in world space, while a scene with it is up (empty size: none).
static var _room407 := AABB()
## D-207: the scene is the indoor world (chapters 1-2): the torch is not retuned.
static var _indoor := false
## T-277 (R2): every room box on floor 4 (407 and 401-406, 408) in world space for tune_light's reach clamp.
static var _room_boxes: Array[AABB] = []
var _torch_room_weight := 0.0
var _interior_weight := 0.0
var _camera_was := Vector3.INF
var _dawns: Array[DirectionalLight3D] = []


## Whether the look is on. Parts of a scene that are built before this node is ready ask here (rest_real.gd picks
## the tree models when the campus loads).
static func is_on() -> bool:
	if not _args_read:
		_args_read = true
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with(ARG):
				enabled = arg.trim_prefix(ARG).to_int() != 0
			elif arg.begins_with(SSR_ARG):
				ssr = arg.trim_prefix(SSR_ARG).to_int() != 0
	return enabled


func _ready() -> void:
	is_on()
	RenderingServer.global_shader_parameter_set(&"look_age", AGE if enabled else 0.0)
	RenderingServer.global_shader_parameter_set(&"look_wet", WET if enabled else 0.0)
	set_process(enabled)
	if not enabled:
		return
	var scene := get_parent()
	var world_name := "campus" if scene.has_node("Campus") else "indoor"
	_indoor = world_name == "indoor"
	var floor4 := scene.get_node_or_null("Floor4") as Node3D
	var room := scene.get_node_or_null("Floor4/Room407") as Node3D
	_room407 = room.global_transform * ROOM407_INSIDE if room != null else AABB()
	_room_boxes.clear()
	if _room407.has_volume():
		_room_boxes.append(_room407)
	if floor4 != null:
		for box: AABB in FLOOR4_ROOM_BOXES:
			_room_boxes.append(floor4.global_transform * box)
	# T-274 (R1): chapter 4's room is messier (room407_look.gd; loaded here because that script preloads this one).
	if room != null and scene.has_node("Chapter4Director"):
		(load("res://scenes/levels/room407/room407_look.gd") as GDScript).call("ch4_mess", room)
	for world: WorldEnvironment in scene.find_children("*", "WorldEnvironment", true, false):
		_world(world, world_name)
	for light: Light3D in scene.find_children("*", "Light3D", true, false):
		tune_light(light)
		if light is DirectionalLight3D and not _indoor:
			light.set_meta(&"map_look_energy", light.light_energy)
			_dawns.append(light as DirectionalLight3D)
	if world_name == "indoor":
		_moon(scene)
	else:
		_street_lights(scene)
		_garden_lights(scene)
		# T-278 (R3): building B (building_b_look.gd).
		var building_b := scene.get_node_or_null("Campus/BuildingB") as Node3D
		if building_b != null:
			(load("res://scenes/levels/campus/building_b_look.gd") as GDScript).call("apply", building_b)
		# T-279 (R6): the canteen's lamps (canteen_look.gd).
		var canteen := scene.get_node_or_null("Campus/Canteen") as Node3D
		if canteen != null:
			(load("res://scenes/levels/campus/canteen_look.gd") as GDScript).call("apply", canteen)
	if floor4 != null:
		var fill := OmniLight3D.new()
		fill.name = "MapLookEastFill"
		fill.set_meta(&"map_look", true)
		for property: String in EAST_FILL:
			fill.set(property, EAST_FILL[property])
		floor4.add_child(fill)
	get_tree().node_added.connect(_on_node_added)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var at := camera.global_position
	var jumped := _camera_was == Vector3.INF or at.distance_to(_camera_was) > CAMERA_JUMP
	_camera_was = at
	var in_room := _room407.has_volume() and _room407.has_point(at)
	_torch_room_weight = move_toward(_torch_room_weight, 1.0 if in_room else 0.0, delta / TORCH_BLEND_TIME)
	var in_building := false
	if not _indoor:
		for box: AABB in INTERIORS:
			in_building = in_building or box.has_point(at)
	# Room 407 has its own night (T-274, approved as it is with Dawn and the outdoor torch): not an interior here.
	var goal := 1.0 if in_building and not in_room else 0.0
	_interior_weight = goal if jumped else move_toward(_interior_weight, goal, delta / INTERIOR_BLEND_TIME)
	if not _indoor:
		_light_interior()
	var torch := camera.find_child("Flashlight", true, false) as SpotLight3D
	if torch == null:
		return
	if not torch.has_meta(&"map_look_beam"):
		# tune_light keeps the torch's own beam before TORCH replaces it; a torch it never saw is as it is.
		var own := {}
		for property: String in TORCH_BEAM:
			own[property] = torch.get(property)
		torch.set_meta(&"map_look_beam", own)
	var beam: Dictionary = torch.get_meta(&"map_look_beam")
	# Outside room 407: the phone's own beam indoors (chapters 1-2, and inside INTERIORS), TORCH in the open.
	var own_weight := 1.0 if _indoor else _interior_weight
	var outside := {}
	for property: String in TORCH_BEAM:
		outside[property] = lerpf(float(TORCH[property]), float(beam[property]), own_weight)
	# room407.gd blends some of these to its ROOM_TORCH from the values it keeps in this meta (the torch's values
	# when it first saw it): keep them current, and write the torch itself only while the room is not blending it.
	if not _indoor:
		if torch.has_meta(&"outside_lighting"):
			var kept: Dictionary = torch.get_meta(&"outside_lighting")
			for property: String in TORCH_BEAM:
				if kept.has(property):
					kept[property] = outside[property]
		if _torch_room_weight == 0.0:
			for property: String in TORCH_BEAM:
				torch.set(property, outside[property])
	torch.spot_attenuation = lerpf(float(outside.spot_attenuation), TORCH_ROOM407_ATTENUATION, _torch_room_weight)


## The campus world's ambient light and Dawn for _interior_weight (see INTERIORS).
func _light_interior() -> void:
	var world := get_viewport().find_world_3d()
	var environment := world.environment if world != null else null
	if environment != null:
		var ambient := lerpf(float(WORLDS.campus.ambient_light_energy), INTERIOR_AMBIENT, _interior_weight)
		# Room 407 blends the environment to its own from the values it keeps here (room407.gd _blend).
		if environment.has_meta(&"outside_lighting"):
			var kept: Dictionary = environment.get_meta(&"outside_lighting")
			if kept.has("ambient_light_energy"):
				kept["ambient_light_energy"] = ambient
		if _torch_room_weight == 0.0:
			environment.ambient_light_energy = ambient
	for dawn: DirectionalLight3D in _dawns:
		if is_instance_valid(dawn):
			dawn.light_energy = float(dawn.get_meta(&"map_look_energy")) * lerpf(1.0, INTERIOR_DAWN, _interior_weight)


func _exit_tree() -> void:
	_indoor = false
	RenderingServer.global_shader_parameter_set(&"look_age", 0.0)
	RenderingServer.global_shader_parameter_set(&"look_wet", 0.0)


## Lights that the directors build after the scene is up (the CCTV set, a capture rig's torch).
func _on_node_added(node: Node) -> void:
	if node is Light3D:
		tune_light.call_deferred(node)


func _garden_lights(scene: Node) -> void:
	var garden := scene.get_node_or_null("Campus/Garden")
	if garden == null:
		return
	var holder := Node3D.new()
	holder.name = "MapLookGardenLights"
	add_child(holder)
	for globe: OmniLight3D in garden.find_children("Flicker*", "OmniLight3D", false, false):
		var lamp := OmniLight3D.new()
		lamp.set_meta(&"map_look", true)
		holder.add_child(lamp)
		for property: String in GARDEN_LIGHT:
			lamp.set(property, GARDEN_LIGHT[property])
		lamp.global_position = globe.global_position


func _street_lights(scene: Node) -> void:
	var road := scene.get_node_or_null("Campus/Road")
	if road == null:
		return
	var old: Array[OmniLight3D] = []
	var props := scene.get_node_or_null("Campus/Props/Lights")
	if props != null:
		for light: OmniLight3D in props.find_children("*", "OmniLight3D", false, false):
			old.append(light)
	var holder := Node3D.new()
	holder.name = "MapLookStreetLights"
	add_child(holder)
	for cluster in road.get_children():
		if not String(cluster.name).begins_with("StreetLights_"):
			continue
		var points: Variant = cluster.get("points")
		if not points is PackedVector3Array:
			continue
		for point: Vector3 in (cluster as Node3D).global_transform * (points as PackedVector3Array):
			var taken: OmniLight3D = null
			for light in old:
				var offset := light.global_position - point
				if Vector2(offset.x, offset.z).length() < POST_TAKEN:
					taken = light
			var lamp := taken
			if lamp == null:
				lamp = OmniLight3D.new()
				lamp.set_meta(&"map_look", true)
				holder.add_child(lamp)
			var flickers := lamp.get_script() != null
			for property: String in POST_LIGHT:
				if not (flickers and property == "light_energy"):
					lamp.set(property, POST_LIGHT[property])
			lamp.global_position = point + Basis(Vector3.UP, REST_REAL.lamp_yaw(point.x, point.z)) * POST_GLASS


func _moon(scene: Node) -> void:
	var corridor := scene.get_node_or_null("Floor4/Corridor")
	if corridor == null:
		return
	var found := false
	for child in corridor.get_children():
		if child.name != &"GardenBackdrop" and not String(child.name).begins_with("YardTree_"):
			continue
		found = true
		if child is VisualInstance3D:
			(child as VisualInstance3D).layers |= BACKDROP_LAYER
		for visual: VisualInstance3D in child.find_children("*", "VisualInstance3D", true, false):
			visual.layers |= BACKDROP_LAYER
	if not found:
		return
	var moon := DirectionalLight3D.new()
	moon.name = "MapLookMoon"
	moon.set_meta(&"map_look", true)
	moon.shadow_enabled = false
	moon.light_cull_mask = BACKDROP_LAYER
	for property: String in MOON:
		moon.set(property, MOON[property])
	add_child(moon)


static func _world(world: WorldEnvironment, world_name: String) -> void:
	if world.environment == null or world.environment.has_meta(&"map_look"):
		return
	var source := world.environment
	var environment := source.duplicate() as Environment
	# room407.gd blends the shared resource toward its own night and keeps the outside values in meta.
	if source.has_meta(&"outside_lighting"):
		var outside: Dictionary = source.get_meta(&"outside_lighting")
		for property: String in outside:
			environment.set(property, outside[property])
		for key: StringName in [&"outside_lighting", &"outside_ssao", &"outside_ssao_radius"]:
			environment.remove_meta(key)
	var values: Dictionary = SCREEN.merged(WORLDS[world_name], true)
	if ssr:
		values.merge(REFLECTIONS)
	for property: String in values:
		environment.set(property, values[property])
	var material := ShaderMaterial.new()
	material.shader = SKY_SHADER
	material.set_shader_parameter(&"noise", SKY_NOISE)
	var sky := Sky.new()
	sky.sky_material = material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	environment.set_meta(&"map_look", true)
	world.environment = environment


static func tune_light(light: Light3D) -> void:
	if not is_instance_valid(light) or light.has_meta(&"map_look"):
		return
	var node: Node = light
	while node != null:
		if node.name in KEEP_UNDER:
			return
		node = node.get_parent()
	light.set_meta(&"map_look", true)
	if light is SpotLight3D and light.name == &"Flashlight":
		if _indoor:
			light.light_color = TORCH.light_color
		else:
			var own := {}
			for property: String in TORCH_BEAM:
				own[property] = light.get(property)
			light.set_meta(&"map_look_beam", own)
			for property: String in TORCH:
				light.set(property, TORCH[property])
	elif light is DirectionalLight3D:
		light.light_energy *= DAWN_ENERGY
		light.light_color = DAWN_COLOR
		light.light_specular = DAWN_SPECULAR
	elif light is OmniLight3D and light.light_color.s <= LAMP_MAX_SATURATION:
		var omni := light as OmniLight3D
		omni.light_color = omni.light_color.lerp(LAMP_TINT, LAMP_TINT_WEIGHT)
		omni.light_energy *= LAMP_ENERGY
		omni.omni_attenuation = LAMP_ATTENUATION
		if omni.shadow_enabled:
			omni.light_energy *= SHADOWED_ENERGY
			omni.omni_attenuation = SHADOWED_ATTENUATION
		else:
			var reach := omni.omni_range * LAMP_RANGE
			for box: AABB in _room_boxes:
				if not box.has_volume() or box.has_point(omni.global_position):
					continue
				var to_room := omni.global_position.distance_to(omni.global_position.clamp(box.position, box.end))
				reach = maxf(omni.omni_range, minf(reach, to_room - ROOM407_MARGIN))
			omni.omni_range = reach
			omni.light_size = maxf(omni.light_size, LAMP_SIZE)
		# washroom_real.gd scales its tube's glow by light_energy over the energy it saw at start (before this).
		var holder := omni.get_parent()
		if holder != null and holder.get("_light") == omni:
			holder.set("_light_energy", float(holder.get("_light_energy")) * LAMP_ENERGY)
		omni.light_specular = LAMP_SPECULAR
