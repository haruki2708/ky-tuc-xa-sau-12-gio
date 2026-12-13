extends RefCounted
## T-274 (R1 of docs/design/MAP_REALISM_PLAN.md; D-200, D-203): room 407 in the look of the owner's reference
## pictures (build/graphics/anh_gpt/01_phong_407, 18_phong_407_chuong_4). Everything here is used only while
## MapLook is on (`-- --look=1`); with it off the room is the approved one (D-104, D-113, D-133).
##
## What the pictures have and the room did not:
## - with the tube lit the room is evenly bright: cream walls, a lit ceiling, no black corners. One shadowed
##   omni cannot do that, so the bounce off the walls is added as ambient light while the camera is inside;
## - the bathroom bulb and the balcony are lit with the room;
## - the balcony and the buildings behind it show at night.
## The dark room (tube off) is untouched: near black, the torch as approved.

const MAP_LOOK := preload("res://rendering/map_look.gd")

## The lit tube: a neutral white instead of the green cast, an even spread, no hot spot on the wet floor.
const TUBE_LIGHT := {"light_color": Color(1.0, 0.96, 0.86), "omni_attenuation": 0.8, "light_specular": 0.06}
## The environment inside the room at full tube (energy = the tube's flicker_energy), blended in from
## room407.gd's ROOM_ENVIRONMENT by the tube's level, so a flicker or a cutout takes the bounce with it.
const TUBE_BOUNCE := {"ambient_light_color": Color(0.96, 0.90, 0.76), "ambient_light_energy": 0.3,
	"fog_density": 0.0}
## The bathroom bulb at full tube (room407.gd NIGHT_LIGHTS has it at 0.06 for the dark room).
const BATH_LIT := 0.5
const BATH_COLOR := Color(0.92, 0.96, 0.9)

## The balcony has a render layer of its own, so its two lamps (no shadows) cannot light anything in the room
## behind the wall.
const BALCONY_LAYER := 1 << 11
## Everything whose centre is in here (room space) is on the balcony: its shell (the outer skin of the back wall
## is at z -7.1..-7.0, the room's inner skin at -7.0..-6.9), the washing, the tap.
const BALCONY := AABB(Vector3(-0.3, -0.4, -8.8), Vector3(5.8, 3.8, 1.8))
## Night: the sky's light on the balcony, always on. Spill: the room's tube through the glass door.
const BALCONY_NIGHT := {"light_color": Color(0.68, 0.74, 0.86), "light_energy": 0.26, "omni_range": 7.0,
	"omni_attenuation": 0.6, "light_specular": 0.1, "shadow_enabled": false, "light_cull_mask": BALCONY_LAYER}
const BALCONY_SPILL := {"light_color": Color(1.0, 0.95, 0.82), "light_energy": 0.0, "omni_range": 7.0,
	"omni_attenuation": 0.8, "light_specular": 0.2, "shadow_enabled": false, "light_cull_mask": BALCONY_LAYER}
const BALCONY_SPILL_LIT := 0.9
## The spill has a lamp at each end, so the washing on the line is lit from whichever side it is seen from.
const BALCONY_NIGHT_AT := Vector3(2.6, 2.5, -8.0)
const BALCONY_SPILL_AT: Array[Vector3] = [Vector3(4.6, 2.5, -7.8), Vector3(0.7, 2.5, -7.8)]
## The buildings behind the balcony (outside.glb) were lit by the old, brighter ambient light only: with the
## look they glow faintly by themselves (their own texture as emission).
# T-288: pick out the parapets and the projecting edges, never the glass.
const OUTSIDE_GLOW := {"OutsideGround": 0.04, "OutsideLeaves": 0.04,
	"OutsideGrass": 0.04, "OutsideBark": 0.04}
const OUTSIDE_GLOW_COLOR := Color(0.4, 0.52, 0.9)


## The nets: room407_net_look.gdshader in place of the glTF weave material (one material per weave texture).
const NET_SHADER := preload("res://rendering/room407_net_look.gdshader")
const NET_PROPS: Array[String] = ["NetViet", "NetPhuc", "NetTrung", "NetDat"]
const NET_WEAVE := "Mosquito net | generated weave"


## The steel lockers are fully metallic in their scans, so they show only reflections: black under the look's
## dark sky and with the tube's specular turned down. Painted steel: mostly diffuse.
const PAINTED_STEEL: Array[String] = ["locker_closed_mat", "locker_open_mat"]
const PAINTED_STEEL_METALLIC := 0.25
## The shell (room407_furnish.gd SHELL_LOOKS) more worn, as in the pictures: wider peeling, stronger stains.
const SHELL := {
	"ShellWall": {"peel_strength": 1.5, "stain_strength": 2.0, "grime_strength": 2.0, "mould_strength": 1.6},
	"ShellCeiling": {"peel_strength": 1.3, "stain_strength": 1.8, "grime_strength": 1.4},
	"ShellExterior": {"peel_strength": 1.6, "grime_strength": 1.85, "mould_strength": 2.05, "look_weather": 0.8,
		"base_tint": Color(1.16, 1.13, 0.61), "grime_color": Color(0.28, 0.37, 0.14),
		"mould_color": Color(0.12, 0.17, 0.055), "stain_color": Color(0.50, 0.56, 0.18)},
}


