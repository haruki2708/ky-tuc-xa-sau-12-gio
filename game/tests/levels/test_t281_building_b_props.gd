extends TestCase
## T-281: exercise the actual MapLook entry point on the furnished building.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const BUILDING := preload("res://scenes/levels/campus/building_b.tscn")
const WAVE2 := "res://assets/models/graphics_pilot/realistic_map/wave2/"
## Free space in BuildingB coordinates, independent of the model origins.
## Room 203: east wall, behind the entrance nav strip (z >= -2.1) and
## east of the aisle (x <= 14.05) and Nhat's path (x = 13.75).
## Lobby: plaster at z = 0.083, between the door surrounds, clear of the hall.
## Manager: west and back walls, left of the window (x >= 2) and steps (x >= 3.1).
const SPACES := {
	"room203_locker": AABB(Vector3(15.75, -6.60, -3.65), Vector3(0.67, 1.95, 1.25)),
	"lobby_clock": AABB(Vector3(16.8, -7.78, 0.083), Vector3(0.60, 0.56, 0.09)),
	"lobby_board": AABB(Vector3(16.2, -8.9, 0.083), Vector3(1.80, 1.08, 0.09)),
	"lobby_key_box": AABB(Vector3(3.5, -8.72, 0.083), Vector3(1.00, 0.76, 0.13)),
	"manager_cabinet": AABB(Vector3(0.17, -9.90, -6.4), Vector3(0.56, 1.90, 1.25)),
	"manager_side_table": AABB(Vector3(0.80, -9.90, -7.48), Vector3(1.10, 0.8, 0.59)),
}

var fixture: Node3D
var was_on: bool
var was_read: bool


func before_each() -> void:
	was_on = MAP_LOOK.enabled
	was_read = MAP_LOOK._args_read
	fixture = Node3D.new()


func after_each() -> void:
	fixture.queue_free()
	await wait_frames(2)
	MAP_LOOK.enabled = was_on
	MAP_LOOK._args_read = was_read


func _building(enabled: bool) -> Node3D:
	MAP_LOOK.enabled = enabled
	MAP_LOOK._args_read = true
	var campus := Node3D.new()
	campus.name = "Campus"
	var building := BUILDING.instantiate() as Node3D
	building.name = "BuildingB"
	campus.add_child(building)
	fixture.add_child(MAP_LOOK.new())
	fixture.add_child(campus)
	tree.root.add_child(fixture)
	return building


func test_switch_off_adds_no_props() -> void:
	var building := _building(false)
	assert_false(building.has_node("MapLookProps"), "no prop container with the look off")
	for node: Node in building.find_children("*", "Node3D", true, false):
		var path := node.scene_file_path
		assert_false(path.begins_with(WAVE2) and path.ends_with("_look.glb"), "unexpected prop: " + path)


func test_switch_on_places_only_visual_props_within_budget() -> void:
	var building := _building(true)
	var props := building.get_node_or_null("MapLookProps") as Node3D
	assert_not_null(props, "MapLook attaches the props to BuildingB")
	if props == null:
		return
	assert_eq(props.get_child_count(), SPACES.size(), "exactly one instance of each prop")
	assert_true(props.find_children("*", "CollisionObject3D", true, false).is_empty(), "no collision or areas")
	for node: Node in props.find_children("*", "", true, false):
		assert_true(node.get_class() in ["Node3D", "MeshInstance3D"] and node.get_script() == null,
			"static visuals only: %s" % node.name)
	var total := 0
	for id: String in SPACES:
		var model := props.get_node_or_null(id) as Node3D
		assert_not_null(model, id)
		if model == null:
			continue
		assert_eq(model.scene_file_path, WAVE2 + id + "_look.glb", id)
		var meshes := model.find_children("*", "MeshInstance3D", true, false)
		if model is MeshInstance3D:
			meshes.append(model)
		var count := 0
		var bounds := AABB()
		for mesh: MeshInstance3D in meshes:
			assert_true(mesh.is_visible_in_tree(), id + " visible")
			var to_building := building.global_transform.affine_inverse() * mesh.global_transform
			var box := to_building * mesh.get_aabb()
			bounds = bounds.merge(box) if bounds.has_volume() else box
			var data := mesh.mesh as ArrayMesh
			for surface in data.get_surface_count():
				var indices := data.surface_get_array_index_len(surface)
				count += (indices if indices > 0 else data.surface_get_array_len(surface)) / 3
				var material := data.surface_get_material(surface)
				assert_true(material != null and material.resource_path.ends_with(".tres"), id + " shared material")
		var space: AABB = SPACES[id]
		assert_true(bounds.has_volume() and space.encloses(bounds), "%s inside its free space: %s" % [id, bounds])
		if id.begins_with("lobby_"):
			assert_true(absf(bounds.position.z - 0.083) < 0.005, id + " on the wall")
		else:
			assert_true(absf(bounds.position.y - space.position.y - 0.002) < 0.003, id + " on the finished floor")
		assert_true(count > 0 and count <= 15000, "%s: %d triangles" % [id, count])
		total += count
		print("T281 %s triangles=%d bounds=%s" % [id, count, bounds])
	assert_true(total <= 50000, "total triangles: %d" % total)
