extends TestCase
## T-287 (D-220): room407.gd blends the world's Environment toward the room's own and keeps the outside values in three
## meta keys on it. floor4.tscn's and campus.tscn's Environments are sub-resources the ResourceLoader cache shares with
## every later instance of the scene, so the room must hand them back with its values and without its meta: when it
## leaves the tree, and when the world's Environment changes under it (campus leaving hands floor 4's back). Before the
## fix the meta stayed, and test_t267_a30's floor4 print changed when test_t266_room407 ran first in the same process.

const FLOOR4 := "res://scenes/levels/floor4/floor4.tscn"
const CAMPUS := "res://scenes/levels/campus/campus.tscn"
const META := [&"outside_lighting", &"outside_ssao", &"outside_ssao_radius"]
const PROPERTIES := ["ambient_light_color", "ambient_light_energy", "fog_light_color", "fog_density", "ssao_enabled",
	"ssao_radius"]
var fixture: Node3D


func before_each() -> void:
	fixture = Node3D.new()
	tree.root.add_child(fixture)


func after_each() -> void:
	if is_instance_valid(fixture):
		fixture.queue_free()
	await wait_frames(3)


func test_floor4_environment_back_untouched_when_the_room_leaves() -> void:
	var floor4 := (load(FLOOR4) as PackedScene).instantiate() as Node3D
	var shared := (floor4.get_node("Environment") as WorldEnvironment).environment
	var before := _values(shared)
	fixture.add_child(floor4)
	await wait_frames(4)
	assert_true(shared.has_meta(&"outside_lighting"), "the room blends floor 4's Environment while it is in the tree")
	floor4.queue_free()
	await wait_frames(3)
	for key: StringName in META:
		assert_false(shared.has_meta(key), "floor4.tscn's Environment without %s after the room leaves" % key)
	assert_eq(_values(shared), before, "floor4.tscn's Environment values as they were")
	var again := (load(FLOOR4) as PackedScene).instantiate() as Node3D
	var next := (again.get_node("Environment") as WorldEnvironment).environment
	assert_false(next.has_meta(&"outside_lighting"), "the next instance of floor4.tscn starts clean")
	again.free()


func test_campus_environment_back_untouched_when_campus_leaves() -> void:
	var floor4 := (load(FLOOR4) as PackedScene).instantiate() as Node3D
	var campus := (load(CAMPUS) as PackedScene).instantiate() as Node3D
	var campus_environment := (campus.get_node("Environment") as WorldEnvironment).environment
	var before := _values(campus_environment)
	fixture.add_child(floor4)
	fixture.add_child(campus)
	await wait_frames(4)
	assert_true(campus_environment.has_meta(&"outside_lighting"), "the room blends the campus Environment in chapters 3-4")
	campus.queue_free()
	await wait_frames(3)
	for key: StringName in META:
		assert_false(campus_environment.has_meta(key), "campus.tscn's Environment without %s after campus leaves" % key)
	assert_eq(_values(campus_environment), before, "campus.tscn's Environment values as they were")
	var shared := (floor4.get_node("Environment") as WorldEnvironment).environment
	assert_true(shared.has_meta(&"outside_lighting"), "the room now blends floor 4's Environment, handed back by campus")


func _values(environment: Environment) -> Dictionary:
	var values := {}
	for property: String in PROPERTIES:
		values[property] = environment.get(property)
	return values
