extends RefCounted
## T-277 (R2 of docs/design/MAP_REALISM_PLAN.md; D-200, D-203): floor 4 outside room 407 in the look of the owner's
## reference pictures (build/graphics/anh_gpt/02_tang_4_hanh_lang, 03_tang_4_nha_ve_sinh, 04_tang_4_cac_phong_khac).
## Everything here runs only while MapLook is on (`-- --look=1`); with it off floor 4 is main as approved.
##
## Round 1 pilot: room 401 (`ch1_02_phong_401`), isolating its interior from corridor/washroom light bleed via its own
## render layer (layer 13), adding dim shadowless warm fill inside the room, applying room 407's tulle net shader and
## painted steel fix, and ageing its shell materials via surface overrides (shared .tres resources stay untouched).

const MAP_LOOK := preload("res://rendering/map_look.gd")
const NET_SHADER := preload("res://rendering/room407_net_look.gdshader")

## Render layers above R0's layer 11 (backdrop) and R1's layer 12 (room 407 balcony):
## layer 13 (1 << 12) for odd rooms (401, 403, 405, 408) and layer 14 (1 << 13) for even rooms (402, 404, 406), so
## shadowless corridor/washroom lamps cannot bleed through walls and neighbouring rooms never share a light layer.
const ROOM_LAYER_ODD := 1 << 12
const ROOM_LAYER_EVEN := 1 << 13
const ROOM_LAYERS_MASK := ROOM_LAYER_ODD | ROOM_LAYER_EVEN

## Round 1 pilot scope: room 401 only. Round 2 expands this list to all rooms 401-406 and 408.
const PILOT_ROOMS: Array[String] = ["401"]

## Dim, even bounce fill inside a room (no shadows, light_size stays 0, low specular so wet floor and white bathroom
## door do not glare, leaving the torch as the clear bright beam). Placed under Room<n>/Interior so the lamps turn off
## automatically while the room is closed.
const ROOM_FILL_MAIN := {
	"light_color": Color(0.95, 0.94, 0.90),
	"light_energy": 0.21,
	"omni_range": 5.4,
	"omni_attenuation": 0.72,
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
const ROOM_FILL_MAIN_Y := 2.25
const ROOM_FILL_MAIN_Z := -1.40
const ROOM_FILL_BACK_Y := 2.25
const ROOM_FILL_BACK_Z := -5.4
const ROOM_FILL_BATH_Y := 2.25
const ROOM_FILL_BATH_Z := -5.5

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

## Per-surface overrides for a room's shell (duplicating shared F4* materials so off-switch state is never mutated).
const SHELL_OVERRIDES := {
	"F4Wall": {"base_tint": Color(0.84, 0.84, 0.80), "peel_strength": 1.5, "stain_strength": 2.0,
		"grime_strength": 2.0, "mould_strength": 1.6},
	"F4Ceiling": {"base_tint": Color(0.84, 0.84, 0.81), "peel_strength": 1.4, "stain_strength": 2.0,
		"grime_strength": 1.8, "mould_strength": 1.8},
	"F4Floor": {"base_tint": Color(0.92, 0.91, 0.87), "grout_strength": 0.45},
}


static func is_on() -> bool:
	return MAP_LOOK.is_on()


## Applies floor 4's look (outside room 407) when MapLook is on.
static func apply(floor4: Node3D) -> void:
	var rooms := floor4.get_node_or_null("Rooms") as Node3D
	if rooms == null:
		return
	_exclude_corridor_bleed(floor4)
	var net_materials := {}
	var prop_materials := {}
	var shell_materials := {}
	var data: Variant = rooms.get("_data")
	var room_entries: Dictionary = data.rooms if data is Dictionary and data.has("rooms") else {}
	for number: String in PILOT_ROOMS:
		var room := rooms.get_node_or_null("Room" + number) as Node3D
		if room == null:
			continue
		var entry: Dictionary = room_entries.get(number, {})
		var layout: Dictionary = entry.get("layout", {})
		_apply_room(room, number, layout, net_materials, prop_materials, shell_materials)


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


static func _apply_room(room: Node3D, number: String, layout: Dictionary, net_materials: Dictionary,
		prop_materials: Dictionary, shell_materials: Dictionary) -> void:
	var interior := room.get_node_or_null("Interior") as Node3D
	if interior == null:
		return
	var layer := room_layer(number)
	for mesh: MeshInstance3D in interior.find_children("*", "MeshInstance3D", true, false):
		mesh.layers = layer
	# The balcony door sits under Outdoor, seen from inside the room: let the room fill light it as well.
	var balcony_door := room.get_node_or_null("Outdoor/BalconyDoor") as Node3D
	if balcony_door != null:
		for mesh: MeshInstance3D in balcony_door.find_children("*", "MeshInstance3D", true, false):
			mesh.layers |= layer
	_apply_nets(interior, net_materials, prop_materials)
	_apply_prop_materials(interior, prop_materials)
	_apply_shell(interior, shell_materials)
	var x0 := float(layout.get("x0", 6.1))
	var x1 := float(layout.get("x1", 9.9))
	var mid_x := (x0 + x1) * 0.5
	var bath_wall := float(layout.get("bath_wall", mid_x))
	var bath_east := String(layout.get("bath_side", "east")) == "east"
	var study_x := (x0 + bath_wall) * 0.5 if bath_east else (bath_wall + x1) * 0.5
	var bath_span: Array = layout.get("bath", [bath_wall, x1] if bath_east else [x0, bath_wall])
	var bath_x := (float(bath_span[0]) + float(bath_span[1])) * 0.5
	_add_room_light(interior, "MapLookRoomFillMain", Vector3(mid_x, ROOM_FILL_MAIN_Y, ROOM_FILL_MAIN_Z), ROOM_FILL_MAIN, layer)
	_add_room_light(interior, "MapLookRoomFillBack", Vector3(study_x, ROOM_FILL_BACK_Y, ROOM_FILL_BACK_Z), ROOM_FILL_BACK, layer)
	_add_room_light(interior, "MapLookRoomFillBath", Vector3(bath_x, ROOM_FILL_BATH_Y, ROOM_FILL_BATH_Z), ROOM_FILL_BATH, layer)


static func _add_room_light(parent: Node3D, light_name: String, pos: Vector3, spec: Dictionary, layer: int) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = light_name
	light.set_meta(&"map_look", true)
	for property: String in spec:
		light.set(property, spec[property])
	light.light_cull_mask = layer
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


static func _apply_shell(interior: Node3D, copies: Dictionary) -> void:
	var shell := interior.get_node_or_null("Shell") as MeshInstance3D
	if shell == null or shell.mesh == null:
		return
	for surface in shell.mesh.get_surface_count():
		var source := shell.mesh.surface_get_material(surface) as ShaderMaterial
		if source == null or not SHELL_OVERRIDES.has(source.resource_name):
			continue
		if not copies.has(source):
			var copy := source.duplicate() as ShaderMaterial
			var params: Dictionary = SHELL_OVERRIDES[source.resource_name]
			for parameter: String in params:
				copy.set_shader_parameter(parameter, params[parameter])
			copies[source] = copy
		shell.set_surface_override_material(surface, copies[source])
