extends TestCase
## T-283: the actual launch mode, the lobby door and the R3/R6/R7 boundaries.
## Run the same tests without an argument and with --look=0 and --look=1.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const BUILDING := preload("res://scenes/levels/campus/building_b.tscn")
const DOORS := {
	# [outside, inside], less than CAMERA_JUMP apart.
	"lobby": [Vector3(19.25, -8.3, 4.8), Vector3(19.25, -8.3, 3.0)],
	"canteen front": [Vector3(190, -8.3, 19.0), Vector3(190, -8.3, 20.8)],
	"canteen west": [Vector3(169, -8.3, 40.5), Vector3(171, -8.3, 40.5)],
	"store": [Vector3(201.5, -8.3, 53), Vector3(201.5, -8.3, 51)],
	"library": [Vector3(65, -8.3, 226), Vector3(65, -8.3, 224.2)],
}

var fixture: Node3D
var was_on: bool


func before_each() -> void:
	was_on = MAP_LOOK.is_on()
	fixture = Node3D.new()


func after_each() -> void:
	fixture.queue_free()
	await wait_frames(2)
	MAP_LOOK.enabled = was_on


func test_launch_mode_reaches_the_lobby_door_and_props() -> void:
	var expected := not OS.get_cmdline_user_args().has("--look=0")
	assert_eq(MAP_LOOK.is_on(), expected, "R9 is the default")
	var campus := Node3D.new()
	campus.name = "Campus"
	var building := BUILDING.instantiate() as Node3D
	campus.add_child(building)
	fixture.add_child(campus)
	fixture.add_child(MAP_LOOK.new())
	tree.root.add_child(fixture)
	assert_eq(building.has_node("MapLookProps"), expected, "T-281")
	var door := building.get_node("MainDoor") as Node3D
	var chain := door.get_node("Chains/Model") as Node3D
	assert_eq(chain.position, Vector3(0.02, 0.16, 0) if expected else Vector3.ZERO)
	assert_true(chain.find_children("*", "CollisionObject3D", true, false).is_empty())
	for path: String in ["Leaf/Model/LeafA", "LeafB/Model/LeafB"]:
		var mesh := door.get_node(path) as MeshInstance3D
		var found := false
		for i in mesh.mesh.get_surface_count():
			var original := mesh.mesh.surface_get_material(i) as StandardMaterial3D
			if original == null or original.resource_name != "W2Glass":
				continue
			found = true
			var glass := mesh.get_active_material(i) as StandardMaterial3D
			assert_true(is_equal_approx(original.albedo_color.a, 0.25), "shared glass unchanged")
			assert_eq(glass != original, expected, path)
			assert_true(is_equal_approx(glass.albedo_color.a, 0.105 if expected else 0.25))
		assert_true(found, path + " glass")
	door.get_node("Chains").hide()
	door.call("set_open", true)
	assert_false(chain.is_visible_in_tree(), "unchaining still removes the whole model")
	assert_eq(door.get_node("Leaf").collision_layer, 0, "open passage")


func test_library_print_keeps_its_art_and_shared_finish() -> void:
	var library := (load("res://scenes/levels/library/library.tscn") as PackedScene).instantiate()
	fixture.add_child(library)
	tree.root.add_child(fixture)
	var mesh := library.get_node("Real/Map/MapPrint") as MeshInstance3D
	var found := false
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		if source == null or source.resource_name != "W8MapPrint":
			continue
		found = true
		var paper := mesh.get_active_material(i) as StandardMaterial3D
		assert_eq(paper.albedo_texture, source.albedo_texture)
		assert_true(is_equal_approx(source.roughness, 0.5))
		assert_eq(paper != source, was_on)
		assert_true(is_equal_approx(paper.roughness, 0.95 if was_on else 0.5))
	assert_true(found, "the printed map")


func test_thresholds_blend_both_ways_and_chapter_four_hall_is_indoors() -> void:
	MAP_LOOK.enabled = true
	var campus := Node3D.new()
	campus.name = "Campus"
	fixture.add_child(campus)
	var dawn := DirectionalLight3D.new()
	dawn.light_energy = 1.0
	campus.add_child(dawn)
	# Use the real floor's Room407 transform for the R1 exception inside R3.
	var floor4 := (load("res://scenes/levels/floor4/floor4.tscn") as PackedScene).instantiate()
	floor4.get_node("Environment").environment = null
	fixture.add_child(floor4)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	fixture.add_child(world)
	var camera := Camera3D.new()
	fixture.add_child(camera)
	var torch := SpotLight3D.new()
	torch.name = "Flashlight"
	torch.spot_range = 12.0
	torch.light_energy = 1.5
	torch.spot_angle = 28.0
	camera.add_child(torch)
	var look := MAP_LOOK.new()
	fixture.add_child(look)
	tree.root.add_child(fixture)
	camera.make_current()
	# Step the same camera deterministically, independently of the test machine's frame time.
	look.set_process(false)
	for label: String in DOORS:
		var pair: Array = DOORS[label]
		camera.position = pair[0]
		look._process(0.6)
		_check_light(world, torch, 0.78, 20.0, label)
		camera.position = pair[1]
		look._process(0.3)
		_check_light(world, torch, 0.52, 16.0, label)
		look._process(0.3)
		_check_light(world, torch, 0.26, 12.0, label)
		camera.position = pair[0]
		look._process(0.3)
		_check_light(world, torch, 0.52, 16.0, label)
		look._process(0.3)
		_check_light(world, torch, 0.78, 20.0, label)
	camera.position = Vector3(31, 1.6, 2.6)
	look._process(0.01)
	_check_light(world, torch, 0.26, 12.0, "ch4_07 at the corridor door")
	assert_true(is_equal_approx(dawn.light_energy, 0.12))
	camera.position = Vector3(32, 1.6, -0.35)
	look._process(0.6)
	assert_true(is_equal_approx(dawn.light_energy, 1.0), "ch4_01 keeps the R1 lighting")
	camera.position = Vector3(31, 1.6, 2.6)
	look._process(0.6)
	_check_light(world, torch, 0.26, 12.0, "return to the corridor")


func _check_light(world: WorldEnvironment, torch: SpotLight3D, ambient: float, reach: float, label: String) -> void:
	assert_true(is_equal_approx(world.environment.ambient_light_energy, ambient), label + " ambient")
	assert_true(is_equal_approx(torch.spot_range, reach), label + " beam")
