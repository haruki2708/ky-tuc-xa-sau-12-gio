extends TestCase
## T-274 (R1): room 407 in the look of the reference pictures (scenes/levels/room407/room407_look.gd), behind MapLook's
## switch. Off: the room is the approved one. On: its own lighting values, no new shadowed light, chapter 4's mess is
## drawn only.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const LOOK := preload("res://scenes/levels/room407/room407_look.gd")
const ROOM := "res://scenes/levels/floor4/room_407.tscn"
var fixture: Node3D
var _was_on := false
var _was_read := false


func before_each() -> void:
	_was_on = MAP_LOOK.enabled
	_was_read = MAP_LOOK._args_read
	fixture = Node3D.new()
	tree.root.add_child(fixture)


func after_each() -> void:
	fixture.queue_free()
	MAP_LOOK.enabled = _was_on
	MAP_LOOK._args_read = _was_read
	await wait_frames(3)


func _room(look: bool) -> Node3D:
	MAP_LOOK.enabled = look
	MAP_LOOK._args_read = true
	var room := (load(ROOM) as PackedScene).instantiate() as Node3D
	fixture.add_child(room)
	await wait_frames(3)
	return room


func _shadowed_lights(room: Node3D) -> Array[String]:
	var names: Array[String] = []
	for light: Light3D in room.find_children("*", "Light3D", true, false):
		if light.shadow_enabled:
			names.append(String(room.get_path_to(light)))
	names.sort()
	return names


func test_switch_off_leaves_the_room_as_it_was() -> void:
	var room: Node3D = await _room(false)
	var tube := room.get_node("Room407MainLight") as OmniLight3D
	assert_eq(tube.light_color, room.TUBE_LIGHT.light_color, "the tube keeps its approved colour")
	assert_eq(tube.omni_attenuation, 1.0, "and its fall-off")
	assert_true(is_equal_approx((room.get_node("Extension/BathLight") as Light3D).light_energy, room.NIGHT_LIGHTS["Extension/BathLight"]), "bath bulb")
	assert_true(room.find_child("MapLook*", true, false) == null, "no look lamps or mess")
	for mesh: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers & LOOK.BALCONY_LAYER, 0, "nothing on the balcony layer: %s" % mesh.name)
		for surface in mesh.get_surface_override_material_count():
			var material := mesh.get_surface_override_material(surface) as ShaderMaterial
			assert_true(material == null or material.shader != LOOK.NET_SHADER, "the nets keep their glTF weave")
	var wall := Room407Furnish.shell_material("ShellWall")
	assert_eq(wall.get_shader_parameter("stain_strength"), Room407Furnish.SHELL_LOOKS.ShellWall.stain_strength, "shell as built")


