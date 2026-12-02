extends TestCase
## T-277 (R2, round 1 pilot): floor 4 outside room 407 in the reference-picture look (scenes/levels/floor4/floor4_look.gd
## and rendering/map_look.gd's room-box clamp), behind MapLook's switch.
## Off: floor 4 stays as main. On: room 401 gets its own shadowless fill on layer 13, corridor/washroom lights cannot
## bleed into room 401, no shadowed light is added, and room 407 stays as R1 approved.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const LOOK := preload("res://scenes/levels/floor4/floor4_look.gd")
const ROOM407_LOOK := preload("res://scenes/levels/room407/room407_look.gd")
const FLOOR4 := "res://scenes/levels/floor4/floor4.tscn"
const SHADOWED_CORRIDOR: Array[String] = ["CorridorLight_406", "CorridorLight_407", "CorridorLight_408", "CorridorLight_Desk"]
const UNSHADOWED_CORRIDOR: Array[String] = ["CorridorLight_401", "CorridorLight_402", "CorridorLight_403", "CorridorLight_404", "CorridorLight_405"]

var fixture: Node3D
var _was_on := false
var _was_read := false
var _was_room407 := AABB()
var _was_boxes: Array[AABB] = []
var _kept_407_shell := {}


func before_each() -> void:
	_was_on = MAP_LOOK.enabled
	_was_read = MAP_LOOK._args_read
	_was_room407 = MAP_LOOK._room407
	_was_boxes = MAP_LOOK._room_boxes.duplicate()
	_kept_407_shell.clear()
	for look_name: String in ROOM407_LOOK.SHELL:
		_kept_407_shell[look_name] = {}
		var material := Room407Furnish.shell_material(look_name)
		for parameter: String in ROOM407_LOOK.SHELL[look_name]:
			_kept_407_shell[look_name][parameter] = material.get_shader_parameter(parameter)
	fixture = Node3D.new()
	tree.root.add_child(fixture)


func after_each() -> void:
	fixture.queue_free()
	MAP_LOOK.enabled = _was_on
	MAP_LOOK._args_read = _was_read
	MAP_LOOK._room407 = _was_room407
	MAP_LOOK._room_boxes = _was_boxes
	RenderingServer.global_shader_parameter_set(&"look_age", 0.0)
	RenderingServer.global_shader_parameter_set(&"look_wet", 0.0)
	for look_name: String in _kept_407_shell:
		var material := Room407Furnish.shell_material(look_name)
		for parameter: String in _kept_407_shell[look_name]:
			material.set_shader_parameter(parameter, _kept_407_shell[look_name][parameter])
	await wait_frames(3)
	# Lane E's scene-tree-owned reverb fade must finish before engine shutdown.
	await tree.create_timer(0.4).timeout


func _spawn_floor4(look: bool, with_map_look := false) -> Node3D:
	MAP_LOOK.enabled = look
	MAP_LOOK._args_read = true
	var holder := Node3D.new()
	fixture.add_child(holder)
	var floor4 := (load(FLOOR4) as PackedScene).instantiate() as Node3D
	floor4.name = "Floor4"
	holder.add_child(floor4)
	if with_map_look:
		var map_look := MAP_LOOK.new()
		holder.add_child(map_look)
	await wait_frames(3)
	return floor4


func _shadowed_lights(root: Node3D) -> Array[String]:
	var names: Array[String] = []
	for light: Light3D in root.find_children("*", "Light3D", true, false):
		if light.shadow_enabled:
			names.append(String(root.get_path_to(light)))
	names.sort()
	return names


func test_switch_off_leaves_floor4_unchanged() -> void:
	var floor4: Node3D = await _spawn_floor4(false, true)
	assert_true(floor4.find_child("MapLook*", true, false) == null, "no look lamps when switch is off")
	var room401 := floor4.get_node("Rooms/Room401/Interior") as Node3D
	for mesh: MeshInstance3D in room401.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers, 1, "room 401 stays on layer 1: %s" % mesh.name)
		for surface in mesh.get_surface_override_material_count():
			var mat := mesh.get_surface_override_material(surface) as ShaderMaterial
			assert_true(mat == null or mat.shader != LOOK.NET_SHADER, "nets keep glTF weave when off")
	var shell := room401.get_node("Shell") as MeshInstance3D
	for surface in shell.get_surface_override_material_count():
		assert_true(shell.get_surface_override_material(surface) == null, "room 401 shell keeps base materials when off")
	for light_name: String in UNSHADOWED_CORRIDOR:
		var lamp := floor4.get_node("Corridor/" + light_name) as OmniLight3D
		assert_false(lamp.shadow_enabled, light_name + " stays shadowless")
		assert_eq(lamp.light_cull_mask & LOOK.ROOM_LAYERS_MASK, LOOK.ROOM_LAYERS_MASK, light_name + " cull mask unchanged when off")
		assert_true(is_equal_approx(lamp.omni_range, 4.7), light_name + " keeps base range when off")
	var wash := floor4.get_node("Washroom/WashroomLight") as OmniLight3D
	assert_eq(wash.light_cull_mask & LOOK.ROOM_LAYERS_MASK, LOOK.ROOM_LAYERS_MASK, "washroom light mask unchanged when off")
	assert_true(is_equal_approx(wash.omni_range, 5.0), "washroom light keeps base range when off")


