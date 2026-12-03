extends TestCase
## T-279 (R6): the canteen, kitchen and store in the look of the reference pictures, behind MapLook's switch: two
## INTERIORS boxes (dark inside, the phone's own torch beam, D-207), a short lamp under each of the hall's 20 tube
## battens in place of its three long ones (scenes/levels/campus/canteen_look.gd), the look values of the wave-6
## materials.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const LOOK := preload("res://scenes/levels/campus/canteen_look.gd")
const MATERIALS := "res://assets/models/graphics_pilot/realistic_map/wave6/materials/"
## The capture views of build/graphics/anh_gpt/16_nha_an (capture_atlas.gd): their eyes inside and outside.
const EYES_INSIDE: Array[Vector3] = [Vector3(190, -8.3, 20.8), Vector3(177.5, -8.3, 34.2), Vector3(180.5, -8.3, 38.6),
	Vector3(184, -8.3, 40.2), Vector3(172.6, -8.3, 29.8), Vector3(201.5, -8.3, 31.5), Vector3(192, -8.3, 44.6),
	Vector3(202, -8.3, 44.4), Vector3(201.5, -8.3, 50.8)]
const EYES_OUTSIDE: Array[Vector3] = [Vector3(190, -8.3, 8.0), Vector3(176.5, -8.3, 12.5), Vector3(202.5, -8.3, 59.0),
	Vector3(216.5, -8.3, 14.0), Vector3(173.5, -8.3, 58.5), Vector3(167.2, -8.3, 14.5),
	# The strip behind the hall's west part, between the hall and the outdoor back yard.
	Vector3(178, -8.3, 48)]
const KITCHEN_FLOOR := Vector3(192, -10.0, 48)
const STORE_FLOOR := Vector3(204, -10.0, 48)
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


func _inside(at: Vector3) -> bool:
	for box: AABB in MAP_LOOK.INTERIORS:
		if box.has_point(at):
			return true
	return false


## A campus-world scene with what MapLook needs here: the world, a canteen with its three lamps, a camera and torch.
func _campus(look: bool) -> Dictionary:
	MAP_LOOK.enabled = look
	MAP_LOOK._args_read = true
	var scene := Node3D.new()
	var campus := Node3D.new()
	campus.name = "Campus"
	scene.add_child(campus)
	var canteen := Node3D.new()
	canteen.name = "Canteen"
	campus.add_child(canteen)
	for lamp_name: StringName in LOOK.OLD_LAMPS:
		var lamp := OmniLight3D.new()
		lamp.name = lamp_name
		lamp.omni_range = 19.0
		lamp.light_energy = 1.1
		lamp.light_color = Color(0.64, 0.69, 0.54)
		canteen.add_child(lamp)
		lamp.position = Vector3(190, -6.3, float(String(lamp_name).trim_prefix("CeilingLight").to_int()))
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_energy = 0.4
	scene.add_child(world)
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
	camera.global_position = EYES_OUTSIDE[0]
	camera.make_current()
	await wait_frames(3)
	return {"scene": scene, "canteen": canteen, "world": world, "camera": camera, "torch": torch}


func test_the_canteen_boxes_hold_its_insides_and_not_its_grounds() -> void:
	for at: Vector3 in EYES_INSIDE:
		assert_true(_inside(at), "inside the canteen: %s" % at)
	for at: Vector3 in EYES_OUTSIDE:
		assert_false(_inside(at), "outdoors: %s" % at)
	assert_true(_inside(KITCHEN_FLOOR + Vector3.UP) and _inside(STORE_FLOOR + Vector3.UP), "the kitchen and the store")


func test_switch_off_leaves_the_canteen_lamps_alone() -> void:
	var rig: Dictionary = await _campus(false)
	var canteen := rig.canteen as Node3D
	for lamp_name: StringName in LOOK.OLD_LAMPS:
		var lamp := canteen.get_node(NodePath(lamp_name)) as OmniLight3D
		assert_true(lamp.visible and is_equal_approx(lamp.omni_range, 19.0), "%s as the scene has it" % lamp_name)
	assert_true(canteen.get_node_or_null(LOOK.HOLDER) == null, "no lamps of the look")
	(rig.camera as Camera3D).global_position = EYES_INSIDE[0]
	await wait_frames(3)
	assert_true(is_equal_approx((rig.world as WorldEnvironment).environment.ambient_light_energy, 0.4), "ambient as the scene has it")


