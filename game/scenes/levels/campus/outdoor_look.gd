extends RefCounted
## T-288. Surface overrides on the three outdoor strips. Only the intended
## ground meshes get a wet film, never the grass or an adjacent building.
const NOISE := "res://assets/textures/graphics_pilot/room407_shell/noise.png"
const WEAR := "res://assets/textures/graphics_pilot/realistic_map/wave7/road_wear_look.png"
const PAVING := {
	"W3PavingBlock": [Color(1.10, 0.86, 0.65), -0.12, 0.45],
	"W6Pavers": [Color(0.96, 0.94, 0.90), -0.22, 0.56],
	"W6YardConcrete": [Color(0.95, 0.94, 0.90), -0.30, 0.61],
	"W7Pavers": [Color.WHITE, 0.0, 0.71],
}


static func apply(root: Node3D) -> void:
	if not (load("res://rendering/map_look.gd") as GDScript).call("is_on"):
		return
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.name == &"Props_2_0":
			_kiosk(mesh)
		if mesh.name not in [&"Paving", &"Pavers", &"Yard", &"Paved", &"Paint", &"Road"]:
			continue
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i)
			if source == null:
				continue
			var id := source.resource_name
			if id in PAVING:
				var copy := source.duplicate() as ShaderMaterial
				var finish: Array = PAVING[id]
				if id != "W7Pavers":
					copy.set_shader_parameter("look_tint", finish[0])
					copy.set_shader_parameter("look_lift", finish[1])
					copy.set_shader_parameter("wet_strength", 1.45)
					copy.set_shader_parameter("normal_strength", 0.48)
				var wet := ShaderMaterial.new()
				wet.shader = load("res://rendering/paving_look.gdshader")
				wet.set_shader_parameter("noise", load(NOISE))
				wet.set_shader_parameter("far_courts", id == "W7Pavers")
				wet.set_shader_parameter("look_wetness", finish[2])
				copy.next_pass = wet
				mesh.set_surface_override_material(i, copy)
			elif id in ["W7Asphalt", "W7Paint"]:
				var wear := ShaderMaterial.new()
				wear.shader = load("res://rendering/road_wear_look.gdshader")
				wear.set_shader_parameter("wear", load(WEAR))
				if id == "W7Paint":
					wear.set_shader_parameter("paint", true)
					wear.set_shader_parameter("stripe", (source as StandardMaterial3D).albedo_texture)
					wear.render_priority = 1
					mesh.set_surface_override_material(i, wear)
				else:
					var asphalt := source.duplicate() as ShaderMaterial
					asphalt.next_pass = wear
					mesh.set_surface_override_material(i, asphalt)


static func _kiosk(mesh: MeshInstance3D) -> void:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i)
		if source.resource_name != "W7Palette":
			continue
		var steel := ShaderMaterial.new()
		steel.shader = load("res://rendering/kiosk_look.gdshader")
		steel.set_shader_parameter("noise", load(NOISE))
		steel.set_shader_parameter("relief", load("res://assets/models/graphics_pilot/room407_corner/fixtures_green_metal_rust_normal.jpg"))
		var paint := source.duplicate() as Material
		paint.next_pass = steel
		mesh.set_surface_override_material(i, paint)


static func bark(source: StandardMaterial3D) -> ShaderMaterial:
	var local := ShaderMaterial.new()
	local.shader = load("res://rendering/bark_look.gdshader")
	local.set_shader_parameter("noise", load(NOISE))
	local.set_shader_parameter("bark", source.albedo_texture)
	local.set_shader_parameter("relief", source.normal_texture)
	local.set_shader_parameter("tint", source.albedo_color)
	return local
