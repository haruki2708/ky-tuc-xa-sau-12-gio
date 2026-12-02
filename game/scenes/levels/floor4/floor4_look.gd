extends RefCounted
## T-277 (R2 of docs/design/MAP_REALISM_PLAN.md; D-200, D-203): floor 4 outside room 407 in the look of the owner's
## reference pictures (build/graphics/anh_gpt/02_tang_4_hanh_lang, 03_tang_4_nha_ve_sinh, 04_tang_4_cac_phong_khac).
## Everything here runs only while MapLook is on (`-- --look=1`); with it off floor 4 stays as main.
##
## Scope:
## - Rooms 401-406 and 408 (interiors on alternating render layers 13 and 14, balconies on layer 15): blocked from
##   corridor/washroom bleed, lit by dim shadowless fill inside each room and night fill on each balcony, with room
##   407's tulle nets, painted steel lockers, matte bathroom doors, and worn shell overrides.
## - Shared washroom: cool-white non-glaring tube, synced low bounce fill, jade-green glazed tiles, glossy wet floor,
##   darker mouldy ceiling/upper walls, clearer mirror water spots.
## - Corridor, duty desk, hanging clothes, and Ch1-2 garden backdrop: warmer wet floor with softer grout, moodier aged
##   walls/ceiling, non-clipped duty desk papers/phone/lamp, muted white hanging cloth, warm backdrop garden pools.
## Never touches Room407, the four shadowed corridor lights near 407 (D-104), MapLookEastFill, or the torch.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const NET_SHADER := preload("res://rendering/room407_net_look.gdshader")
const WET_TILE_ARM := preload("res://assets/models/graphics_pilot/room407_furnished/bath_tiles_long_white_tiles_arm.jpg")

## Render layers above R0's layer 11 (backdrop) and R1's layer 12 (room 407 balcony):
## - layer 13 (1 << 12): odd rooms 401, 403, 405 and 408 interiors;
## - layer 14 (1 << 13): even rooms 402, 404, 406 interiors;
## - layer 15 (1 << 14): balconies of rooms 401-406 and 408.
const ROOM_LAYER_ODD := 1 << 12
const ROOM_LAYER_EVEN := 1 << 13
const ROOM_BALCONY_LAYER := 1 << 14
const ROOM_LAYERS_MASK := ROOM_LAYER_ODD | ROOM_LAYER_EVEN

const ALL_ROOMS: Array[String] = ["401", "402", "403", "404", "405", "406", "408"]

## Dim, even bounce fill inside a room (no shadows, light_size stays 0, low specular so wet floor and white bathroom
## door do not glare, leaving the torch as the clear bright beam). Lives under Room<n>/Interior so it turns off while
## the room is closed.
const ROOM_FILL_MAIN := {
	"light_color": Color(0.95, 0.94, 0.90),
	"light_energy": 0.21,
	"omni_range": 5.4,
	"omni_attenuation": 0.72,
	"light_specular": 0.04,
	"shadow_enabled": false,
}
const ROOM_FILL_MAIN_408 := {
	"light_color": Color(0.95, 0.94, 0.90),
	"light_energy": 0.24,
	"omni_range": 6.2,
	"omni_attenuation": 0.70,
	"light_specular": 0.04,
	"shadow_enabled": false,
}
const ROOM_FILL_BACK := {
	"light_color": Color(0.95, 0.94, 0.90),
	"light_energy": 0.16,
	"omni_range": 4.2,
	"omni_attenuation": 0.75,
	"light_specular": 0.04,
	"shadow_enabled": false,
}
const ROOM_FILL_BATH := {
	"light_color": Color(0.95, 0.94, 0.90),
	"light_energy": 0.14,
	"omni_range": 3.2,
	"omni_attenuation": 0.80,
	"light_specular": 0.04,
	"shadow_enabled": false,
}
const ROOM_BALCONY_NIGHT := {
	"light_color": Color(0.76, 0.78, 0.84),
	"light_energy": 0.24,
	"omni_range": 5.5,
	"omni_attenuation": 0.65,
	"light_specular": 0.08,
	"shadow_enabled": false,
}
const ROOM_FILL_MAIN_Y := 2.25
const ROOM_FILL_MAIN_Z := -1.40
const ROOM_FILL_BACK_Y := 2.25
const ROOM_FILL_BACK_Z := -5.40
const ROOM_FILL_BACK_Z_408 := -4.45
const ROOM_FILL_BATH_Y := 2.25
const ROOM_FILL_BATH_Z := -5.50
const ROOM_BALCONY_Y := 2.35
const ROOM_BALCONY_Z := -7.85

