extends Node3D
## Environment APIs only. No rules, damage, death or puzzle decisions.

const SURFACE := preload("res://rendering/room407_surface.gdshader")
## T-274 (R1): the room in the look of the reference pictures, only while MapLook is on (room407_look.gd).
const LOOK := preload("res://scenes/levels/room407/room407_look.gd")
var blood_stage: int = 0
var slashed_amount: float = 0.0
var _drip_time: float = 0.0
var desk_lamp_on: bool = true
## T-215 (D-102): the approved furnished room draws the room; the PS1 meshes hide but every
## node, collision and API stays. False keeps the PS1 room (comparisons, old captures).
@export var furnished: bool = true
## T-222 (D-126, D-129): build the furnished room with the upgraded shell (approved 22/10/2026).
## False keeps the T-213 corner shell (before captures).
@export var shell_t222: bool = true
## PS1 meshes that stay: story states, puzzles and clue props (paths under Room407).
const KEEP_PS1: Array[String] = ["Anchors", "Details/BloodSeep", "Details/BloodPools", "Details/SlashRips",
	"Details/Debris", "Details/CleaningRag", "Ch2Bathroom", "Cables", "Zones",
	# T-266 (D-187, C2): the vent and ceiling hatch (wave 9 models, all four chapters).
	"Wave9Fixtures"]
## Inside KEEP_PS1, the PS1 meshes that a furnished model draws instead.
const REPLACED_PS1: Array[String] = ["Anchors/VietLocker/Back", "Anchors/VietLocker/West",
	"Anchors/VietLocker/East", "Anchors/VietLocker/Shelf*", "Anchors/VietLocker/Pivot",
	"Anchors/PhucMattress/Pivot", "Anchors/TeamPhoto", "Anchors/TrashBin/Base", "Anchors/TrashBin/Slat*",
	"Anchors/Router/Model/Case", "Anchors/Router/Model/Antenna*", "Anchors/Router/Model/Vent*",
	# D-106: the readable ch1_phuc_card (every chapter places it) draws the card.
	"Anchors/PhucCard/Card", "Anchors/PhucCard/Photo", "Anchors/PhucCard/Head",
	# T-245 (D-163): the rag is the green cloth on the rack, Viet's shirt and Dat's lock are real things.
	"Anchors/RagSpot/Model", "Anchors/ShirtSpot/Model", "Anchors/DatLocker/CombinationLock",
	"Anchors/DatLocker/Wheel*", "Anchors/DatLocker/Shackle"]
## T-245 (D-163): Viet's shirt lies on the furnished locker's own top shelf (VIET_SHIRT_SHELF, in
## the half behind its door), not where the PS1 locker had a shelf: chest high, where it is seen
## and reached standing before the open locker (the shelf at 0.75 m was reached from a patch of floor
## a hand wide, and chapter 1's search zone stood between the eyes and it).
const VIET_SHIRT_SHELF := 1.34
const FURNISHED_ANCHORS := {"Anchors/ShirtSpot": Vector3(0.36, VIET_SHIRT_SHELF + 0.02, -1.44)}
## T-245: the rag is taken by the cloth this far under its top edge on the bar.
const RAG_GRAB_DROP := 0.03
## T-222: the upgraded shell shows the balcony, so the chapter-2 towel (TowelSpot, carry item) moves
## onto the balcony line and is drawn by a Tripo towel (BalconyTowel) instead of the PS1 one.
const T222_ANCHORS := {"Anchors/TowelSpot": Vector3(2.8, 2.15, -7.85)}
const T222_REPLACED_PS1: Array[String] = ["Anchors/TowelSpot/Model"]
const T222_FOLLOW := {"BalconyTowel": "Anchors/TowelSpot/Model"}
## T-222 (D-127): the balcony door's hinge and collision; the shell's Tripo leaf swings on it.
const BALCONY_DOOR := preload("res://scenes/levels/room407/balcony_door.tscn")
## Furnished props carried by a moving PS1 node (net stir and hide, mattress lift, slashed pillow).
const FOLLOW := {"NetViet": "BunkA/Net_Viet", "NetPhuc": "BunkA/Net_Phuc", "NetTrung": "BunkB/Net_Trung",
	"NetDat": "BunkB/Net_Dat", "MattressPhuc": "Anchors/PhucMattress/Pivot",
	"BlanketPhuc": "Anchors/PhucMattress/Pivot", "PillowPhuc": "Anchors/PhucMattress/Pivot",
	"PillowTrung": "Details/TrungPillow",
	# T-245 (D-163): chapter 2's carry items show (and hide, once taken) these furnished things.
	"RackRag": "Anchors/RagSpot/Model", "ShirtViet": "Anchors/ShirtSpot/Model"}
