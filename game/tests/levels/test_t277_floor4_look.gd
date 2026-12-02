extends TestCase
## T-277 (R2): floor 4 outside room 407 in the reference-picture look (scenes/levels/floor4/floor4_look.gd and
## rendering/map_look.gd's room-box clamp), behind MapLook's switch.
## Off: floor 4 stays as main. On: all rooms 401-406 and 408 get alternating layers (13/14) and balcony layer (15) with
## shadowless fill, washroom and corridor/duty-desk/backdrop get their looks, corridor/washroom lamps cannot bleed into
## rooms, no shadowed light is added, light_size is not raised, and room 407 stays as R1 approved.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const LOOK := preload("res://scenes/levels/floor4/floor4_look.gd")
const ROOM407_LOOK := preload("res://scenes/levels/room407/room407_look.gd")
const FLOOR4 := "res://scenes/levels/floor4/floor4.tscn"
const SHADOWED_CORRIDOR: Array[String] = ["CorridorLight_406", "CorridorLight_407", "CorridorLight_408", "CorridorLight_Desk"]
const UNSHADOWED_CORRIDOR: Array[String] = ["CorridorLight_401", "CorridorLight_402", "CorridorLight_403", "CorridorLight_404", "CorridorLight_405"]
const ALL_R2_LAYERS := LOOK.ROOM_LAYERS_MASK | LOOK.ROOM_BALCONY_LAYER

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
	assert_true(floor4.find_child("MapLook*", true, false) == null, "no look lamps or helpers when switch is off")
	for number: String in LOOK.ALL_ROOMS:
		var interior := floor4.get_node("Rooms/Room%s/Interior" % number) as Node3D
		for mesh: MeshInstance3D in interior.find_children("*", "MeshInstance3D", true, false):
			assert_eq(mesh.layers, 1, "room %s stays on layer 1: %s" % [number, mesh.name])
			for surface in mesh.get_surface_override_material_count():
				var mat := mesh.get_surface_override_material(surface) as ShaderMaterial
				assert_true(mat == null or mat.shader != LOOK.NET_SHADER, "room %s nets keep glTF weave when off" % number)
		var shell := interior.get_node("Shell") as MeshInstance3D
		for surface in shell.get_surface_override_material_count():
			assert_true(shell.get_surface_override_material(surface) == null, "room %s shell unmodified when off" % number)
		var outdoor := floor4.get_node("Rooms/Room%s/Outdoor" % number) as Node3D
		for mesh: MeshInstance3D in outdoor.find_children("*", "MeshInstance3D", true, false):
			assert_eq(mesh.layers & ALL_R2_LAYERS, 0, "room %s outdoor stays off R2 layers" % number)
	for light_name: String in UNSHADOWED_CORRIDOR:
		var lamp := floor4.get_node("Corridor/" + light_name) as OmniLight3D
		assert_false(lamp.shadow_enabled, light_name + " stays shadowless")
		assert_eq(lamp.light_cull_mask & LOOK.ROOM_LAYERS_MASK, LOOK.ROOM_LAYERS_MASK, light_name + " mask unchanged")
		assert_true(is_equal_approx(lamp.omni_range, 4.7), light_name + " keeps base range when off")
	var wash := floor4.get_node("Washroom/WashroomLight") as OmniLight3D
	assert_eq(wash.light_cull_mask & LOOK.ROOM_LAYERS_MASK, LOOK.ROOM_LAYERS_MASK, "washroom mask unchanged")
	assert_true(is_equal_approx(wash.omni_range, 5.0), "washroom range unchanged when off")
	assert_true(is_equal_approx(wash.light_energy, 1.2), "washroom energy unchanged when off")
	var desk := floor4.get_node("DutyDesk/DutyDeskLamp") as OmniLight3D
	assert_true(is_equal_approx(desk.light_energy, 0.6), "duty desk lamp energy unchanged when off")