## Room 407's tulle net weave/hem, painted steel lockers, and matte bathroom door leaf.
const NET_WEAVE := "Mosquito net | generated weave"
const NET_HEM := "Mosquito net hem | cotton"
const NET_PARAMS := {"tint": Color(0.76, 0.77, 0.76), "base_alpha": 0.10, "fold_alpha": 0.06}
const NET_HEM_COLOR := Color(0.68, 0.68, 0.67)
const PAINTED_STEEL: Array[String] = ["locker_closed_mat", "locker_open_mat"]
const PAINTED_STEEL_METALLIC := 0.25
const BATH_DOOR_MAT := "door_bathroom_mat"
const BATH_DOOR_COLOR := Color(0.82, 0.82, 0.80)
const BATH_DOOR_MIN_ROUGHNESS := 0.85

## Per-surface overrides for room shells (duplicating shared F4* materials so off-switch state is never mutated).
const SHELL_OVERRIDES := {
	"F4Wall": {"base_tint": Color(0.84, 0.84, 0.80), "peel_strength": 1.5, "stain_strength": 2.0,
		"grime_strength": 2.0, "mould_strength": 1.6},
	"F4Ceiling": {"base_tint": Color(0.84, 0.84, 0.81), "peel_strength": 1.4, "stain_strength": 2.0,
		"grime_strength": 1.8, "mould_strength": 1.8},
	"F4Floor": {"base_tint": Color(0.92, 0.91, 0.87), "grout_strength": 0.45},
	"F4BathFloor": {"base_arm": WET_TILE_ARM, "base_tint": Color(1.04, 0.94, 0.82), "wet_strength": 2.6,
		"grout_strength": 0.7, "look_lift": 0.20},
}

## Shared washroom lighting and surface overrides (cool fluorescent tube without yellow ceiling burn-out, muted jade
## tiles, glossy wet floor, darker mouldy ceiling).
const WASHROOM_LIGHT := {
	"light_color": Color(0.95, 0.98, 0.96),
	"light_energy": 1.05,
	"omni_range": 5.0,
	"omni_attenuation": 0.95,
	"light_specular": 0.55,
}
const WASHROOM_TUBE_COLOR := Color(0.94, 0.99, 0.98)
const WASHROOM_FILL := {
	"light_color": Color(0.94, 0.94, 0.88),
	"light_energy": 0.18,
	"omni_range": 4.2,
	"omni_attenuation": 0.85,
	"light_specular": 0.08,
	"shadow_enabled": false,
}
const WASHROOM_FILL_POS := Vector3(2.4, 1.35, -2.2)
const WASHROOM_SHADER_OVERRIDES := {
	"WRTiles": {"base_tint": Color(0.70, 0.82, 0.75), "grout_strength": 0.95, "grime_strength": 1.9,
		"grime_color": Color(0.48, 0.40, 0.18), "wet_strength": 2.0, "look_lift": 0.02},
	"WRFloor": {"base_arm": WET_TILE_ARM, "base_tint": Color(0.76, 0.74, 0.66), "wet_strength": 3.2,
		"grout_strength": 0.6, "look_lift": 0.22},
	"WRStepTop": {"base_arm": WET_TILE_ARM, "base_tint": Color(0.72, 0.70, 0.63), "wet_strength": 2.8, "look_lift": 0.15},
	"WRPlaster": {"base_tint": Color(0.74, 0.74, 0.68), "grime_strength": 1.8, "stain_strength": 1.1,
		"mould_strength": 1.9},
	"WRCeiling": {"base_tint": Color(0.70, 0.71, 0.66), "grime_strength": 1.9, "stain_strength": 1.5,
		"mould_strength": 2.2},
}
const WASHROOM_BASE_OVERRIDES := {
	"WRDoorPaint": {"albedo_color": Color(0.68, 0.96, 0.86)},
	"WRMirrorStain": {"albedo_color": Color(0.88, 0.92, 0.88, 1.0), "roughness": 0.25},
}

