extends TestCase
## T-282: R8 lives on two sets the directors load at run time. In particular,
## a deferred MapLook.tune_light must not stretch the stage lamps a second time.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const STAGE := preload("res://scenes/levels/cctv/cctv_set.tscn")
const WARD := preload("res://scenes/levels/hospital/hospital_room.tscn")
const MATERIALS := "res://assets/models/graphics_pilot/realistic_map/"
const ROOMS := ["Room102", "Room306", "Room209", "Room106", "Room310"]

var fixture: Node3D
var was_on: bool
var was_read: bool


func before_each() -> void:
	was_on = MAP_LOOK.enabled
	was_read = MAP_LOOK._args_read
	MAP_LOOK._args_read = true
	fixture = Node3D.new()
	tree.root.add_child(fixture)


func after_each() -> void:
	fixture.queue_free()
	await wait_frames(2)
	MAP_LOOK.enabled = was_on
	MAP_LOOK._args_read = was_read


func _stage(on: bool) -> Node3D:
	MAP_LOOK.enabled = on
	fixture.add_child(MAP_LOOK.new())
	var stage := STAGE.instantiate() as Node3D
	fixture.add_child(stage)
	return stage


func _override(root: Node, material_name: String) -> Material:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i)
			if source != null and source.resource_name == material_name:
				return mesh.get_surface_override_material(i)
	return null


func test_off_keeps_both_sets_as_built() -> void:
	var stage := _stage(false)
	var ward := WARD.instantiate() as Node3D
	var original := (ward.get_node("Environment") as WorldEnvironment).environment
	fixture.add_child(ward)
	await wait_frames(2)
	assert_eq((ward.get_node("Environment") as WorldEnvironment).environment, original)
	assert_true(is_equal_approx(original.ambient_light_energy, 0.22) and not original.ssao_enabled)
	assert_eq((ward.get_node("CeilingLight") as OmniLight3D).light_energy, 0.75)
	assert_eq(_override(ward, "W9Blanket"), null)
	assert_eq(_override(ward, "W6Stainless"), null)
	assert_eq(_override(stage, "CVFloor"), null)
	assert_eq(_override(stage, "W1StairDado"), null)
	assert_true(is_equal_approx((stage.get_node("Corridor/Tube") as OmniLight3D).light_energy, 0.55))
	for id: String in ROOMS:
		var hall := stage.get_node(id + "/Hall/Tube") as OmniLight3D
		var night := stage.get_node(id + "/NightLight") as OmniLight3D
		assert_true(is_equal_approx(hall.light_energy, 0.6) and hall.omni_range == 5.0, id)
		assert_true(is_equal_approx(night.light_energy, 1.1) and night.omni_range == 7.0, id)
		assert_eq((stage.get_node(id + "/NumberInside") as Label3D).modulate, Color(0.85, 0.85, 0.78), id)


func test_on_limits_stage_lights_and_keeps_room_materials_local() -> void:
	var stage := _stage(true)
	await wait_frames(2)
	var corridor := stage.get_node("Corridor/Tube") as OmniLight3D
	assert_true(is_equal_approx(corridor.light_energy, 1.48) and is_equal_approx(corridor.omni_range, 7.4))
	assert_false(corridor.shadow_enabled)
	assert_true(_override(stage, "CVFloor") is ShaderMaterial)
	for id: String in ROOMS:
		var hall := stage.get_node(id + "/Hall/Tube") as OmniLight3D
		var night := stage.get_node(id + "/NightLight") as OmniLight3D
		assert_true(is_equal_approx(hall.light_energy, 1.03) and hall.omni_range == 5.0, id)
		assert_eq(hall.light_color.g > hall.light_color.r, id == "Room310", id + " tube colour")
		assert_true(is_equal_approx(night.light_energy, 0.96) and is_equal_approx(night.omni_range, 5.3), id)
		assert_false(hall.shadow_enabled or night.shadow_enabled, id)
		assert_eq((stage.get_node(id + "/NumberInside") as Label3D).text, id.trim_prefix("Room"), id)
		assert_eq((stage.get_node(id + "/NumberInside") as Label3D).modulate, Color(1.15, 1.15, 1.09), id)
		var net := _override(stage.get_node(id + "/Real"), "CWNetWeave")
		assert_eq(net is ShaderMaterial, id != "Room310", id + " open net")
	var desk := stage.get_node("Room106/DeskLamp") as OmniLight3D
	assert_true(is_equal_approx(desk.light_energy, 0.9) and is_equal_approx(desk.omni_range, 3.2))
	var shared := load(MATERIALS + "wave1/materials/W1StairDado.tres") as ShaderMaterial
	var local := _override(stage, "W1StairDado") as ShaderMaterial
	assert_true(local != null and local != shared)
	assert_eq(shared.get_shader_parameter("look_tint"), Color(0.35, 0.62, 0.46), "R3 remains unchanged")