## Chapter 4: the room after the others searched it: clothes, a blanket, books on the floor. Models the room
## already has; drawn only, no colliders. [model, position, rotation in degrees], Room407 space. Each lies clear of
## where chapter 4 throws the bedding (ch4/slat_visual.gd LANDING), of the floor mat, of the door's swing and of
## the three search spots (lockers, ceiling panel, vent).
const MODELS := "res://assets/models/graphics_pilot/"
const CH4_MESS := [
	["room407_batch3/clothes_pile.glb", Vector3(5.3, 0.0, -2.75), Vector3(0, 70, 0)],
	["room407_batch3/clothes_pile.glb", Vector3(3.75, 0.0, -5.15), Vector3(0, -35, 0)],
	["room407_batch2/blanket_messy.glb", Vector3(5.15, 0.0, -2.1), Vector3(0, 80, 0)],
	["room407_batch2/shirt_hanging.glb", Vector3(4.4, 0.1, -2.7), Vector3(90, 25, 0)],
	["room407_batch2/shirt_hanging.glb", Vector3(2.2, 0.1, -5.35), Vector3(90, -60, 0)],
	["room407_batch1/towel.glb", Vector3(2.35, 0.0, -5.0), Vector3(0, 35, 0)],
	["room407_batch2/books.glb", Vector3(1.25, 0.0, -5.0), Vector3(0, 50, 0)],
]
const CH4_MESS_NAME := "MapLookCh4Mess"
## T-288: three loose groups beside the desk, backpack and fridge, in
## the gaps outside the manager's route. Room-local x, z, yaw in degrees.
const PAGES := [
	Vector3(2.68, -4.43, -8), Vector3(2.72, -4.15, 16), Vector3(2.64, -4.07, 8),
	Vector3(2.73, -4.80, 84), Vector3(3.47, -4.54, 14), Vector3(3.59, -4.27, 69),
	Vector3(3.80, -4.21, -7), Vector3(3.72, -4.81, 81), Vector3(4.35, -3.77, 3),
	Vector3(4.46, -3.64, 59), Vector3(4.71, -3.74, 77), Vector3(4.50, -3.39, 18),
	Vector3(4.38, -3.22, -12), Vector3(4.53, -3.03, 5), Vector3(4.67, -2.85, -64),
	Vector3(4.83, -2.87, -88),
]


static func is_on() -> bool:
	return MAP_LOOK.is_on()


## 0..1: how lit the tube is right now.
static func tube_level(tube: OmniLight3D) -> float:
	if tube == null or not tube.is_visible_in_tree():
		return 0.0
	return clampf(tube.light_energy / maxf(float(tube.get("flicker_energy")), 0.01), 0.0, 1.0)


## room407.gd's environment for the camera inside the room, with the tube's bounce at this level.
static func environment(dark: Dictionary, level: float) -> Dictionary:
	if level <= 0.0:
		return dark
	var lit := dark.duplicate()
	for property: String in TUBE_BOUNCE:
		lit[property] = lerp(dark[property], TUBE_BOUNCE[property], level)
	return lit


## Puts the balcony on its own layer and adds its lamps under room. Returns [night, spill, spill]. Call it once
## everything is in place (after room407.gd carried the props to their anchors).
static func balcony_lights(room: Node3D, furnished: Node3D) -> Array[OmniLight3D]:
	var to_room := room.global_transform.affine_inverse()
	for mesh: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if furnished.has_node("outside") and furnished.get_node("outside").is_ancestor_of(mesh):
			continue
		if BALCONY.has_point((to_room * mesh.global_transform * mesh.get_aabb()).get_center()):
			mesh.layers |= BALCONY_LAYER
	var lights: Array[OmniLight3D] = []
	for row: Array in [["MapLookBalconyNight", BALCONY_NIGHT, BALCONY_NIGHT_AT], ["MapLookBalconySpillEast", BALCONY_SPILL, BALCONY_SPILL_AT[0]],
			["MapLookBalconySpillWest", BALCONY_SPILL, BALCONY_SPILL_AT[1]]]:
		var light := OmniLight3D.new()
		light.name = row[0]
		light.set_meta(&"map_look", true)
		for property: String in row[1]:
			light.set(property, row[1][property])
		light.position = row[2]
		room.add_child(light)
		lights.append(light)
	return lights