func test_with_the_look_a_short_lamp_under_each_batten_and_the_hall_dark_between() -> void:
	var rig: Dictionary = await _campus(true)
	var canteen := rig.canteen as Node3D
	for lamp_name: StringName in LOOK.OLD_LAMPS:
		assert_false((canteen.get_node(NodePath(lamp_name)) as Light3D).visible, "%s hidden" % lamp_name)
	var holder := canteen.get_node_or_null(LOOK.HOLDER)
	assert_true(holder != null, "the look's lamps")
	if holder == null:
		return
	var lamps := holder.get_children()
	assert_eq(lamps.size(), LOOK.TUBE_X.size() * LOOK.TUBE_Z.size(), "one lamp per batten")
	for node: Node in lamps:
		var lamp := node as OmniLight3D
		assert_true(lamp.has_meta(&"map_look"), "%s: tune_light leaves it as it is" % lamp.name)
		assert_false(lamp.shadow_enabled, "%s: no shadow" % lamp.name)
		assert_true(MAP_LOOK.INTERIORS[1].has_point(lamp.global_position), "%s: in the hall" % lamp.name)
		assert_true(lamp.omni_range < 8.0, "%s: a short lamp (%.1f m)" % [lamp.name, lamp.omni_range])
		# The kitchen and the store keep the interior night: no lamp of the hall reaches their floors' middle.
		for room: Vector3 in [KITCHEN_FLOOR, STORE_FLOOR]:
			assert_true(lamp.global_position.distance_to(room) > lamp.omni_range, "%s does not reach %s" % [lamp.name, room])
	# Inside the hall: the interior night and the phone's own beam (D-207), as in building B.
	var camera := rig.camera as Camera3D
	camera.global_position = EYES_INSIDE[6]
	await wait_frames(2)
	assert_true(is_equal_approx((rig.world as WorldEnvironment).environment.ambient_light_energy, MAP_LOOK.INTERIOR_AMBIENT), "the kitchen: dark")
	var torch := rig.torch as SpotLight3D
	assert_true(is_equal_approx(torch.spot_range, 12.0) and is_equal_approx(torch.light_energy, 1.5), "the kitchen: the phone's own beam")
	camera.global_position = EYES_OUTSIDE[2]
	await wait_frames(2)
	assert_true(is_equal_approx(torch.spot_range, float(MAP_LOOK.TORCH.spot_range)), "out of the back door: the outdoor torch")


func test_look_values_are_only_on_the_look_uniforms() -> void:
	var kitchen := load(MATERIALS + "W6KitchenFloor.tres") as ShaderMaterial
	assert_true(float(kitchen.get_shader_parameter("look_dry")) > 0.0, "kitchen and store floor: a soft sheen, not a mirror")
	assert_true(float(kitchen.get_shader_parameter("look_lift")) > 0.0, "kitchen and store floor: lighter with the look")
	assert_eq(kitchen.get_shader_parameter("base_tint"), Color(0.954, 1.144, 1.338, 1), "its own tint is not touched")
	assert_true(float((load(MATERIALS + "W6FloorCeramic.tres") as ShaderMaterial).get_shader_parameter("look_dry")) > 0.0, "hall floor: softer sheen")
	var ceiling: Color = (load(MATERIALS + "W6CeilingPanel.tres") as ShaderMaterial).get_shader_parameter("look_tint")
	assert_true(ceiling.r > ceiling.b, "ceiling: warmer with the look")
	for path: String in ["W6FacadeYellow.tres", "W6FacadeWhite.tres"]:
		assert_eq(float((load(MATERIALS + path) as ShaderMaterial).get_shader_parameter("look_weather")), 1.0, "%s weathered as R4, R5" % path)
