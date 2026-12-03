extends TestCase
## T-278 (R3): building B in the look of the reference pictures, behind MapLook's switch: the insides of the campus
## buildings dark at night (MapLook INTERIORS), the phone's own torch beam indoors (D-207), the rebuilt rubble piles
## (scenes/levels/campus/building_b_look.gd), the look values of the wave-1 and wave-2 materials.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const LOOK := preload("res://scenes/levels/campus/building_b_look.gd")
const MATERIALS := "res://assets/models/graphics_pilot/realistic_map/"
const OUTSIDE := Vector3(120, -8.2, 60)
const INSIDE := Vector3(20, -8.25, 1.5)
## A pile is one hero prop seen in one place: this many triangles at most.
const PILE_BUDGET := 60000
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


## A campus-world scene with only what MapLook's interior lighting needs: the world, Dawn, a camera with the phone torch.
func _campus(look: bool) -> Dictionary:
	MAP_LOOK.enabled = look
	MAP_LOOK._args_read = true
	var scene := Node3D.new()
	var campus := Node3D.new()
	campus.name = "Campus"
	scene.add_child(campus)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_energy = 0.4
	scene.add_child(world)
	var dawn := DirectionalLight3D.new()
	dawn.name = "Dawn"
	dawn.light_energy = 0.65
	campus.add_child(dawn)
	var camera := Camera3D.new()
	scene.add_child(camera)
	var torch := SpotLight3D.new()
	torch.name = "Flashlight"
	torch.light_energy = 1.5
	torch.spot_angle = 28.0
	torch.spot_range = 12.0
	camera.add_child(torch)
	var look_node := MAP_LOOK.new()
	scene.add_child(look_node)
	scene.move_child(look_node, 0)
	fixture.add_child(scene)
	camera.global_position = OUTSIDE
	camera.make_current()
	await wait_frames(3)
	return {"scene": scene, "world": world, "dawn": dawn, "camera": camera, "torch": torch}


func test_switch_off_leaves_the_campus_light_and_the_torch_alone() -> void:
	var rig: Dictionary = await _campus(false)
	(rig.camera as Camera3D).global_position = INSIDE
	await wait_frames(3)
	assert_true(is_equal_approx((rig.world as WorldEnvironment).environment.ambient_light_energy, 0.4), "ambient as the scene has it")
	assert_true(is_equal_approx((rig.dawn as Light3D).light_energy, 0.65), "Dawn as the scene has it")
	assert_true(is_equal_approx((rig.torch as SpotLight3D).spot_range, 12.0), "the torch as the scene has it")
	assert_true((rig.scene as Node).find_child("MapLook*", true, false) == null, "nothing of the look in the scene")


func test_inside_a_building_the_campus_goes_dark_and_the_torch_is_the_phone_beam() -> void:
	var rig: Dictionary = await _campus(true)
	var world := rig.world as WorldEnvironment
	var dawn := rig.dawn as DirectionalLight3D
	var torch := rig.torch as SpotLight3D
	var camera := rig.camera as Camera3D
	var open_ambient := float(MAP_LOOK.WORLDS.campus.ambient_light_energy)
	var open_dawn := 0.65 * MAP_LOOK.DAWN_ENERGY
	assert_true(is_equal_approx(world.environment.ambient_light_energy, open_ambient), "in the open: the campus ambient")
	assert_true(is_equal_approx(dawn.light_energy, open_dawn), "in the open: Dawn")
	assert_true(is_equal_approx(torch.spot_range, float(MAP_LOOK.TORCH.spot_range)), "in the open: the outdoor torch (R4)")
	assert_true(is_equal_approx(torch.light_energy, float(MAP_LOOK.TORCH.light_energy)), "in the open: its energy")
	assert_true(MAP_LOOK.INTERIORS[0].has_point(INSIDE) and not MAP_LOOK.INTERIORS[0].has_point(OUTSIDE), "the test spots")
	camera.global_position = INSIDE
	await wait_frames(2)
	assert_true(is_equal_approx(world.environment.ambient_light_energy, MAP_LOOK.INTERIOR_AMBIENT), "inside: dark (a placed camera does not blend)")
	assert_true(is_equal_approx(dawn.light_energy, open_dawn * MAP_LOOK.INTERIOR_DAWN), "inside: Dawn nearly off")
	assert_true(is_equal_approx(torch.spot_range, 12.0) and is_equal_approx(torch.light_energy, 1.5) and is_equal_approx(torch.spot_angle, 28.0),
		"inside: the phone's own beam (D-207)")
	assert_eq(torch.light_color, MAP_LOOK.TORCH.light_color, "with the warm colour of the look")
	# Walking out of the door: a blend, not a jump.
	camera.global_position = INSIDE + Vector3(0, 0, 2.4)
	await wait_frames(2)
	var blending := world.environment.ambient_light_energy
	assert_true(blending > MAP_LOOK.INTERIOR_AMBIENT and blending < open_ambient, "one step outside: on the way to the campus ambient (%.2f)" % blending)
	camera.global_position = OUTSIDE
	await wait_frames(2)
	assert_true(is_equal_approx(world.environment.ambient_light_energy, open_ambient), "placed outside: the campus ambient again")
	assert_true(is_equal_approx(dawn.light_energy, open_dawn), "and Dawn")
	assert_true(is_equal_approx(torch.spot_range, float(MAP_LOOK.TORCH.spot_range)), "and the outdoor torch")