func test_switch_on_lights_room401_blocks_corridor_bleed_and_keeps_room407() -> void:
	var plain: Node3D = await _spawn_floor4(false, false)
	var shadowed := _shadowed_lights(plain)
	var plain_holder := plain.get_parent()
	plain_holder.queue_free()
	await wait_frames(2)

	var floor4: Node3D = await _spawn_floor4(true, true)
	assert_eq(_shadowed_lights(floor4), shadowed, "no new shadowed lights added on floor 4")
	assert_eq(MAP_LOOK._room_boxes.size(), 8, "map_look tracks room 407 plus rooms 401-406 and 408")

	# The 4 shadowed corridor lights near 407 and MapLookEastFill stay untouched.
	for light_name: String in SHADOWED_CORRIDOR:
		var lamp := floor4.get_node("Corridor/" + light_name) as OmniLight3D
		assert_true(lamp.shadow_enabled, light_name + " keeps shadow")
		assert_eq(lamp.light_cull_mask & LOOK.ROOM_LAYERS_MASK, LOOK.ROOM_LAYERS_MASK, light_name + " mask untouched")
		assert_true(is_equal_approx(lamp.light_size, 0.0), light_name + " light_size not raised")
	var east_fill := floor4.get_node_or_null("MapLookEastFill") as OmniLight3D
	assert_not_null(east_fill, "MapLookEastFill kept")
	if east_fill != null:
		assert_false(east_fill.shadow_enabled, "MapLookEastFill stays shadowless")
		assert_true(is_equal_approx(east_fill.omni_range, MAP_LOOK.EAST_FILL.omni_range), "MapLookEastFill range untouched")

	# Shadowless corridor lamps and WashroomLight do not expand into rooms and exclude room layers.
	for light_name: String in UNSHADOWED_CORRIDOR:
		var lamp := floor4.get_node("Corridor/" + light_name) as OmniLight3D
		assert_false(lamp.shadow_enabled, light_name + " stays shadowless")
		assert_true(lamp.omni_range <= 4.71, "%s clamped to avoid room expansion (%.2f)" % [light_name, lamp.omni_range])
		assert_eq(lamp.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, light_name + " excluded from room interior layers")
	var wash := floor4.get_node("Washroom/WashroomLight") as OmniLight3D
	assert_true(wash.omni_range <= 5.01, "WashroomLight clamped to avoid room expansion (%.2f)" % wash.omni_range)
	assert_eq(wash.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, "WashroomLight excluded from room interior layers")

	# Room 401 pilot: own layer (layer 13), shadowless fill lights, tulle nets, painted steel, shell overrides.
	var room401 := floor4.get_node("Rooms/Room401/Interior") as Node3D
	var layer401 := LOOK.room_layer("401")
	assert_eq(layer401, 1 << 12, "room 401 uses layer 13")
	var room_box := AABB(Vector3(6.1, 0.0, -6.925), Vector3(3.8, 3.0, 6.825))
	for light_name: String in ["MapLookRoomFillMain", "MapLookRoomFillBack", "MapLookRoomFillBath"]:
		var fill := room401.get_node_or_null(light_name) as OmniLight3D
		assert_not_null(fill, "room 401 has " + light_name)
		if fill == null:
			continue
		assert_false(fill.shadow_enabled, light_name + " casts no shadow")
		assert_true(is_equal_approx(fill.light_size, 0.0), light_name + " keeps light_size 0")
		assert_eq(fill.light_cull_mask, layer401, light_name + " lights room 401's layer only")
		assert_true(room_box.has_point(fill.position), "%s lies inside room 401 (%s)" % [light_name, fill.position])
		assert_true(fill.omni_range < 6.0, "%s stops before room 403 (%.2f)" % [light_name, fill.omni_range])
	var meshes_on_layer := 0
	var net_surfaces := 0
	var locker_surfaces := 0
	for mesh: MeshInstance3D in room401.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers, layer401, "room 401 interior mesh on layer 13: %s" % mesh.name)
		meshes_on_layer += 1
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var over := mesh.get_surface_override_material(surface)
			if over is ShaderMaterial and (over as ShaderMaterial).shader == LOOK.NET_SHADER:
				net_surfaces += 1
			var src := mesh.mesh.surface_get_material(surface)
			if src != null and src.resource_name in LOOK.PAINTED_STEEL and over is BaseMaterial3D:
				assert_true(is_equal_approx((over as BaseMaterial3D).metallic, LOOK.PAINTED_STEEL_METALLIC),
					"locker painted steel metallic")
				locker_surfaces += 1
	assert_true(meshes_on_layer >= 20, "room 401 meshes moved to layer 13 (%d)" % meshes_on_layer)
	assert_true(net_surfaces >= 4, "room 401 nets use tulle shader (%d)" % net_surfaces)
	assert_true(locker_surfaces >= 4, "room 401 lockers use painted steel (%d)" % locker_surfaces)

	# Shared F4* shell materials are not mutated in place (room 401 uses surface overrides).
	var shell := room401.get_node("Shell") as MeshInstance3D
	var shell_overridden := 0
	for surface in shell.mesh.get_surface_count():
		var src := shell.mesh.surface_get_material(surface) as ShaderMaterial
		if src != null and LOOK.SHELL_OVERRIDES.has(src.resource_name):
			var over := shell.get_surface_override_material(surface) as ShaderMaterial
			assert_not_null(over, "shell override for " + src.resource_name)
			assert_true(over != src, "shell override duplicates shared material " + src.resource_name)
			shell_overridden += 1
	assert_eq(shell_overridden, LOOK.SHELL_OVERRIDES.size(), "F4Wall, F4Ceiling and F4Floor overridden")

	# Room 407 keeps its approved R1 look and is untouched by floor4_look.gd.
	var room407 := floor4.get_node("Room407") as Node3D
	for mesh: MeshInstance3D in room407.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers & LOOK.ROOM_LAYERS_MASK, 0, "room 407 untouched by R2 layers: %s" % mesh.name)
	var tube407 := room407.get_node("Room407MainLight") as OmniLight3D
	assert_eq(tube407.light_color, ROOM407_LOOK.TUBE_LIGHT.light_color, "room 407 keeps R1 tube colour")
