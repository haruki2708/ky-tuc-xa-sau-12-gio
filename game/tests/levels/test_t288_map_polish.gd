extends TestCase
## T-288: use real room instances in the same process, with the look on first.
const MAP_LOOK := preload("res://rendering/map_look.gd")
const ROOM := preload("res://scenes/levels/floor4/room_407.tscn")
var fixture: Node3D
var was_on: bool
var was_read: bool


func before_each() -> void:
	was_on = MAP_LOOK.enabled
	was_read = MAP_LOOK._args_read
	MAP_LOOK._args_read = true
	fixture = Node3D.new()


func after_each() -> void:
	fixture.queue_free()
	await wait_frames(3)
	MAP_LOOK.enabled = was_on
	MAP_LOOK._args_read = was_read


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
					assert_eq(mat.emission_enabled, enabled, id)
				if id.begins_with("OutsideWindow"):
					var settings := [mat.shading_mode, mat.albedo_color, mat.albedo_texture, mat.emission_enabled]
					if enabled:
						glass[id] = settings
					else:
						assert_eq(settings, glass[id], id + " unchanged")
		assert_true(masonry >= 2 and glass.size() == 2, "both masonry and both glass finishes present")
		room.free()