## The playable corridor wall reaches z = -0.1 while the pilot shell's door wall face is z = 0:
## the door wall, the things on it and its decals come 0.105 m into the room.
const DOOR_WALL_SHIFT := -0.105
const DOOR_WALL_PARTS: Array[String] = ["architecture/FrontWallWest", "architecture/FrontWallEast",
	"architecture/DoorLintel", "fixtures/RoomDoor", "TripoProps/Conduits",
	# T-222 shell only.
	"frames/RoomDoorFrame", "floor/FrontSkirtingWest", "floor/FrontSkirtingEast"]
## D-133: the Tripo room door leaf is 5 cm narrower than the shell's doorway on its latch side, where
## the old corridor wall showed through; a strip of the frame's paint (room space, after the shift) shuts it.
const DOOR_STOP := AABB(Vector3(1.5, 0.0, -0.115), Vector3(0.05, 2.1, 0.05))
## Chapter 2 water starts this far below the top of the furnished shower model (under its rose).
const SHOWER_ROSE_DROP := 0.11
const TUBE_ENERGY := 1.2
## D-104: inside the room the night and the lit tube look like the approved pilot
## (previews/room_centre_torch_after.png, room_centre_tube_after.png); the corridor keeps floor 4's night.
## D-113 (owner): with the lights off the room is near black: things show faintly only up close and
## the torch is needed. A dark fog swallows what is far; the ambient keeps a trace for what is near.
const INSIDE := AABB(Vector3(0.1, -0.5, -6.95), Vector3(7.8, 4.0, 6.95))
const ROOM_ENVIRONMENT := {"ambient_light_color": Color(0.48, 0.57, 0.7), "ambient_light_energy": 0.015,
	"fog_light_color": Color(0.012, 0.014, 0.018), "fog_density": 0.06}
## D-113: the furnished room's night lights (moon through the balcony door, bathroom bulb) dimmed.
const NIGHT_LIGHTS := {"WindowBlue": 0.2, "Extension/BathLight": 0.06}
## D-133 (owner): the torch was too bright; inside it is as strong as everywhere else, only wider.
const ROOM_TORCH := {"light_energy": 1.5, "spot_angle": 38.0, "spot_angle_attenuation": 1.3,
	"spot_range": 10.0, "light_size": 0.025}
const TUBE_LIGHT := {"light_color": Color(0.88, 0.94, 0.80), "omni_range": 9.0, "light_size": 0.25,
	"shadow_enabled": true, "flicker_energy": 2.6}
