extends Node3D
## T-282 (R8): this stage is built by the directors, not by Floor4. Its cameras
## share a world with the player, so all lighting and material changes stay local.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const SHELL := preload("res://rendering/room407_shell.gdshader")
const NET := preload("res://rendering/room407_net_look.gdshader")
## Local copies only. The same beds, desks and pillows appear in room 407.
const FABRIC_AND_PAINT := {
	"desk_mat": Color(0.78, 0.84, 0.86),
	"pillow_mat": Color(0.87, 0.84, 0.73),
	"bunk_frame_mat": Color(0.92, 0.8, 0.78),
	"blanket_folded_mat": Color(0.92, 0.86, 0.87),
}


func _ready() -> void:
	if not MAP_LOOK.is_on():
		return
	# Real builds the furnished meshes in each child's _ready, before this one.
	var surfaces := {}
	for room: Node in get_children():
		if room.name == &"Corridor":
			_lamp(room.get_node("Tube"), Color(1.0, 0.985, 0.92), 1.48, 7.4, 0.85)
			_materials(room.get_node("RealSet"), surfaces)
		elif room.has_node("Real"):
			var tint := Color(0.94, 1.0, 0.86) if room.name == &"Room310" else Color(1.0, 0.94, 0.83)
			_lamp(room.get_node("Hall/Tube"), tint, 1.03, 5.0, 0.97)
			_lamp(room.get_node("NightLight"), Color(0.98, 0.98, 1.0), 0.96, 5.3, 0.98)
			# The indoor side faces away from the tube. Keep the number
			# legible through the phone's monochrome scanlines at 320 x 240.
			(room.get_node("NumberInside") as Label3D).modulate = Color(1.15, 1.15, 1.09)
			_materials(room.get_node("Real"), surfaces)


func _lamp(lamp: OmniLight3D, tint: Color, energy: float, reach: float, falloff: float) -> void:
	# Stop MapLook's deferred generic tuning from extending these lamps into
	# neighbouring sets six metres apart. Leave the story lamp in 106 alone.
	lamp.set_meta(&"map_look", true)
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = falloff
	lamp.light_size = MAP_LOOK.LAMP_SIZE
	lamp.light_specular = MAP_LOOK.LAMP_SPECULAR


func _materials(root: Node, cache: Dictionary) -> void:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i)
			if source == null:
				continue
			if not cache.has(source):
				cache[source] = _surface(source)
			if cache[source] != null:
				mesh.set_surface_override_material(i, cache[source])


func _surface(source: Material) -> Material:
	if source.resource_name in FABRIC_AND_PAINT:
		var copy := source.duplicate() as BaseMaterial3D
		copy.albedo_color *= FABRIC_AND_PAINT[source.resource_name]
		return copy
	match source.resource_name:
		"CVFloor", "CVWall", "CVCeiling":
			# T-256's corridor uses ORM surfaces, some shared with Floor4.
			# Keep its scans and UVs, give this instance the R3 shell response.
			var orm := source as ORMMaterial3D
			var shell := ShaderMaterial.new()
			shell.shader = SHELL
			shell.set_shader_parameter("base_albedo", orm.albedo_texture)
			shell.set_shader_parameter("base_normal", orm.normal_texture)
			shell.set_shader_parameter("base_arm", orm.orm_texture)
			shell.set_shader_parameter("base_tint", orm.albedo_color)
			shell.set_shader_parameter("noise", MAP_LOOK.SKY_NOISE)
			if source.resource_name == "CVFloor":
				shell.set_shader_parameter("kind", 1)
				shell.set_shader_parameter("look_dry", 0.08)
				shell.set_shader_parameter("look_lift", -0.09)
				shell.set_shader_parameter("look_tint", Color(1.0, 1.0, 0.91))
			else:
				# This mesh has no painted UV2 mask. The fallback's opaque
				# alpha would cover the whole wall in mould.
				shell.set_shader_parameter("mould_strength", 0.0)
				shell.set_shader_parameter("look_lift", 1.55 if source.resource_name == "CVCeiling" else 0.28)
				if source.resource_name == "CVWall":
					shell.set_shader_parameter("layer_albedo", orm.albedo_texture)
					shell.set_shader_parameter("layer_normal", orm.normal_texture)
					shell.set_shader_parameter("layer_arm", orm.orm_texture)
					shell.set_shader_parameter("look_chips", 0.78)
					shell.set_shader_parameter("look_bare", Color(0.61, 0.56, 0.48))
			return shell
		"W1DoorPaint":
			var paint := source.duplicate() as ORMMaterial3D
			paint.albedo_color = Color(1.16, 1.12, 0.97)
			return paint
		"W1StairWall":
			var wall := source.duplicate() as ShaderMaterial
			wall.set_shader_parameter("look_chips", 0.76)
			wall.set_shader_parameter("look_lift", -0.09)
			return wall
		"W1StairDado":
			var dado := source.duplicate() as ShaderMaterial
			dado.set_shader_parameter("look_tint", Color(0.81, 0.86, 0.70))
			return dado
		"W1Terrazzo":
			var floor_material := source.duplicate() as ShaderMaterial
			floor_material.set_shader_parameter("look_lift", 0.14)
			return floor_material
		"Mosquito net | generated weave", "CWNetWeave":
			var tulle := ShaderMaterial.new()
			tulle.shader = NET
			tulle.set_shader_parameter("weave", (source as BaseMaterial3D).albedo_texture)
			tulle.set_shader_parameter("base_alpha", 0.12)
			tulle.set_shader_parameter("fold_alpha", 0.05)
			return tulle
	return null
