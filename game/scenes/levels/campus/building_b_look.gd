extends RefCounted
## T-278 (R3 of docs/design/MAP_REALISM_PLAN.md; D-200, D-208): building B's stairs, halls and lobby in the look of the
## owner's reference pictures (build/graphics/anh_gpt/05_cau_thang_chinh .. 09_tang_1_sanh). Used only while MapLook
## is on (the default since R9). With `-- --look=0` building B is as before.
##
## Here: the collapsed stairs. The wave-1 stair models pile their rubble from low-polygon shards; the look draws
## rebuilt piles in their place (art_source/graphics_upgrade/map_look/r3/build_r3_rubble.py: the same pieces in the
## same places as broken concrete, so the piles keep their shape and the scene's colliders still fit).
## The rest of R3 is not here: the dark interiors are MapLook's INTERIORS, the dados and floors are look_* values in
## the wave-1 and wave-2 materials (rendering/room407_shell.gdshader).

const WAVE1 := "res://assets/models/graphics_pilot/realistic_map/wave1/"
## [the wave-1 stairs under BuildingB, its node the look hides, the model drawn instead]
const PILES := [
	["FireStairs/W1Stairs", "Rubble", "fire_stairs_rubble_look.glb"],
	["FireStairs/W1Stairs", "Upper", "fire_stairs_upper_look.glb"],
	["MainStairs/W1Stairs", "Upper", "main_stairs_upper_look.glb"],
]
const PILE_PREFIX := "MapLook"
const WAVE2 := "res://assets/models/graphics_pilot/realistic_map/wave2/"
const PLASTER := preload("res://rendering/plaster_loss_look.gd")


static func apply(building: Node3D) -> void:
	for row: Array in PILES:
		var stairs := building.get_node_or_null(row[0]) as Node3D
		var old := stairs.find_child(row[1], true, false) as Node3D if stairs != null else null
		if old == null:
			continue
		var model := (load(WAVE1 + row[2]) as PackedScene).instantiate() as Node3D
		model.name = PILE_PREFIX + row[1]
		# The look model is in the stairs model's own space, as the node it stands in for.
		old.get_parent().add_child(model)
		old.visible = false

	_stair_damage(building)
	_main_door(building.get_node_or_null("MainDoor") as Node3D)

	# T-281: the backs of the furniture sit just clear of the skirting. The hall
	# mounts start at the plaster face. Keep all coordinates local to BuildingB.
	var props := Node3D.new()
	props.name = "MapLookProps"
	building.add_child(props)
	_prop(props, "room203_locker", Vector3(16.40, -6.598, -2.81), -90.0)
	# 09/01: the clock hangs above the keys. The console ends at z = 0.383,
	# before the navigation strip at z = 0.5. Its top is 0.897 m above its feet.
	_prop(props, "lobby_clock", Vector3(17.31, -7.66, 0.084)).scale = Vector3.ONE * 0.82
	_prop(props, "lobby_board", Vector3(16.40, -8.17, 0.084))
	_prop(props, "lobby_key_box", Vector3(17.29, -8.24, 0.084))
	var table := _prop(props, "lobby_table", Vector3(16.76, -9.898, 0.098))
	_prop(props, "lobby_thermos", table.position + Vector3(-0.14, 0.897, 0.143))
	# 09/08: use the dark frame on W2ManagerRoom as the backing for the notices.
	_prop(props, "manager_notices", Vector3(0.236, -8.325, -2.025), 90.0)
	_prop(props, "manager_key_box", Vector3(0.164, -8.35, -2.79), 90.0, "lobby_key_box")
	_prop(props, "manager_clock", Vector3(0.164, -7.57, -3.60), 90.0, "lobby_clock")
	_prop(props, "manager_cabinet", Vector3(0.178, -9.898, -4.39), 90.0)


## T-283, lobby views 05-06. The push bar hid the padlock from inside and the
## torch washed out the glass. Keep the loops around the same outside handles.
static func _main_door(door: Node3D) -> void:
	if door == null:
		return
	# Only the visual moves. The door still owns the lock state and the hinges.
	var chain := door.get_node("Chains/Model") as Node3D
	chain.position = Vector3(0.02, 0.16, 0.0)
	for mesh: MeshInstance3D in door.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var source := mesh.mesh.surface_get_material(i) as StandardMaterial3D
			if source == null or source.resource_name not in ["W2Glass", "W1Steel", "W1Brass"]:
				continue
			var finish := source.duplicate() as StandardMaterial3D
			if source.resource_name == "W2Glass":
				finish.albedo_color = Color(0.28, 0.32, 0.31, 0.105)
				finish.roughness = 0.23
				finish.metallic_specular = 0.28
			else:
				finish.metallic = 0.42
				finish.roughness = 0.32
			mesh.set_surface_override_material(i, finish)


## T-288: keep the plaster pass local to the stair wells. In particular the
## wall beside the crack clue gets the pass, the crack mesh itself does not.
static func _stair_damage(building: Node3D) -> void:
	var loss := PLASTER.create()
	for path: String in ["MainStairs/W1Stairs", "FireStairs/W1Stairs"]:
		var stairs := building.get_node_or_null(path)
		if not stairs:
			continue
		var wall := stairs.find_child("Walls", true, false) as MeshInstance3D
		if not wall:
			continue
		for i in wall.mesh.get_surface_count():
			var source := wall.get_active_material(i)
			if source.resource_name in ["W1StairWall", "W1StairDado"]:
				var local := source.duplicate() as Material
				local.next_pass = loss
				wall.set_surface_override_material(i, local)

	var breaks := (load(WAVE1 + "stair_breaks_look.glb") as PackedScene).instantiate() as Node3D
	breaks.name = "MapLookBreaks"
	building.add_child(breaks)
	var concrete := load(WAVE1 + "materials/W1RubbleLook.tres") as Material
	for mesh: MeshInstance3D in breaks.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = concrete
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Fire landing navigation begins at z = 0.32.
	var dust := MeshInstance3D.new()
	dust.name = "FireDust"
	var plane := PlaneMesh.new()
	plane.size = Vector2(2.32, 0.30)
	dust.mesh = plane
	dust.material_override = PLASTER.create(true)
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.position = Vector3(45.3, -6.597, 0.15)
	breaks.add_child(dust)


static func _prop(parent: Node3D, id: String, at: Vector3, yaw: float = 0.0, asset: String = "") -> Node3D:
	var path := WAVE2 + (id if asset.is_empty() else asset) + "_look.glb"
	var model := (load(path) as PackedScene).instantiate() as Node3D
	model.name = id
	model.position = at
	model.rotation_degrees.y = yaw
	parent.add_child(model)
	return model