## Seconds to blend between the corridor and the room look at the door.
const BLEND_TIME := 0.35
## D-105: planar mirrors (mirror.gd) on the glass of the furnished mirrors, in model space:
## glass centre, size, yaw of its outward normal (both models face their glass to -Z) and the
## angle in radians the glass leans back (about 1 degree; measured by ray casts on the models).
const MIRROR := preload("res://scenes/levels/mirror.tscn")
const MIRROR_SHADER := preload("res://rendering/mirror_surface_hd.gdshader")
const MIRROR_GLASS := {
	"MirrorSmall": {"centre": Vector3(0.0, 0.289, 0.037), "size": Vector2(0.38, 0.448), "yaw": PI, "lean": 0.017},
	"FullMirror": {"centre": Vector3(0.0, 0.604, -0.072), "size": Vector2(0.384, 1.146), "yaw": deg_to_rad(166.8),
		"lean": 0.022},
}
## Reflection texels per metre of glass, capped so the tall mirror stays cheap.
const MIRROR_TEXELS := 1000.0
const MIRROR_MAX_TEXELS := 800
## T-226 (D-136, owner: the standing fan, plugged in, should be running): its Rotor
## (split_standing_fan.py) turns on its local Y. 4.5 turns a second is 27 degrees a frame at 60 FPS,
## clear of the five blades' 72-degree repeat; two fainter copies trail behind as motion blur.
const FAN_SPIN := TAU * 4.5
const FAN_TRAIL := [[-9.0, 0.35], [-18.0, 0.15]]
## A very quiet hum, heard only beside the fan (owner chose a soft one); the ceiling fan's clip, a step higher.
const FAN_HUM := preload("res://audio/ambience/ceiling_fan.ogg")
const FAN_HUM_PLAYER := {"volume_db": -24.0, "unit_size": 1.0, "max_distance": 5.0, "pitch_scale": 1.25,
	"bus": &"Ambience"}
var _furnished: Node3D
var _tubes: Array[StandardMaterial3D] = []
var _trung_blanket: Node3D
var _inside_weight: float = 0.0
var _environment: Environment
var _torch: SpotLight3D
var _mirrors: Array[Node3D] = []
var _fan_rotor: Node3D
## T-274: MapLook is on; the tube level the room lighting was last set for; the balcony lamps [night, spill, spill].
var _look := false
var _bath_color := Color.WHITE
var _tube_level := 0.0
var _balcony_lights: Array[OmniLight3D] = []


func _ready() -> void:
	# The chapter-2 screen replaces the mixer; the physical pipe stays in place.
	$Extension/ShowerMixer.visible = false
	_apply_surface($Floor/Mesh, preload("res://assets/textures/room407/room_tile.png"), Vector2(20, 12))
	for node in [$WestWall/Mesh, $EastWall/Mesh]:
		_apply_surface(node, preload("res://assets/textures/room407/room_wall.png"), Vector2(2, 1))
	for net in [$BunkA/Net_Phuc, $BunkA/Net_Viet, $BunkB/Net_Dat, $BunkB/Net_Trung]:
		PropTint.apply(net, Color(.58, .62, .58))
	if furnished:
		_furnish()
	set_blood_stage(blood_stage)
	set_slashed(slashed_amount)


func _apply_surface(mesh: MeshInstance3D, texture: Texture2D, uv_scale: Vector2) -> void:
	var material := ShaderMaterial.new()
	material.shader = SURFACE
	material.set_shader_parameter("albedo_texture", texture)
	material.set_shader_parameter("uv_scale", uv_scale)
	mesh.material_override = material


func set_blood_stage(stage: int) -> void:
	blood_stage = clampi(stage, 0, 2)
	if not is_node_ready():
		return
	$Details/BloodSeep.visible = blood_stage >= 1
	$Details/BloodPools.visible = blood_stage >= 2
	for number in [1, 2, 4]:
		var body := get_node_or_null("Anchors/Corpse%d/Body" % number)
		if body:
			body.set_blood_visible(blood_stage > 0)
	_drip_time = 0.0


func set_slashed(amount: float) -> void:
	slashed_amount = clampf(amount, 0.0, 1.0) if is_finite(amount) else 0.0
	if not is_node_ready():
		return
	var count := ceili(slashed_amount * 8.0)
	for i in range(8):
		var section := get_node("Details/TrungBedding/Section%d" % i) as Node3D
		section.visible = i >= count
		(get_node("Details/SlashRips/Rip%d" % i) as Node3D).visible = i < count
		(get_node("Details/Debris/Scrap%d" % i) as Node3D).visible = i < count
	$Details/SlashRips.visible = count > 0
	$Details/Debris.visible = count > 0
	$Details/TrungPillow.visible = slashed_amount < 1.0
	if _trung_blanket:
		_trung_blanket.visible = count == 0


func set_flicker(value: bool) -> void:
	$Room407MainLight.set_flicker(value)
	$Room407DeskLamp.set_flicker(value)