func test_switch_on_gives_the_room_its_look_without_new_shadowed_lights() -> void:
	var plain: Node3D = await _room(false)
	var shadowed := _shadowed_lights(plain)
	plain.free()
	var original := Room407Furnish.shell_material("ShellWall")
	var stain: float = original.get_shader_parameter("stain_strength")
	var room: Node3D = await _room(true)
	assert_eq(_shadowed_lights(room), shadowed, "the same shadowed lights as with the switch off")
	var tube := room.get_node("Room407MainLight") as OmniLight3D
	assert_eq(tube.light_color, LOOK.TUBE_LIGHT.light_color, "the look colour of the tube")
	assert_eq(tube.light_size, room.TUBE_LIGHT.light_size, "its size is not raised")
	for light_name: String in ["MapLookBalconyNight", "MapLookBalconySpillEast", "MapLookBalconySpillWest"]:
		var lamp := room.get_node(light_name) as OmniLight3D
		assert_false(lamp.shadow_enabled, "%s casts no shadow" % light_name)
		assert_eq(lamp.light_cull_mask, LOOK.BALCONY_LAYER, "%s lights the balcony only" % light_name)
		assert_true(LOOK.BALCONY.has_point(lamp.position), "%s is on the balcony" % light_name)
	var on_layer := 0
	var to_room := room.global_transform.affine_inverse()
	for mesh: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if mesh.layers & LOOK.BALCONY_LAYER:
			on_layer += 1
			var centre: Vector3 = (to_room * mesh.global_transform * mesh.get_aabb()).get_center()
			assert_true(centre.z < -6.99, "only what is out on the balcony is on its layer: %s" % mesh.name)
	assert_true(on_layer >= 10, "the balcony shell and washing are on the layer (%d)" % on_layer)
	var nets := 0
	for prop_name: String in LOOK.NET_PROPS:
		var prop := room.find_child(prop_name, true, false)
		for mesh: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_surface_override_material(surface) as ShaderMaterial
				if material != null and material.shader == LOOK.NET_SHADER:
					nets += 1
	assert_true(nets >= 4, "the weave of each net has the tulle shader (%d surfaces)" % nets)
	var walls := 0
	for mesh: MeshInstance3D in room.get_node("Furnished/architecture").find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i).resource_name == "ShellWall":
				walls += 1
				var wall := mesh.get_active_material(i) as ShaderMaterial
				assert_eq(wall.get_shader_parameter("stain_strength"), LOOK.SHELL.ShellWall.stain_strength, "worn shell")
	assert_true(walls > 0, "checked the visible walls")
	assert_eq(original.get_shader_parameter("stain_strength"), stain, "shared shell unchanged")
	# The level of the tube drives the bounce, the bathroom bulb and the balcony spill.
	assert_true(is_equal_approx(LOOK.tube_level(tube), 0.0), "tube off")
	tube.visible = true
	tube.light_energy = float(tube.get("flicker_energy"))
	assert_true(is_equal_approx(LOOK.tube_level(tube), 1.0), "tube lit")
	var lit := LOOK.environment(room.ROOM_ENVIRONMENT, 1.0)
	assert_true(is_equal_approx(lit.ambient_light_energy, LOOK.TUBE_BOUNCE.ambient_light_energy), "the bounce at full tube")
	assert_eq(LOOK.environment(room.ROOM_ENVIRONMENT, 0.0), room.ROOM_ENVIRONMENT, "the dark room is the approved one (D-113)")
	await wait_frames(2)
	assert_true(is_equal_approx((room.get_node("Extension/BathLight") as Light3D).light_energy, LOOK.BATH_LIT), "bath bulb lit with the tube")
	assert_true(is_equal_approx((room.get_node("MapLookBalconySpillEast") as Light3D).light_energy, LOOK.BALCONY_SPILL_LIT), "spill lit with the tube")
	tube.visible = false
	await wait_frames(2)
	assert_true(is_equal_approx((room.get_node("Extension/BathLight") as Light3D).light_energy, room.NIGHT_LIGHTS["Extension/BathLight"]), "and off with it")
	assert_true(is_equal_approx((room.get_node("MapLookBalconySpillWest") as Light3D).light_energy, 0.0), "spill off with the tube")


func test_chapter4_mess_is_drawn_only_and_clear_of_the_play_spots() -> void:
	var room: Node3D = await _room(false)
	var holder: Node3D = LOOK.ch4_mess(room)
	assert_eq(holder.get_child_count(), LOOK.CH4_MESS.size(), "one model per row")
	assert_eq(holder.find_children("*", "CollisionObject3D", true, false).size(), 0, "no colliders")
	assert_eq(holder.find_children("*", "Light3D", true, false).size(), 0, "no lights")
	# Room407 space, on the floor (x0, x1, z0, z1): where chapter 4 throws the bedding (slat_visual.gd LANDING with the
	# sizes of the things), the floor mat, the swing of the door.
	var keep_clear := {"the bedding of bed 1": [1.6, 2.45, -4.17, -2.23], "the bedding of bed 2": [2.59, 5.05, -1.55, -0.69],
		"the bedding of bed 4": [6.0, 6.85, -3.6, -1.65], "floor mat": [2.49, 3.92, -3.42, -1.58], "door swing": [1.4, 2.6, -1.1, 0.0]}
	for model: Node3D in holder.get_children():
		var box := AABB()
		var first := true
		for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			var part: AABB = room.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
			box = part if first else box.merge(part)
			first = false
		assert_true(box.position.y > -0.02 and box.end.y < 0.35, "%s lies low on the floor (%.2f..%.2f)" % [model.name, box.position.y, box.end.y])
		assert_true(box.position.x > 0.1 and box.end.x < 7.9 and box.position.z > -6.9 and box.end.z < 0.0, "%s is inside the room" % model.name)
		for spot: String in keep_clear:
			var r: Array = keep_clear[spot]
			var apart: bool = box.end.x <= r[0] or box.position.x >= r[1] or box.end.z <= r[2] or box.position.z >= r[3]
			assert_true(apart, "%s is clear of %s" % [model.name, spot])