## Corridor shell overrides (golden-beige damp floor with softer grout; moodier aged walls and mouldy ceiling so duty
## desk and east end match GPT without touching the 4 shadowed corridor lights or MapLookEastFill).
const CORRIDOR_SHELL_OVERRIDES := {
	"CorrWall": {"base_tint": Color(0.84, 0.80, 0.69), "peel_strength": 1.6, "stain_strength": 2.0,
		"grime_strength": 2.1, "mould_strength": 1.5},
	"CorrCeiling": {"base_tint": Color(0.76, 0.75, 0.69), "peel_strength": 1.4, "stain_strength": 2.0,
		"grime_strength": 2.0, "mould_strength": 2.3},
	"CorrFloor": {"base_tint": Color(1.04, 0.98, 0.80), "grout_strength": 0.45, "wet_strength": 1.6,
		"grime_strength": 1.5},
	"CorrSkirting": {"base_tint": Color(1.02, 0.95, 0.79), "grout_strength": 0.50},
}

## Duty desk lamp and non-clipped paper/phone/stool overrides (DutyDeskLamp is shadowless, separate from corridor tubes).
const DUTY_DESK_LAMP := {
	"light_color": Color(1.0, 0.88, 0.65),
	"light_energy": 0.36,
	"omni_range": 1.9,
	"omni_attenuation": 1.35,
	"light_specular": 0.08,
}
const DUTY_DESK_OVERRIDES := {
	"W1Pages": {"albedo_color": Color(0.58, 0.56, 0.50), "roughness": 0.92},
	"W1Paper": {"albedo_color": Color(0.62, 0.60, 0.54), "roughness": 0.92},
	"W1PageEdge": {"albedo_color": Color(0.60, 0.57, 0.50), "roughness": 0.92},
	"W1Notices": {"albedo_color": Color(0.68, 0.66, 0.60), "roughness": 0.88},
	"W1PhoneIvory": {"albedo_color": Color(0.48, 0.45, 0.37), "roughness": 0.65},
	"W1PhoneKey": {"albedo_color": Color(0.56, 0.55, 0.50), "roughness": 0.65},
	"W1Cord": {"albedo_color": Color(0.48, 0.45, 0.37), "roughness": 0.70},
	"W1Enamel": {"albedo_color": Color(0.68, 0.67, 0.62), "roughness": 0.55},
	"W1Wood": {"albedo_color": Color(0.80, 0.75, 0.70)},
	"stool_mat": {"albedo_color": Color(0.70, 0.65, 0.65), "roughness": 0.65},
}

## Corridor hanging clothes and buckets (muted so they sit naturally in the night corridor).
const CORRIDOR_PROP_OVERRIDES := {
	"CCClothWhite": {"albedo_color": Color(0.60, 0.59, 0.56)},
	"WRRed": {"albedo_color": Color(0.42, 0.06, 0.05), "roughness": 0.58},
	"WRBlue": {"albedo_color": Color(0.08, 0.21, 0.44), "roughness": 0.58},
	"WRGreen": {"albedo_color": Color(0.11, 0.34, 0.19), "roughness": 0.58},
}