func set_bathroom_door_open(value: bool) -> void:
	$Extension/BathroomDoor.set_open(value)


func set_stuck_shake(strength: float) -> void:
	$Extension/BathroomDoor.set_stuck_shake(strength)


func set_water(on: bool, temperature: int) -> void:
	$Ch2Bathroom.set_water(on, temperature)


func set_steam(level: float) -> void:
	$Ch2Bathroom.set_steam(level)


func flash_reflection() -> void:
	$Ch2Bathroom.flash_reflection()


func set_desk_lamp(value: bool) -> void:
	desk_lamp_on = value
	$Room407DeskLamp.set_flicker(false)
	$Room407DeskLamp.light_energy = .5 if value else 0.0
	$Room407DeskLamp.visible = true


func set_plugged(cable_id: StringName, value: bool) -> bool:
	return $Cables.set_plugged(cable_id,value)


func _process(delta: float) -> void:
	if _furnished:
		_blend_room_lighting(delta)
		_update_mirror_follow()
	if _fan_rotor:
		_fan_rotor.rotate_object_local(Vector3.UP, FAN_SPIN * delta)
	if not _tubes.is_empty():
		var light := $Room407MainLight as Light3D
		var glow := TUBE_ENERGY * clampf(light.light_energy, 0.0, 1.0) if light.is_visible_in_tree() else 0.0
		for material in _tubes:
			material.emission_energy_multiplier = glow
	if blood_stage == 0:
		return
	_drip_time += delta
	for number in [1, 2, 4]:
		var drop := get_node("Details/BloodSeep/Droplet%d" % number) as Node3D
		var top := 1.45 if number != 2 else .68
		drop.position.y = lerpf(top, .03, fmod(_drip_time * .7 + number * .27, 1.0))