func test_rubble_piles_stand_in_for_the_low_polygon_ones_without_colliders() -> void:
	var building := Node3D.new()
	fixture.add_child(building)
	for row: Array in LOOK.PILES:
		var holder := building.get_node_or_null(row[0]) as Node3D
		if holder == null:
			var parts: PackedStringArray = String(row[0]).split("/")
			var stairs_name := parts[0]
			if not building.has_node(stairs_name):
				var stairs := Node3D.new()
				stairs.name = stairs_name
				building.add_child(stairs)
			var model := (load(LOOK.WAVE1 + String(row[2]).split("_")[0] + "_stairs.glb") as PackedScene).instantiate() as Node3D
			model.name = parts[1]
			building.get_node(stairs_name).add_child(model)
	LOOK.apply(building)
	for row: Array in LOOK.PILES:
		var stairs := building.get_node(row[0]) as Node3D
		var old := stairs.find_child(row[1], true, false) as Node3D
		assert_false(old.visible, "%s/%s is hidden" % [row[0], row[1]])
		var pile := old.get_parent().get_node_or_null(LOOK.PILE_PREFIX + String(row[1])) as Node3D
		assert_true(pile != null, "%s has its look pile beside the node it replaces" % row[0])
		if pile == null:
			continue
		assert_eq(pile.find_children("*", "CollisionObject3D", true, false).size(), 0, "drawn only")
		var triangles := 0
		var concrete := 0
		for mesh: MeshInstance3D in pile.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var count: int = (mesh.mesh as ArrayMesh).surface_get_array_index_len(surface) / 3
				triangles += count
				var material := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
				if material != null and material.resource_name == "W1RubbleLook":
					concrete += count
					assert_true(material.albedo_texture != null and material.normal_texture != null, "broken concrete has its drawn textures")
		assert_true(concrete > 5000, "%s: most of the pile is broken concrete (%d)" % [row[2], concrete])
		assert_true(triangles <= PILE_BUDGET, "%s within budget (%d)" % [row[2], triangles])
		# The pile keeps the place and bulk of the one it replaces (the scene's colliders were fitted to that).
		var was := (old as MeshInstance3D).get_aabb() if old is MeshInstance3D else AABB()
		var now := AABB()
		var first := true
		for mesh: MeshInstance3D in pile.find_children("*", "MeshInstance3D", true, false):
			var box: AABB = pile.transform * mesh.transform * mesh.get_aabb()
			now = box if first else now.merge(box)
			first = false
		if was.has_volume():
			assert_true(now.grow(0.8).encloses(was) and was.grow(0.8).encloses(now), "%s fills the same space" % row[2])


func test_look_values_are_only_on_the_look_uniforms() -> void:
	for path: String in ["wave1/materials/W1StairDado.tres", "wave2/materials/W2HallDado.tres"]:
		var dado := load(MATERIALS + path) as ShaderMaterial
		assert_true(float(dado.get_shader_parameter("look_chips")) > 0.0, "%s: chipped paint with the look" % path)
		var tint: Color = dado.get_shader_parameter("look_tint")
		assert_true(tint.g > tint.r * 1.5 and tint.g > tint.b, "%s: a deep green over its own paint" % path)
		assert_eq(dado.get_shader_parameter("base_tint"), Color(0.6, 0.7, 0.68, 1), "%s: its own paint is not touched" % path)
	for path: String in ["wave1/materials/W1Terrazzo.tres", "wave2/materials/W2HallFloor.tres"]:
		var floor_material := load(MATERIALS + path) as ShaderMaterial
		assert_true(float(floor_material.get_shader_parameter("look_lift")) < 0.0, "%s: darker with the look" % path)
		assert_true(float(floor_material.get_shader_parameter("look_dry")) > 0.0, "%s: a soft sheen, not a mirror" % path)
	var shader := (load("res://rendering/room407_shell.gdshader") as Shader).code
	for line: String in ["albedo = mix(albedo, albedo * look_tint, look_age);", "look_chips * look_age > 0.0", "look_wet * (1.0 - look_dry)"]:
		assert_true(shader.contains(line), "the shell shader gates '%s' on the look" % line)