func test_ending_keeps_its_own_camera_and_one_soft_lamp() -> void:
	MAP_LOOK.enabled = true
	Chapter1Director.resume_checkpoint = &""
	GameState.reset()
	var scene := (load("res://scenes/main/chapter4.tscn") as PackedScene).instantiate()
	var director := scene.get_node("Chapter4Director") as Chapter4Director
	director.auto_start = false
	fixture.add_child(scene)
	await wait_frames(3)
	director._ending_kind = &"all"
	director._show_hospital()
	await wait_frames(2)
	var ward: Node3D = director._hospital
	var eye := ward.get_node("Camera_Wake") as Camera3D
	var env := (ward.get_node("Environment") as WorldEnvironment).environment
	assert_true(eye.current and eye.environment == env and env.sky == null, "D-167")
	assert_true(eye.rotation_degrees.is_equal_approx(Vector3(11, 180, 0)) and eye.fov == 78.0, "K2")
	assert_true(env.ssao_enabled and is_equal_approx(env.ambient_light_energy, 0.22))
	assert_true(env.adjustment_enabled and is_equal_approx(env.adjustment_contrast, 1.04))
	assert_true(is_equal_approx(env.adjustment_saturation, 0.85))
	var fabric := _override(ward.get_node("Real/Curtain"), "W9Curtain") as BaseMaterial3D
	assert_true(fabric != null and fabric.backlight_enabled)
	for sun: DirectionalLight3D in scene.find_children("*", "DirectionalLight3D", true, false):
		assert_false(sun.is_visible_in_tree(), "no campus light on the ward")
	var lamp := ward.get_node("CeilingLight") as OmniLight3D
	assert_true(is_equal_approx(lamp.light_energy, 0.62) and not lamp.shadow_enabled)
	assert_eq(ward.find_children("*", "Light3D", true, false).size(), 1)
	assert_not_null(ward.get_node("Real/Curtain").find_child("Shadow", true, false))
	assert_not_null(_override(ward.get_node("Bed_Trung/Patient"), "W9Blanket"))
	assert_eq(_override(ward.get_node("Bed_Nhat/Empty"), "W9Blanket"), null, "spare blanket remains blue")
	for bed: String in ["Bed_Nhat", "Bed_Ngu", "Bed_Trung"]:
		assert_true(ward.get_node(bed + "/Card").get_child_count() > 0, bed + " name card")
	GameState.reset()
	RuleSystem.reset()


func test_shell_changes_use_only_look_uniforms() -> void:
	var shells := {
		"wave9/materials/W9Ward": {
			"paint": Color(0.526, 0.788, 0.858), "dry": 0.52, "chips": 0.8,
			"floor": 0.43, "wall": -0.04, "ceiling": 1.6,
		},
		"wave10/materials/CWHall": {
			"paint": Color(0.6, 0.7, 0.68), "dry": 0.46, "chips": 1.0,
			"floor": 0.14, "wall": 0.8, "ceiling": -0.02,
		},
	}
	for prefix: String in shells:
		var path := MATERIALS + prefix
		var values: Dictionary = shells[prefix]
		var floor_material := load(path + "Floor.tres") as ShaderMaterial
		var dado := load(path + "Dado.tres") as ShaderMaterial
		var wall := load(path + "Wall.tres") as ShaderMaterial
		var ceiling := load(path + "Ceiling.tres") as ShaderMaterial
		assert_eq(floor_material.get_shader_parameter("kind"), 1)
		assert_true(is_equal_approx(float(floor_material.get_shader_parameter("look_dry")), values.dry))
		assert_eq(dado.get_shader_parameter("base_tint"), values.paint, "original paint")
		assert_true(is_equal_approx(float(dado.get_shader_parameter("look_chips")), values.chips))
		assert_true(is_equal_approx(float(floor_material.get_shader_parameter("look_lift")), values.floor))
		assert_true(is_equal_approx(float(wall.get_shader_parameter("look_lift")), values.wall))
		assert_true(is_equal_approx(float(ceiling.get_shader_parameter("look_lift")), values.ceiling))