## T-215: build the D-102 room, hide the PS1 meshes it replaces and hang its moving parts on
## the old nodes so every script, tween and story state keeps driving them.
func _furnish() -> void:
	_furnished = Room407Furnish.build("t222" if shell_t222 else "corner")
	add_child(_furnished)
	if shell_t222:
		for path: String in T222_ANCHORS:
			(get_node(path) as Node3D).position = T222_ANCHORS[path]
	for path: String in FURNISHED_ANCHORS:
		(get_node(path) as Node3D).position = FURNISHED_ANCHORS[path]
	_seat_rag()
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if _furnished.is_ancestor_of(mesh):
			continue
		var path := String(get_path_to(mesh))
		if not _matches(path, KEEP_PS1) or _matches(path, REPLACED_PS1) or shell_t222 and _matches(path, T222_REPLACED_PS1):
			mesh.visible = false
	var props := _furnished.get_node("TripoProps")
	for path: String in DOOR_WALL_PARTS:
		var part := _furnished.get_node_or_null(path) as Node3D
		if part:
			part.position.z += DOOR_WALL_SHIFT
	if shell_t222:
		_stop_door_gap()
	for prop: Node3D in props.get_children():
		var row: Dictionary = prop.get_meta(&"placement")
		if row.get("mount", "") == "wall" and row.position[2] > -0.05:
			prop.position.z += DOOR_WALL_SHIFT
	for decal: Node3D in _furnished.get_node("Decals").get_children():
		if decal.get_meta(&"placement").project == "+z":
			decal.position.z += DOOR_WALL_SHIFT
	var follow := FOLLOW.merged(T222_FOLLOW) if shell_t222 else FOLLOW
	for prop_name: String in follow:
		_carry(props.get_node(prop_name), get_node(follow[prop_name]))
	# T-245 (D-163): Dat's lock: dat_locker.gd swings the furnished shackle about its long leg.
	var lock_pivot := props.get_node("LockDat").find_child("ShacklePivot", true, false) as Node3D
	if lock_pivot != null:
		lock_pivot.name = "Swing"
		_carry(lock_pivot, $Anchors/DatLocker/Shackle)
		($Anchors/DatLocker as Node).call("set_unlocked", $Anchors/DatLocker.get("unlocked"))
	# Viet's locker: the body stays, the door swings on hinged.gd's Pivot moved to the model's hinge.
	var locker := props.get_node("LockerViet") as Node3D
	var door_pivot := locker.find_child("DoorPivot", true, false) as Node3D
	var anchor_pivot := $Anchors/VietLocker/Pivot as Node3D
	var angle := anchor_pivot.rotation.y
	anchor_pivot.rotation.y = 0.0
	anchor_pivot.global_position = door_pivot.global_position
	for door: Node in door_pivot.get_children():
		# "Door" is already the PS1 door's collision body under the anchor's Pivot.
		door.name = "Furnished" + door.name
		_carry(door as Node3D, anchor_pivot)
	_fit_viet_locker_door(locker, anchor_pivot)
	anchor_pivot.rotation.y = angle
	var bath_pivot := $Extension/BathroomDoor/Pivot as Node3D
	angle = bath_pivot.rotation.y
	bath_pivot.rotation.y = 0.0
	_carry(_furnished.get_node("fixtures/BathroomDoor"), bath_pivot)
	bath_pivot.rotation.y = angle
	if shell_t222:
		_hang_balcony_door()
		# T-224 (D-134): the small props the manager knocks over, his path around everything else.
		Room407Obstacles.make_dynamic(self, props)
		Room407Obstacles.bake_navigation(self, $ManagerNavigation)
		# T-225 (D-135): the furniture the player walked through.
		Room407Obstacles.make_solid(props)
	_fit_mirror_effects(props.get_node("MirrorSmall"))
	_fit_shower_water(props.get_node("Shower"))
	_run_fan(props.get_node("StandingFan"))
	_trung_blanket = props.get_node("BlanketTrung")
	_tubes = Room407Furnish.tube_materials(_furnished)
	for property: String in TUBE_LIGHT:
		$Room407MainLight.set(property, TUBE_LIGHT[property])
	for path: String in NIGHT_LIGHTS:
		(get_node(path) as Light3D).light_energy = NIGHT_LIGHTS[path]
	_look = LOOK.is_on()
	if _look:
		_bath_color = ($Extension/BathLight as Light3D).light_color
		for property: String in LOOK.TUBE_LIGHT:
			$Room407MainLight.set(property, LOOK.TUBE_LIGHT[property])
		LOOK.nets(self)
		LOOK.painted_steel(self)
		if shell_t222:
			LOOK.shell()
		if shell_t222:
			_balcony_lights = LOOK.balcony_lights(self, _furnished)
			LOOK.outside_glow(_furnished)
	for prop_name: String in MIRROR_GLASS:
		_hang_mirror(props.get_node(prop_name), MIRROR_GLASS[prop_name])


## T-246: the PS1 door's box was 0.6 m wide, the furnished leaf 0.32 m: open, the rest stood in front
## of the locker as an invisible wall. The box takes the leaf's width; the locker's other half (its
## door is part of the body and never opens) gets a box of its own, the anchor's "FixedDoor".
## Called with the pivot closed.
func _fit_viet_locker_door(locker: Node3D, pivot: Node3D) -> void:
	var to_pivot := pivot.global_transform.affine_inverse()
	var leaf := AABB()
	var first := true
	for child: Node in pivot.get_children():
		if child is MeshInstance3D and String(child.name).begins_with("Furnished"):
			var box: AABB = to_pivot * (child as MeshInstance3D).global_transform * (child as MeshInstance3D).get_aabb()
			leaf = box if first else leaf.merge(box)
			first = false
	if first:
		return
	var door := pivot.get_node("Door") as StaticBody3D
	var collision := door.get_node("Collision") as CollisionShape3D
	var shape := (collision.shape as BoxShape3D).duplicate() as BoxShape3D
	shape.size.x = leaf.size.x
	collision.shape = shape
	door.position.x = leaf.get_center().x
	var body := locker.find_child("LockerBody", true, false) as MeshInstance3D
	var outer: AABB = to_pivot * body.global_transform * body.get_aabb()
	var width := outer.end.x - leaf.end.x
	if width < 0.05:
		return
	var fixed := StaticBody3D.new()
	fixed.name = "FixedDoor"
	fixed.collision_mask = 0
	var fixed_shape := CollisionShape3D.new()
	fixed_shape.name = "Collision"
	fixed_shape.shape = BoxShape3D.new()
	(fixed_shape.shape as BoxShape3D).size = Vector3(width, shape.size.y, shape.size.z)
	fixed.add_child(fixed_shape)
	pivot.get_parent().add_child(fixed)
	fixed.global_transform = pivot.global_transform * Transform3D(Basis(),
			Vector3(leaf.end.x + width / 2.0, door.position.y, door.position.z))