## Chapters 1-2 lightweight garden backdrop (Floor4/Corridor/GardenBackdrop): warm lamp pools on BACKDROP_LAYER
## (layer 11) and dimmer Building A / warmer wet paving to match ch1_12 and ch1_04.
const BACKDROP_LAMP_POSITIONS: Array[Vector3] = [
	Vector3(1.0, -7.0, 10.0), Vector3(1.0, -7.0, 24.0), Vector3(1.0, -7.0, 40.0),
	Vector3(43.0, -7.0, 10.0), Vector3(43.0, -7.0, 24.0), Vector3(43.0, -7.0, 40.0),
]
const BACKDROP_LAMP := {
	"light_color": Color(1.0, 0.90, 0.68),
	"light_energy": 4.0,
	"omni_range": 20.0,
	"omni_attenuation": 1.0,
	"light_specular": 0.45,
	"shadow_enabled": false,
}
const BACKDROP_SHADER_OVERRIDES := {
	"W3PavingBlock": {"base_arm": WET_TILE_ARM, "base_tint": Color(1.04, 0.94, 0.78), "wet_strength": 2.0,
		"look_lift": -0.22},
	"W7WallYellow": {"look_lift": -0.35},
}


static func is_on() -> bool:
	return MAP_LOOK.is_on()


## Applies floor 4's look (outside room 407) when MapLook is on.
static func apply(floor4: Node3D) -> void:
	_exclude_corridor_bleed(floor4)
	_apply_rooms(floor4)
	_apply_washroom(floor4)
	_apply_corridor(floor4)
	_apply_duty_desk(floor4)
	_apply_garden_backdrop(floor4)


## Render layer bit for a floor-4 room (odd/even alternation keeps neighbouring rooms on separate layers).
static func room_layer(number: String) -> int:
	if number == "408":
		return ROOM_LAYER_ODD
	return ROOM_LAYER_ODD if number.to_int() % 2 == 1 else ROOM_LAYER_EVEN


## Stops shadowless corridor lamps (401-405) and WashroomLight from lighting floor-4 room interiors through walls.
## Never touches the four shadowed corridor lamps near 407 (D-104), Room407, MapLookEastFill, or the flashlight.
static func _exclude_corridor_bleed(floor4: Node3D) -> void:
	for path: String in ["Corridor", "Washroom"]:
		var branch := floor4.get_node_or_null(path)
		if branch == null:
			continue
		for light: OmniLight3D in branch.find_children("*", "OmniLight3D", true, false):
			if light.shadow_enabled or light.has_meta(&"map_look"):
				continue
			light.light_cull_mask &= ~ROOM_LAYERS_MASK


static func _apply_rooms(floor4: Node3D) -> void:
	var rooms := floor4.get_node_or_null("Rooms") as Node3D
	if rooms == null:
		return
	var net_materials := {}
	var prop_materials := {}
	var shell_materials := {}
	var data: Variant = rooms.get("_data")
	var room_entries: Dictionary = data.rooms if data is Dictionary and data.has("rooms") else {}
	for number: String in ALL_ROOMS:
		var room := rooms.get_node_or_null("Room" + number) as Node3D
		if room == null:
			continue
		var entry: Dictionary = room_entries.get(number, {})
		var layout: Dictionary = entry.get("layout", {})
		_apply_room(room, number, layout, net_materials, prop_materials, shell_materials)


