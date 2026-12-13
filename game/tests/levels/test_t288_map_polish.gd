extends TestCase
## T-288: use real room instances in the same process, with the look on first.
const MAP_LOOK := preload("res://rendering/map_look.gd")
const ROOM := preload("res://scenes/levels/floor4/room_407.tscn")
const MODELS := "res://assets/models/graphics_pilot/realistic_map/"
var fixture: Node3D
var was_on: bool
var was_read: bool
var old_room: AABB
var old_boxes: Array[AABB]


func before_each() -> void:
	was_on = MAP_LOOK.enabled
	was_read = MAP_LOOK._args_read
	old_room = MAP_LOOK._room407
	old_boxes = MAP_LOOK._room_boxes.duplicate()
	MAP_LOOK._args_read = true
	fixture = Node3D.new()


func after_each() -> void:
	fixture.queue_free()
	await wait_frames(3)
	MAP_LOOK.enabled = was_on
	MAP_LOOK._args_read = was_read
	MAP_LOOK._room407 = old_room
	MAP_LOOK._room_boxes = old_boxes
	RenderingServer.global_shader_parameter_set(&"look_age", 0.0)
	RenderingServer.global_shader_parameter_set(&"look_wet", 0.0)


func test_balcony_changes_only_its_own_plaster_and_distant_masonry() -> void:
	tree.root.add_child(fixture)
	var glass := {}
	for enabled: bool in [true, false]:
		MAP_LOOK.enabled = enabled
		var room := ROOM.instantiate() as Node3D
		fixture.add_child(room)
		var divider := room.get_node("Furnished/balcony/DividerWest") as MeshInstance3D
		var paint := divider.get_active_material(0) as ShaderMaterial
		assert_eq(paint != Room407Furnish.shell_material("ShellExterior"), enabled, "only age a local copy")
		var tint: Color = paint.get_shader_parameter("base_tint")
		if enabled:
			assert_true(tint.g > tint.b * 1.6, "yellow divider")
		else:
			assert_eq(tint, Room407Furnish.SHELL_LOOKS.ShellExterior.base_tint, "as built after an enabled room")
		var masonry := 0
		for mesh: MeshInstance3D in room.get_node("Furnished/outside").find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				var id := mesh.mesh.surface_get_material(i).resource_name
				var mat := mesh.get_active_material(i) as StandardMaterial3D
				if id in ["OutsideConcrete", "OutsideFacade"]:
					masonry += 1
					assert_eq(mesh.get_active_material(i) is ShaderMaterial, enabled, id)
				if id.begins_with("OutsideWindow"):
					var settings := [mat.shading_mode, mat.albedo_color, mat.albedo_texture, mat.emission_enabled]
					if enabled:
						glass[id] = settings
					else:
						assert_eq(settings, glass[id], id + " unchanged")
		assert_true(masonry >= 2 and glass.size() == 2, "both masonry and both glass finishes present")
		_check_wall(room.get_node("Furnished/architecture/WestWall"), enabled)
		room.free()


func _check_wall(wall: MeshInstance3D, enabled: bool) -> void:
	var paint := wall.get_active_material(0) as ShaderMaterial
	assert_eq(paint.next_pass != null, enabled, "loss on the painted surface only")
	if enabled:
		var layer := paint.next_pass as ShaderMaterial
		assert_true(layer.get_shader_parameter("loss") is Texture2D, "packed loss mask")


func _visual_triangles(holder: Node3D) -> int:
	var count := 0
	for node: Node in holder.find_children("*", "", true, false):
		assert_true(node.get_class() in ["Node3D", "MeshInstance3D"] and not node.get_script(),
			"visual only, no collisions, navigation, lights or scripts: %s" % node.name)
		if node is MeshInstance3D:
			count += (node as MeshInstance3D).mesh.get_faces().size() / 3
	return count


func test_stair_breaks_avoid_the_landing_and_the_adjacent_flight() -> void:
	tree.root.add_child(fixture)
	for enabled: bool in [true, false]:
		MAP_LOOK.enabled = enabled
		var scene := Node3D.new()
		var campus := Node3D.new()
		campus.name = "Campus"
		var building := (load("res://scenes/levels/campus/building_b.tscn") as PackedScene).instantiate() as Node3D
		campus.add_child(building)
		scene.add_child(campus)
		scene.add_child(MAP_LOOK.new())
		fixture.add_child(scene)
		for path: String in ["MainStairs/W1Stairs", "FireStairs/W1Stairs"]:
			_check_wall(building.get_node(path).find_child("Walls", true, false), enabled)
		var holder := building.get_node_or_null("MapLookBreaks") as Node3D
		assert_eq(holder != null, enabled, "breaks follow the look")
		if holder:
			assert_eq(_visual_triangles(holder), 4106, "including the two dust triangles")
			for id: String in ["MainCrown", "FireCrown", "FireSlabs", "FireChips", "FireDust"]:
				var part := holder.find_child(id, true, false) as MeshInstance3D
				var box := building.global_transform.affine_inverse() * part.global_transform * part.get_aabb()
				if id.ends_with("Crown"):
					assert_true(box.position.y > 2.3, id + " above the landing")
				else:
					assert_true(box.end.z < 0.32 and box.end.x < 46.5, id + " before both navigation strips")
					if id != "FireSlabs":
						assert_true(box.end.y < -6.56 and box.end.y > -6.6, id + " sits on the floor")
		scene.free()


func test_outdoor_layers_use_local_copies_and_leave_the_grass_alone() -> void:
	const FINISH := preload("res://scenes/levels/campus/outdoor_look.gd")
	const GROUND := {
		"wave7/ground.glb": ["Paved", "Road", "Paint"],
		"wave6/strip_canteen.glb": ["Pavers", "Yard"],
		"wave3/paving_block.glb": ["Paving"],
	}
	for enabled: bool in [true, false]:
		MAP_LOOK.enabled = enabled
		for path: String in GROUND:
			var ground := (load(MODELS + path) as PackedScene).instantiate() as Node3D
			FINISH.apply(ground)
			var changed := 0
			for mesh: MeshInstance3D in ground.find_children("*", "MeshInstance3D", true, false):
				for i in mesh.mesh.get_surface_count():
					var original := mesh.mesh.surface_get_material(i)
					var material := mesh.get_active_material(i)
					var target: bool = enabled and String(mesh.name) in GROUND[path]
					assert_eq(material != original, target, "%s/%s" % [path, mesh.name])
					assert_true(original.next_pass == null, "source has no overlay")
					if material != original:
						changed += 1
						assert_true(mesh.name == &"Paint" or material.next_pass != null, "local pass on %s" % mesh.name)
			assert_eq(changed, GROUND[path].size() if enabled else 0, path)
			ground.free()