## T-222: Extension/BalconyDoor (balcony_door.tscn) on the shell's hinge, open as far as the shell
## built it; the Tripo leaf rides its Pivot, and the collision box is the leaf's own (no levers).
func _hang_balcony_door() -> void:
	var shell_pivot := _furnished.get_node("fixtures/BalconyDoorPivot") as Node3D
	var leaf := shell_pivot.get_node("BalconyDoor") as MeshInstance3D
	var door := BALCONY_DOOR.instantiate() as Node3D
	door.set("open_degrees", rad_to_deg(shell_pivot.rotation.y))
	$Extension.add_child(door)
	door.global_position = shell_pivot.global_position
	_carry(leaf, door.get_node("Pivot"))
	var box: AABB = leaf.transform * leaf.get_aabb()
	var shape := BoxShape3D.new()
	shape.size = box.size
	(door.get_node("Pivot/Leaf/Collision") as CollisionShape3D).shape = shape
	(door.get_node("Pivot/Leaf") as Node3D).position = box.get_center()


## D-105: a mirror.gd reflection on the model's glass, 4 mm in front of it, rendered only
## while the player is in the room, in front of the glass and looking at it.
func _hang_mirror(model: Node3D, glass: Dictionary) -> void:
	var basis := Basis(Vector3.UP, glass.yaw) * Basis(Vector3.RIGHT, -glass.lean)
	var pose := model.global_transform * Transform3D(basis, glass.centre + basis.z * 0.004)
	var mirror := MIRROR.instantiate() as Node3D
	mirror.name = "Reflective" + model.name
	var size: Vector2 = glass.size * pose.basis.get_scale().x
	mirror.mirror_size = size
	mirror.room_bounds = INSIDE
	mirror.require_in_view = true
	(mirror.get_node("Frame") as Node3D).visible = false
	var surface := mirror.get_node("Surface") as MeshInstance3D
	var quad := QuadMesh.new()
	quad.size = size
	surface.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = MIRROR_SHADER
	surface.material_override = material
	var texels := minf(MIRROR_TEXELS, MIRROR_MAX_TEXELS / maxf(size.x, size.y))
	(mirror.get_node("ReflectionViewport") as SubViewport).size = Vector2i(roundi(size.x * texels), roundi(size.y * texels))
	add_child(mirror)
	mirror.global_transform = Transform3D(pose.basis.orthonormalized(), pose.origin)
	_mirrors.append(mirror)


## The mirrors reflect the body that carries the current camera as Head/Camera3D (the player).
func _update_mirror_follow() -> void:
	var camera := get_viewport().get_camera_3d()
	var head := camera.get_parent() if camera else null
	var body := head.get_parent() as Node3D if head and head.name == &"Head" else null
	for mirror in _mirrors:
		if mirror.follow != body:
			mirror.follow = body


func _exit_tree() -> void:
	# Floor 4's Environment is shared by every instance of the scene (the ResourceLoader cache keeps floor4.tscn's
	# sub-resource): hand it back untouched, its values and the meta _blend keeps on it (T-287).
	_apply_room_lighting(0.0)
	_forget(_environment)
	_forget(_torch)
	_environment = null
	_torch = null