static func _apply_room(room: Node3D, number: String, layout: Dictionary, net_materials: Dictionary,
		prop_materials: Dictionary, shell_materials: Dictionary) -> void:
	var interior := room.get_node_or_null("Interior") as Node3D
	if interior == null:
		return
	var layer := room_layer(number)
	for mesh: MeshInstance3D in interior.find_children("*", "MeshInstance3D", true, false):
		mesh.layers = layer
	var outdoor := room.get_node_or_null("Outdoor") as Node3D
	if outdoor != null:
		for mesh: MeshInstance3D in outdoor.find_children("*", "MeshInstance3D", true, false):
			mesh.layers |= ROOM_BALCONY_LAYER
		# The balcony door sits under Outdoor, seen from inside the room: let the room fill light it too.
		var balcony_door := outdoor.get_node_or_null("BalconyDoor") as Node3D
		if balcony_door != null:
			for mesh: MeshInstance3D in balcony_door.find_children("*", "MeshInstance3D", true, false):
				mesh.layers |= layer
	_apply_nets(interior, net_materials, prop_materials)
	_apply_prop_materials(interior, prop_materials)
	_apply_shader_overrides(interior.get_node_or_null("Shell") as MeshInstance3D, SHELL_OVERRIDES, shell_materials)
	var x0 := float(layout.get("x0", 6.1))
	var x1 := float(layout.get("x1", 9.9))
	var mid_x := (x0 + x1) * 0.5
	var bath_wall := float(layout.get("bath_wall", mid_x))
	var bath_east := String(layout.get("bath_side", "east")) == "east"
	var study_x := (x0 + bath_wall) * 0.5 if bath_east else (bath_wall + x1) * 0.5
	var bath_span: Array = layout.get("bath", [bath_wall, x1] if bath_east else [x0, bath_wall])
	var bath_x := (float(bath_span[0]) + float(bath_span[1])) * 0.5
	var main_spec: Dictionary = ROOM_FILL_MAIN_408 if number == "408" else ROOM_FILL_MAIN
	var back_z := ROOM_FILL_BACK_Z_408 if number == "408" else ROOM_FILL_BACK_Z
	_add_light(interior, "MapLookRoomFillMain", Vector3(mid_x, ROOM_FILL_MAIN_Y, ROOM_FILL_MAIN_Z), main_spec, layer)
	_add_light(interior, "MapLookRoomFillBack", Vector3(study_x, ROOM_FILL_BACK_Y, back_z), ROOM_FILL_BACK, layer)
	_add_light(interior, "MapLookRoomFillBath", Vector3(bath_x, ROOM_FILL_BATH_Y, ROOM_FILL_BATH_Z), ROOM_FILL_BATH, layer)
	var outdoor_props := room.get_node_or_null("Outdoor/Props") as Node3D
	if outdoor_props != null:
		_add_light(outdoor_props, "MapLookBalconyNight", Vector3(mid_x, ROOM_BALCONY_Y, ROOM_BALCONY_Z),
			ROOM_BALCONY_NIGHT, ROOM_BALCONY_LAYER)


static func _apply_washroom(floor4: Node3D) -> void:
	var washroom := floor4.get_node_or_null("Washroom") as Node3D
	if washroom == null:
		return
	var light := washroom.get_node_or_null("WashroomLight") as OmniLight3D
	if light != null:
		light.set_meta(&"map_look", true)
		for property: String in WASHROOM_LIGHT:
			light.set(property, WASHROOM_LIGHT[property])
		light.light_cull_mask &= ~ROOM_LAYERS_MASK
		washroom.set("_light_energy", float(WASHROOM_LIGHT.light_energy))
		var tube := washroom.get("_tube") as StandardMaterial3D
		if tube != null:
			tube.emission = WASHROOM_TUBE_COLOR
		var fill := _add_light(washroom, "MapLookWashroomFill", WASHROOM_FILL_POS, WASHROOM_FILL, 0xFFFFFFFF)
		fill.light_cull_mask &= ~ROOM_LAYERS_MASK
		var sync := WashroomFillSync.new()
		sync.name = "MapLookWashroomSync"
		sync.source = light
		sync.fill = fill
		sync.source_energy = float(WASHROOM_LIGHT.light_energy)
		sync.fill_energy = float(WASHROOM_FILL.light_energy)
		washroom.add_child(sync)
	var real := washroom.get_node_or_null("Real") as Node3D
	if real == null:
		return
	var shader_copies := {}
	var base_copies := {}
	for mesh: MeshInstance3D in real.find_children("*", "MeshInstance3D", true, false):
		_apply_shader_overrides(mesh, WASHROOM_SHADER_OVERRIDES, shader_copies)
		_apply_base_overrides(mesh, WASHROOM_BASE_OVERRIDES, base_copies)