## The night buildings behind the balcony glow faintly (see OUTSIDE_GLOW).
static func outside_glow(furnished: Node3D) -> void:
	var outside := furnished.get_node_or_null("outside")
	if outside == null:
		return
	for mesh: MeshInstance3D in outside.find_children("*", "MeshInstance3D", true, false):
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(surface) as StandardMaterial3D
			if source == null:
				continue
			if source.resource_name in ["OutsideFacade", "OutsideConcrete"]:
				var masonry := ShaderMaterial.new()
				masonry.shader = load("res://rendering/balcony_masonry_look.gdshader")
				masonry.set_shader_parameter("noise", load(Room407Furnish.SHELL_TEX + "noise.png"))
				masonry.set_shader_parameter("plaster", source.albedo_texture)
				masonry.set_shader_parameter("slab", source.resource_name == "OutsideConcrete")
				mesh.set_surface_override_material(surface, masonry)
				continue
			if not OUTSIDE_GLOW.has(source.resource_name):
				continue
			var material := mesh.get_active_material(surface).duplicate() as StandardMaterial3D
			if material == null:
				continue
			mesh.set_surface_override_material(surface, material)
			# The night fog of the look is near black and would swallow them.
			material.disable_fog = true
			material.emission_enabled = true
			material.emission = OUTSIDE_GLOW_COLOR
			material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			material.emission_texture = material.albedo_texture
			material.emission_energy_multiplier = OUTSIDE_GLOW[source.resource_name]


## The four nets get the tulle shader on their weave surfaces (the hems keep their cotton).
static func nets(room: Node3D) -> void:
	var materials := {}
	for prop_name: String in NET_PROPS:
		var prop := room.find_child(prop_name, true, false)
		if prop == null:
			continue
		for mesh: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var source := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
				if source == null or source.resource_name != NET_WEAVE:
					continue
				var texture := source.albedo_texture
				if not materials.has(texture):
					var material := ShaderMaterial.new()
					material.shader = NET_SHADER
					material.set_shader_parameter("weave", texture)
					materials[texture] = material
				mesh.set_surface_override_material(surface, materials[texture])


## Keep the furnished-room cache pristine even when two rooms use opposite settings.
static func shell(furnished: Node3D) -> void:
	var copies := {}
	for part: String in ["architecture", "ceiling", "balcony"]:
		for mesh: MeshInstance3D in furnished.get_node(part).find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				var source := mesh.mesh.surface_get_material(i)
				if not source or not SHELL.has(source.resource_name):
					continue
				var key := source.resource_name
				# The divider faces away from both spill lights in view 15.
				var divider := key == "ShellExterior" and mesh.name.begins_with("Divider")
				var variant := "Divider" if divider else key
				if not copies.has(variant):
					var copy := mesh.get_active_material(i).duplicate() as ShaderMaterial
					for parameter: String in SHELL[key]:
						copy.set_shader_parameter(parameter, SHELL[key][parameter])
					if key == "ShellWall":
						copy.next_pass = preload("res://rendering/plaster_loss_look.gd").create()
					if divider:
						copy.set_shader_parameter("base_tint", Color(1.64, 1.48, 0.52))
						copy.set_shader_parameter("look_lift", 0.32)
					copies[variant] = copy
				mesh.set_surface_override_material(i, copies[variant])


## Every surface under room drawn with a PAINTED_STEEL material gets a mostly diffuse copy of it.
static func painted_steel(room: Node3D) -> void:
	var copies := {}
	for mesh: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
			if source == null or not (source.resource_name in PAINTED_STEEL) or mesh.get_surface_override_material(surface) != null:
				continue
			if not copies.has(source):
				var copy := source.duplicate() as BaseMaterial3D
				copy.metallic = PAINTED_STEEL_METALLIC
				copies[source] = copy
			mesh.set_surface_override_material(surface, copies[source])


## Chapter 4's mess on the floor (CH4_MESS), under room. MapLook calls it for the chapter 4 scene.
static func ch4_mess(room: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = CH4_MESS_NAME
	room.add_child(holder)
	for row: Array in CH4_MESS:
		var model := (load(MODELS + row[0]) as PackedScene).instantiate() as Node3D
		model.position = row[1]
		model.rotation_degrees = row[2]
		holder.add_child(model)
	if is_on():
		_scatter_pages(room)
	return holder


## One static surface for all the paper. Offset overlapping leaves slightly.
static func _scatter_pages(room: Node3D) -> void:
	var batch := SurfaceTool.new()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PAGES.size():
		var page: Vector3 = PAGES[i]
		var origin := Vector3(page.x, 0.002 + 0.0009 * (i % 3), page.y)
		var turn := Basis(Vector3.UP, deg_to_rad(page.z))
		var width := 0.16 + 0.015 * (i % 4)
		var paper := Color(0.73, 0.66, 0.54).lerp(Color(0.93, 0.91, 0.81), (i * 3 % 7) / 6.0)
		for uv: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
			batch.set_normal(Vector3.UP)
			batch.set_uv(uv)
			batch.set_color(paper)
			batch.add_vertex(origin + turn * Vector3(uv.x - 0.5, 0, (uv.y - 0.5) * 1.41) * width)
	var finish := ShaderMaterial.new()
	finish.shader = load("res://rendering/notebook_pages_look.gdshader")
	var pages := MeshInstance3D.new()
	pages.name = "MapLookPages"
	pages.mesh = batch.commit()
	pages.material_override = finish
	pages.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(pages)