## Blends the world environment and the phone torch (any "Flashlight" under the camera)
## toward ROOM_ENVIRONMENT / ROOM_TORCH while the camera is inside the room.
func _blend_room_lighting(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var inside := camera != null and INSIDE.has_point(to_local(camera.global_position))
	var weight := move_toward(_inside_weight, 1.0 if inside else 0.0, delta / BLEND_TIME)
	var level := LOOK.tube_level($Room407MainLight as OmniLight3D) if _look else 0.0
	var world := get_viewport().find_world_3d()
	var environment := world.environment if world else null
	var torch := camera.find_child("Flashlight", true, false) as SpotLight3D if camera else null
	if environment != _environment or torch != _torch:
		_apply_room_lighting(0.0)
		# The one left behind (MapLook swaps in its own copy; campus leaving hands floor 4's back) loses the meta too.
		if environment != _environment:
			_forget(_environment)
		if torch != _torch:
			_forget(_torch)
		_environment = environment
		_torch = torch
	elif weight == _inside_weight and level == _tube_level:
		return
	_inside_weight = weight
	if level != _tube_level:
		_tube_level = level
		($Extension/BathLight as Light3D).light_energy = lerpf(NIGHT_LIGHTS["Extension/BathLight"], LOOK.BATH_LIT, level)
		($Extension/BathLight as Light3D).light_color = _bath_color.lerp(LOOK.BATH_COLOR, level)
		for index in range(1, _balcony_lights.size()):
			_balcony_lights[index].light_energy = LOOK.BALCONY_SPILL_LIT * level
	_apply_room_lighting(weight)


func _apply_room_lighting(weight: float) -> void:
	if is_instance_valid(_environment):
		_blend(_environment, LOOK.environment(ROOM_ENVIRONMENT, _tube_level) if _look else ROOM_ENVIRONMENT, weight)
		var room := weight > 0.5
		_environment.ssao_enabled = room or _environment.get_meta(&"outside_ssao")
		_environment.ssao_radius = 0.35 if room else _environment.get_meta(&"outside_ssao_radius")
	if is_instance_valid(_torch):
		_blend(_torch, ROOM_TORCH, weight)


## Lerps target's properties from their own values (kept in meta on first use) toward room.
static func _blend(target: Object, room: Dictionary, weight: float) -> void:
	if not target.has_meta(&"outside_lighting"):
		var outside := {}
		for property: String in room:
			outside[property] = target.get(property)
		target.set_meta(&"outside_lighting", outside)
		if target is Environment:
			target.set_meta(&"outside_ssao", (target as Environment).ssao_enabled)
			target.set_meta(&"outside_ssao_radius", (target as Environment).ssao_radius)
	var outside: Dictionary = target.get_meta(&"outside_lighting")
	for property: String in room:
		target.set(property, lerp(outside[property], room[property], weight))


## Drops the meta _blend keeps on target. Call it only after the target is back at its outside values
## (_apply_room_lighting(0.0)): the next _blend then takes those again as its own.
static func _forget(target: Object) -> void:
	if not is_instance_valid(target):
		return
	for key: StringName in [&"outside_lighting", &"outside_ssao", &"outside_ssao_radius"]:
		if target.has_meta(key):
			target.remove_meta(key)


## Chapter 2's fog sheet and manager reflection were sized for the PS1 mirror (0.5 x 0.65 m,
## centre y 1.55): fit them to the furnished mirror with the same proportions.
func _fit_mirror_effects(mirror: Node3D) -> void:
	var glass: AABB = mirror.transform * Room407Furnish.local_bounds(mirror)
	var scale_y := glass.size.y / 0.65
	var fog := $Ch2Bathroom/MirrorFog as Node3D
	fog.position = Vector3(glass.end.x + 0.01, glass.get_center().y, glass.get_center().z)
	fog.scale = Vector3(glass.size.z / 0.5, scale_y, 1.0)
	var reflection := $Ch2Bathroom/Reflection as Node3D
	reflection.position = Vector3(glass.end.x + 0.025, glass.position.y + 0.035 * scale_y, glass.get_center().z)
	reflection.scale = Vector3(0.26 * scale_y, 0.26 * scale_y, 0.025)


## T-226: the standing fan's blades turn with their trail, and it hums.
func _run_fan(fan: Node3D) -> void:
	_fan_rotor = fan.find_child("Rotor", true, false) as Node3D
	if _fan_rotor == null:
		return
	var blades := _fan_rotor.get_node("Blades") as MeshInstance3D
	for index in FAN_TRAIL.size():
		var trail: Array = FAN_TRAIL[index]
		var ghost := MeshInstance3D.new()
		ghost.name = "BladesTrail%d" % (index + 1)
		ghost.mesh = blades.mesh
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := blades.get_active_material(0).duplicate() as StandardMaterial3D
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color.a = trail[1]
		ghost.material_override = material
		_fan_rotor.add_child(ghost)
		ghost.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(trail[0])), Vector3.ZERO) * blades.transform
	var hum := AmbientEmitter.new()
	hum.name = "FanHum"
	hum.stream = FAN_HUM
	for property: String in FAN_HUM_PLAYER:
		hum.set(property, FAN_HUM_PLAYER[property])
	_fan_rotor.add_child(hum)
	# Heard only while the player is in the room, like the ceiling fan (AmbientZone).
	var zone := get_node_or_null("AmbientZone") as AmbientZone
	if zone != null:
		zone.add_emitter(hum)