static func _apply_corridor(floor4: Node3D) -> void:
	var g5 := floor4.get_node_or_null("G5Corridor") as Node3D
	if g5 != null:
		var shell_root := g5.get_node_or_null("shell") as Node3D
		if shell_root != null:
			for mesh: MeshInstance3D in shell_root.find_children("*", "MeshInstance3D", true, false):
				_apply_corridor_shell_mesh(mesh)
	for cap_path: String in ["Corridor/WestEnd/G5EndWest", "Corridor/EastEnd/G5EndEast"]:
		_apply_corridor_shell_mesh(floor4.get_node_or_null(cap_path) as MeshInstance3D)
	var corridor := floor4.get_node_or_null("Corridor") as Node3D
	if corridor == null:
		return
	var prop_copies := {}
	var real_props := corridor.get_node_or_null("RealProps") as Node3D
	if real_props != null:
		for mesh: MeshInstance3D in real_props.find_children("*", "MeshInstance3D", true, false):
			_apply_base_overrides(mesh, CORRIDOR_PROP_OVERRIDES, prop_copies)
	for k in 5:
		var cloth := corridor.get_node_or_null("HangingCloth_%d/RealCloth" % k) as Node3D
		if cloth == null:
			continue
		for mesh: MeshInstance3D in cloth.find_children("*", "MeshInstance3D", true, false):
			_apply_base_overrides(mesh, CORRIDOR_PROP_OVERRIDES, prop_copies)
		if cloth is MeshInstance3D:
			_apply_base_overrides(cloth as MeshInstance3D, CORRIDOR_PROP_OVERRIDES, prop_copies)


static func _apply_corridor_shell_mesh(mesh: MeshInstance3D) -> void:
	if mesh == null or mesh.mesh == null:
		return
	for surface in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(surface)
		if source == null or not CORRIDOR_SHELL_OVERRIDES.has(source.resource_name):
			continue
		var material := mesh.get_surface_override_material(surface) as ShaderMaterial
		if material == null:
			continue
		var params: Dictionary = CORRIDOR_SHELL_OVERRIDES[source.resource_name]
		for parameter: String in params:
			material.set_shader_parameter(parameter, params[parameter])


static func _apply_duty_desk(floor4: Node3D) -> void:
	var duty := floor4.get_node_or_null("DutyDesk") as Node3D
	if duty == null:
		return
	var lamp := duty.get_node_or_null("DutyDeskLamp") as OmniLight3D
	if lamp != null and not lamp.shadow_enabled:
		lamp.set_meta(&"map_look", true)
		for property: String in DUTY_DESK_LAMP:
			lamp.set(property, DUTY_DESK_LAMP[property])
		lamp.light_cull_mask &= ~ROOM_LAYERS_MASK
	var copies := {}
	for mesh: MeshInstance3D in duty.find_children("*", "MeshInstance3D", true, false):
		_apply_base_overrides(mesh, DUTY_DESK_OVERRIDES, copies)


static func _apply_garden_backdrop(floor4: Node3D) -> void:
	var backdrop := floor4.get_node_or_null("Corridor/GardenBackdrop") as Node3D
	if backdrop == null:
		return
	var shader_copies := {}
	var globe_copy: StandardMaterial3D = null
	for mesh: MeshInstance3D in backdrop.find_children("*", "MeshInstance3D", true, false):
		_apply_shader_overrides(mesh, BACKDROP_SHADER_OVERRIDES, shader_copies)
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(surface) as StandardMaterial3D
			if source == null or source.resource_name != "W3LampGlobe":
				continue
			if globe_copy == null:
				globe_copy = source.duplicate() as StandardMaterial3D
				globe_copy.emission_enabled = true
				globe_copy.emission = Color(1.0, 0.92, 0.72)
				globe_copy.emission_energy_multiplier = 2.4
			mesh.set_surface_override_material(surface, globe_copy)
	var holder := Node3D.new()
	holder.name = "MapLookBackdropLamps"
	backdrop.add_child(holder)
	for i in BACKDROP_LAMP_POSITIONS.size():
		_add_light(holder, "MapLookBackdropLamp_%d" % i, BACKDROP_LAMP_POSITIONS[i], BACKDROP_LAMP, MAP_LOOK.BACKDROP_LAYER)


