extends Node3D
## Core chooses the ending; this API changes only the occupied-bed visuals.
## T-266 (D-187 point 10): the lonely ending's two beds show a flat sheet with the blanket folded at the foot (Empty).

const MAP_LOOK := preload("res://rendering/map_look.gd")


func _ready() -> void:
	if not MAP_LOOK.is_on():
		return
	# T-282: the director binds this environment to Camera_Wake just after adding the
	# ward. Keep D-167's isolation and one soft ceiling lamp, independent of Campus.
	var world := $Environment as WorldEnvironment
	var env := world.environment.duplicate() as Environment
	env.ambient_light_color = Color(0.94, 0.94, 0.96)
	env.ambient_light_energy = 0.19
	env.ssao_enabled = true
	env.ssao_radius = 0.65
	env.ssao_intensity = 2.4
	env.ssao_power = 1.6
	env.ssao_light_affect = 0.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.85
	env.adjustment_contrast = 1.06
	world.environment = env
	var lamp := $CeilingLight as OmniLight3D
	lamp.light_color = Color(0.975, 0.98, 1.0)
	lamp.light_energy = 0.62
	lamp.light_specular = 0.42
	lamp.light_size = 0.16
	_ward_materials()


func _ward_materials() -> void:
	# Tint only the occupied blankets. The folded spare blankets stay blue.
	var copies := {}
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or mesh.find_parent("Empty") != null:
			continue
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if source == null:
				continue
			if not copies.has(source):
				match source.resource_name:
					"W9Blanket":
						var linen := source.duplicate() as BaseMaterial3D
						linen.albedo_color = Color(0.99, 0.91, 0.88)
						copies[source] = linen
					"W9Curtain":
						var curtain := source.duplicate() as BaseMaterial3D
						curtain.albedo_color = Color(0.95, 1.21, 0.98)
						curtain.backlight_enabled = true
						curtain.backlight = Color(0.29, 0.4, 0.42)
						copies[source] = curtain
					"W1Enamel":
						var grid := source.duplicate() as BaseMaterial3D
						grid.albedo_color = Color(0.58, 0.56, 0.54)
						copies[source] = grid
					"W6Stainless":
						# Satin handrails in a room with no sky to reflect.
						var rail := StandardMaterial3D.new()
						rail.albedo_texture = source.albedo_texture
						rail.uv1_scale = source.uv1_scale
						rail.metallic = 0.3
						rail.roughness = 0.38
						copies[source] = rail
					_:
						continue
			mesh.set_surface_override_material(i, copies[source])


func set_companions_visible(value: bool) -> void:
	$Bed_Nhat/Patient.visible = value
	$Bed_Ngu/Patient.visible = value
	for bed in ["Bed_Nhat", "Bed_Ngu"]:
		var empty := get_node_or_null(bed + "/Empty") as Node3D
		if empty != null:
			empty.visible = not value