func test_switch_on_covers_all_rooms_washroom_corridor_without_bleed_or_new_shadows() -> void:
	var plain: Node3D = await _spawn_floor4(false, false)
	var shadowed := _shadowed_lights(plain)
	plain.get_parent().queue_free()
	await wait_frames(2)

	var floor4: Node3D = await _spawn_floor4(true, true)
	assert_eq(_shadowed_lights(floor4), shadowed, "no new shadowed lights added anywhere on floor 4")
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

	# Shadowless corridor lamps do not expand into rooms and exclude room interior layers.
	for light_name: String in UNSHADOWED_CORRIDOR:
		var lamp := floor4.get_node("Corridor/" + light_name) as OmniLight3D
		assert_false(lamp.shadow_enabled, light_name + " stays shadowless")
		assert_true(lamp.omni_range <= 4.71, "%s clamped (%.2f)" % [light_name, lamp.omni_range])
		assert_eq(lamp.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, light_name + " excluded from room layers")

	# Shared washroom: cool non-glaring tube, synced shadowless fill, jade tiles & wet floor overrides.
	var wash := floor4.get_node("Washroom/WashroomLight") as OmniLight3D
	assert_false(wash.shadow_enabled, "WashroomLight stays shadowless")
	assert_true(is_equal_approx(wash.light_size, 0.0), "WashroomLight light_size not raised")
	assert_true(wash.omni_range <= 5.01, "WashroomLight range clamped")
	assert_eq(wash.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, "WashroomLight excluded from room layers")
	assert_eq(wash.light_color, LOOK.WASHROOM_LIGHT.light_color, "WashroomLight uses cool look colour")
	var wash_fill := floor4.get_node_or_null("Washroom/MapLookWashroomFill") as OmniLight3D
	assert_not_null(wash_fill, "washroom has shadowless bounce fill")
	if wash_fill != null:
		assert_false(wash_fill.shadow_enabled, "washroom fill shadowless")
		assert_true(is_equal_approx(wash_fill.light_size, 0.0), "washroom fill light_size 0")
		assert_eq(wash_fill.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, "washroom fill excluded from room layers")
		# Blackout sync: hiding WashroomLight turns off MapLookWashroomFill.
		wash.visible = false
		await wait_frames(2)
		assert_false(wash_fill.visible, "washroom fill turns off when WashroomLight is hidden")
		wash.visible = true
		await wait_frames(2)
		assert_true(wash_fill.visible, "washroom fill restores with WashroomLight")

	# Duty desk lamp and backdrop garden lamp pools.
	var desk := floor4.get_node("DutyDesk/DutyDeskLamp") as OmniLight3D
	assert_false(desk.shadow_enabled, "DutyDeskLamp stays shadowless")
	assert_true(is_equal_approx(desk.light_size, 0.0), "DutyDeskLamp light_size 0")
	assert_eq(desk.light_cull_mask & LOOK.ROOM_LAYERS_MASK, 0, "DutyDeskLamp excluded from room layers")
	assert_eq(desk.light_color, LOOK.DUTY_DESK_LAMP.light_color, "DutyDeskLamp warm look tint")
	var backdrop_lamps := floor4.get_node_or_null("Corridor/GardenBackdrop/MapLookBackdropLamps") as Node3D
	assert_not_null(backdrop_lamps, "Ch1-2 garden backdrop gets lamp pools")
	if backdrop_lamps != null:
		assert_eq(backdrop_lamps.get_child_count(), LOOK.BACKDROP_LAMP_POSITIONS.size(), "six backdrop garden pools")
		for lamp: OmniLight3D in backdrop_lamps.get_children():
			assert_false(lamp.shadow_enabled, "backdrop pool shadowless")
			assert_true(is_equal_approx(lamp.light_size, 0.0), "backdrop pool light_size 0")
			assert_eq(lamp.light_cull_mask, MAP_LOOK.BACKDROP_LAYER, "backdrop pool lights backdrop layer only")

	# All 7 rooms (401-406 and 408): alternating layers 13/14, balcony layer 15, shadowless fill, nets, steel, shell.
	var rooms_node := floor4.get_node("Rooms") as Node3D
	var data: Dictionary = rooms_node.get("_data")
	var total_nets := 0
	var total_lockers := 0
	for number: String in LOOK.ALL_ROOMS:
		var layout: Dictionary = data.rooms[number].layout
		var x0 := float(layout.x0)
		var x1 := float(layout.x1)
		var room_box := AABB(Vector3(x0, 0.0, -6.925), Vector3(x1 - x0, 3.0, 6.825))
		var expected_layer := LOOK.ROOM_LAYER_ODD if (number == "408" or number.to_int() % 2 == 1) else LOOK.ROOM_LAYER_EVEN
		assert_eq(LOOK.room_layer(number), expected_layer, "room %s layer parity" % number)
		var room := rooms_node.get_node("Room" + number) as Node3D
		var interior := room.get_node("Interior") as Node3D
		var max_same_layer_reach := 14.0 if number == "408" else 6.0
		for light_name: String in ["MapLookRoomFillMain", "MapLookRoomFillBack", "MapLookRoomFillBath"]:
			var fill := interior.get_node_or_null(light_name) as OmniLight3D
			assert_not_null(fill, "room %s has %s" % [number, light_name])
			if fill == null:
				continue
			assert_false(fill.shadow_enabled, "%s %s casts no shadow" % [number, light_name])
			assert_true(is_equal_approx(fill.light_size, 0.0), "%s %s keeps light_size 0" % [number, light_name])
			assert_eq(fill.light_cull_mask, expected_layer, "%s %s lights its room layer only" % [number, light_name])
			assert_true(room_box.has_point(fill.position), "%s %s inside room (%s)" % [number, light_name, fill.position])
			assert_true(fill.omni_range < max_same_layer_reach, "%s %s clear of next same-layer room" % [number, light_name])
		var balcony_light := room.get_node_or_null("Outdoor/Props/MapLookBalconyNight") as OmniLight3D
		assert_not_null(balcony_light, "room %s has balcony night light" % number)
		if balcony_light != null:
			assert_false(balcony_light.shadow_enabled, "room %s balcony light shadowless" % number)
			assert_true(is_equal_approx(balcony_light.light_size, 0.0), "room %s balcony light_size 0" % number)
			assert_eq(balcony_light.light_cull_mask, LOOK.ROOM_BALCONY_LAYER, "room %s balcony layer 15 only" % number)
			assert_true(balcony_light.position.z < -7.075, "room %s balcony light on balcony" % number)
		for mesh: MeshInstance3D in interior.find_children("*", "MeshInstance3D", true, false):
			assert_eq(mesh.layers, expected_layer, "room %s interior mesh layer: %s" % [number, mesh.name])
			if mesh.mesh == null:
				continue
			for surface in mesh.mesh.get_surface_count():
				var over := mesh.get_surface_override_material(surface)
				if over is ShaderMaterial and (over as ShaderMaterial).shader == LOOK.NET_SHADER:
					total_nets += 1
				var src := mesh.mesh.surface_get_material(surface)
				if src != null and src.resource_name in LOOK.PAINTED_STEEL and over is BaseMaterial3D:
					assert_true(is_equal_approx((over as BaseMaterial3D).metallic, LOOK.PAINTED_STEEL_METALLIC),
						"room %s locker painted steel" % number)
					total_lockers += 1
		var balcony_door := room.get_node("Outdoor/BalconyDoor") as Node3D
		for mesh: MeshInstance3D in balcony_door.find_children("*", "MeshInstance3D", true, false):
			assert_true((mesh.layers & expected_layer) != 0 and (mesh.layers & LOOK.ROOM_BALCONY_LAYER) != 0,
				"room %s balcony door on both room and balcony layers" % number)
		var shell := interior.get_node("Shell") as MeshInstance3D
		var overridden := 0
		for surface in shell.mesh.get_surface_count():
			var src := shell.mesh.surface_get_material(surface) as ShaderMaterial
			if src != null and LOOK.SHELL_OVERRIDES.has(src.resource_name):
				var over := shell.get_surface_override_material(surface) as ShaderMaterial
				assert_not_null(over, "room %s shell override %s" % [number, src.resource_name])
				assert_true(over != src, "room %s shell override duplicates shared %s" % [number, src.resource_name])
				overridden += 1
		assert_eq(overridden, LOOK.SHELL_OVERRIDES.size(), "room %s overrides all F4* shell surfaces" % number)
	assert_true(total_nets >= 20, "all rooms with nets use tulle shader (%d surfaces)" % total_nets)
	assert_true(total_lockers >= 20, "all rooms lockers use painted steel (%d surfaces)" % total_lockers)

	# Room 407 keeps its approved R1 look and is untouched by R2 layers (13-15).
	var room407 := floor4.get_node("Room407") as Node3D
	for mesh: MeshInstance3D in room407.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers & ALL_R2_LAYERS, 0, "room 407 untouched by R2 layers: %s" % mesh.name)
	var tube407 := room407.get_node("Room407MainLight") as OmniLight3D
	assert_eq(tube407.light_color, ROOM407_LOOK.TUBE_LIGHT.light_color, "room 407 keeps R1 tube colour")