static func _add_light(parent: Node3D, light_name: String, pos: Vector3, spec: Dictionary, layer_mask: int) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = light_name
	light.set_meta(&"map_look", true)
	for property: String in spec:
		light.set(property, spec[property])
	light.light_cull_mask = layer_mask
	light.position = pos
	parent.add_child(light)
	return light


static func _apply_nets(root: Node3D, weave_materials: Dictionary, prop_materials: Dictionary) -> void:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
			if source == null:
				continue
			if source.resource_name == NET_WEAVE:
				var texture := source.albedo_texture
				if not weave_materials.has(texture):
					var material := ShaderMaterial.new()
					material.shader = NET_SHADER
					material.set_shader_parameter("weave", texture)
					for parameter: String in NET_PARAMS:
						material.set_shader_parameter(parameter, NET_PARAMS[parameter])
					weave_materials[texture] = material
				mesh.set_surface_override_material(surface, weave_materials[texture])
			elif source.resource_name == NET_HEM and mesh.get_surface_override_material(surface) == null:
				if not prop_materials.has(source):
					var copy := source.duplicate() as BaseMaterial3D
					copy.albedo_color = NET_HEM_COLOR
					prop_materials[source] = copy
				mesh.set_surface_override_material(surface, prop_materials[source])


static func _apply_prop_materials(root: Node3D, copies: Dictionary) -> void:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
			if source == null or mesh.get_surface_override_material(surface) != null:
				continue
			if source.resource_name in PAINTED_STEEL:
				if not copies.has(source):
					var copy := source.duplicate() as BaseMaterial3D
					copy.metallic = PAINTED_STEEL_METALLIC
					copies[source] = copy
				mesh.set_surface_override_material(surface, copies[source])
			elif source.resource_name == BATH_DOOR_MAT:
				if not copies.has(source):
					var copy := source.duplicate() as BaseMaterial3D
					copy.albedo_color = BATH_DOOR_COLOR
					copy.roughness = maxf(copy.roughness, BATH_DOOR_MIN_ROUGHNESS)
					copies[source] = copy
				mesh.set_surface_override_material(surface, copies[source])


static func _apply_shader_overrides(mesh: MeshInstance3D, overrides: Dictionary, copies: Dictionary) -> void:
	if mesh == null or mesh.mesh == null:
		return
	for surface in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(surface) as ShaderMaterial
		if source == null or not overrides.has(source.resource_name):
			continue
		if not copies.has(source):
			var copy := source.duplicate() as ShaderMaterial
			var params: Dictionary = overrides[source.resource_name]
			for parameter: String in params:
				copy.set_shader_parameter(parameter, params[parameter])
			copies[source] = copy
		mesh.set_surface_override_material(surface, copies[source])


static func _apply_base_overrides(mesh: MeshInstance3D, overrides: Dictionary, copies: Dictionary) -> void:
	if mesh == null or mesh.mesh == null:
		return
	for surface in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
		if source == null or not overrides.has(source.resource_name) or mesh.get_surface_override_material(surface) != null:
			continue
		if not copies.has(source):
			var copy := source.duplicate() as BaseMaterial3D
			var props: Dictionary = overrides[source.resource_name]
			for property: String in props:
				copy.set(property, props[property])
			copies[source] = copy
		mesh.set_surface_override_material(surface, copies[source])


## Keeps MapLookWashroomFill tracking WashroomLight during flicker and blackouts.
class WashroomFillSync extends Node:
	var source: OmniLight3D
	var fill: OmniLight3D
	var source_energy := 1.05
	var fill_energy := 0.24

	func _process(_delta: float) -> void:
		if not is_instance_valid(source) or not is_instance_valid(fill):
			return
		var level := clampf(source.light_energy / maxf(source_energy, 0.001), 0.0, 2.0) if source.is_visible_in_tree() else 0.0
		fill.visible = level > 0.0
		fill.light_energy = fill_energy * level