## Chapter 2's water started 12 cm above the furnished shower (T-218): start it just under the rose
## (11 cm below the model's top); ShowerAudio follows the emitter.
func _fit_shower_water(shower: Node3D) -> void:
	var bounds: AABB = shower.transform * Room407Furnish.local_bounds(shower)
	($Ch2Bathroom/Water as Node3D).position.y = bounds.end.y - SHOWER_ROSE_DROP


func _stop_door_gap() -> void:
	var frame := _furnished.get_node("frames/RoomDoorFrame") as MeshInstance3D
	var stop := MeshInstance3D.new()
	stop.name = "RoomDoorStop"
	var box := BoxMesh.new()
	box.size = DOOR_STOP.size
	stop.mesh = box
	stop.material_override = frame.get_active_material(0)
	frame.get_parent().add_child(stop)
	stop.global_transform = global_transform * Transform3D(Basis(), DOOR_STOP.get_center())


## The room door leaf of the shell, for floor4.gd to hang on Door407 (null without the furnished room).
func furnished_room_door() -> Node3D:
	return _furnished.get_node_or_null("fixtures/RoomDoor") as Node3D if _furnished else null


## A Tripo prop of the furnished room by its placements name (null without the furnished room).
func furnished_prop(prop_name: String) -> Node3D:
	return _furnished.get_node_or_null("TripoProps/" + prop_name) as Node3D if _furnished else null


## T-245 (D-163): chapter 2's rag is the green cloth over the towel rack's bar: its anchor (the pick
## zone and the hand's target) sits on the cloth's room side, just under the bar, and tells the
## chapter the cloth hangs down from there ("hangs": metres the pick zone reaches down).
func _seat_rag() -> void:
	var rag := _furnished.get_node_or_null("TripoProps/RackRag") as Node3D
	if rag == null:
		return
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in rag.find_children("*", "MeshInstance3D", true, false):
		var bounds: AABB = (global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		box = bounds if first else box.merge(bounds)
		first = false
	if first:
		return
	var anchor := $Anchors/RagSpot as Node3D
	# The rack is on the east wall: the room side of the cloth is its low x.
	anchor.position = Vector3(box.position.x + 0.01, box.end.y - RAG_GRAB_DROP, box.get_center().z)
	anchor.set_meta(&"hangs", box.size.y - RAG_GRAB_DROP - 0.04)


func _carry(node: Node3D, holder: Node3D) -> void:
	node.set_meta(&"furnished", true)
	var pose := node.global_transform
	node.get_parent().remove_child(node)
	holder.add_child(node)
	node.global_transform = pose


static func _matches(path: String, patterns: Array[String]) -> bool:
	for pattern in patterns:
		if path == pattern or path.begins_with(pattern + "/") or path.match(pattern) or path.match(pattern + "/*"):
			return true
	return false
