extends Node3D
## T-265 round 2 (D-185): the realistic library (library.tscn Real: the three floors' insides, the stairs and the railing
## along the well, the counter, the librarian's chair, the map, the reading tables, the stacks and books, the loose pieces
## and the mess, the doors, the barricade, the facade) and the ring of ground round it (campus.tscn StripLibrary). Visual
## only: the added colliders are Real/Added's own bodies; no light or sound here.
## - Books: each cluster's near mesh (Books_*, one quad per spine) draws within NEAR metres of its centre, its far mesh
##   (BooksFar_*, a block per board) beyond, so exactly one of them draws.
## - Floors: what furnishes a floor (FLOORS) draws while the camera is in the library on that floor or one floor away
##   (the well and the stairs see one floor up or down; nothing appears late on the stairs), and floor 1's for a camera
##   outside within OUTSIDE metres of the walls (the doors' glass); the windows are dark glass and curtains. With no
##   camera (tests) everything draws.
## - The insides' shells, the stairs and the barricade draw for a camera in the library or within INTERIOR_REACH metres of its
##   walls; the ground floor's grilles, the drains' slotted covers, the window frames and the roof's tanks within RANGES of their centres.
## - Small and flat things cast no shadow (the library's lights cast none; the torch does).
const MAP_LOOK := preload("res://rendering/map_look.gd")
const FLOORS := {"Counter": 0, "LibrarianChair": 0, "Map": 0, "Shelves_F1": 0, "Fill_F1": 0, "Tables": 1, "Shelves_F2": 1,
	"Fill_F2": 1, "Shelves_F3N": 2, "Shelves_F3S": 2, "Fill_F3": 2}
const INTERIOR := ["Shell_F1", "Shell_F2", "Shell_F3", "Stairs", "Barricade"]
const INTERIOR_REACH := 25.0
const RANGES := {"Grilles": 80.0, "Drains": 60.0, "Frames": 150.0, "Extras": 150.0}
const LEVELS := [-9.9, -6.6, -3.3]
const FLOOR_H := 3.3
## The library's walls (world x 45..85, z 195..225).
const WALLS := Rect2(45.0, 195.0, 40.0, 30.0)
const OUTSIDE := 12.0
const NEAR := 14.0
const NO_SHADOW := ["Mess", "Fill", "Floor", "Ceiling", "Battens", "Sills", "Windows", "WellEdge", "CurtainGlass", "Grilles", "Roof",
	"Extras", "Bands", "RuleBook", "MapPrint", "MapGlass", "BackLeafGlass", "FrontDoorGlass", "Verge", "Apron", "Paved", "Drains"]

var _groups: Array[Array] = [[], [], []]
var _interior: Array[Node3D] = []


func _ready() -> void:
	for child in get_children():
		var level: int = FLOORS.get(String(child.name), -1)
		if level >= 0:
			_groups[level].append(child)
		elif String(child.name) in INTERIOR:
			_interior.append(child as Node3D)
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var name := String(mesh.name)
		if RANGES.has(name):
			mesh.visibility_range_end = RANGES[name]
		if name.begins_with("BooksFar_"):
			mesh.visibility_range_begin = NEAR
		elif name.begins_with("Books_"):
			mesh.visibility_range_end = NEAR
		if name.begins_with("Books") or name in NO_SHADOW:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if name == "MapPrint" and MAP_LOOK.is_on():
			_matte_print(mesh)
		if name == "BackFrame" and MAP_LOOK.is_on():
			_back_finish(mesh)
	# The new back leaf hangs under BackDoor/Hinge (room_door.gd swings it), outside this node.
	var leaf := get_node_or_null("../BackDoor/Hinge/LeafReal")
	if leaf != null:
		for mesh: MeshInstance3D in leaf.find_children("*", "MeshInstance3D", true, false):
			if mesh.name == &"BackLeaf" and MAP_LOOK.is_on():
				_back_finish(mesh)
			if String(mesh.name) in NO_SHADOW:
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_process(not _groups[0].is_empty())


## T-288: only the painted leaf and both wood trims. W5DoorPaint and W1Wood
## are shared with other buildings. Keep the glass, lock and guides intact.
static func _back_finish(mesh: MeshInstance3D) -> void:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as ORMMaterial3D
		if source == null or source.resource_name not in ["W5DoorPaint", "W1Wood"]:
			continue
		var paint := source.resource_name == "W5DoorPaint"
		var local := source.duplicate() as ORMMaterial3D
		# Compensate for the strong green cast already baked into the paint.
		local.albedo_color = Color(1.48, 1.35, 1.64) if paint else Color(1.92, 1.67, 1.35)
		mesh.set_surface_override_material(i, local)


## T-283, 17/09: the torch hid the central paths. Only the glass should catch a highlight.
func _matte_print(mesh: MeshInstance3D) -> void:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		if source != null and source.resource_name == "W8MapPrint":
			var paper := source.duplicate() as StandardMaterial3D
			paper.roughness = 0.95
			paper.metallic_specular = 0.08
			paper.albedo_color = Color(0.78, 0.78, 0.78)
			mesh.set_surface_override_material(i, paper)


## Which floors' furnishings draw for a camera at `at` (world).
static func floors_shown(at: Vector3) -> Array[bool]:
	var flat := Vector2(at.x, at.z)
	var shown: Array[bool] = [false, false, false]
	if WALLS.has_point(flat):
		for level in 3:
			shown[level] = at.y >= LEVELS[level] - FLOOR_H - 0.3 and at.y < LEVELS[level] + 2.0 * FLOOR_H + 0.3
	else:
		var gap := maxf(maxf(WALLS.position.x - flat.x, flat.x - WALLS.end.x), maxf(WALLS.position.y - flat.y, flat.y - WALLS.end.y))
		shown[0] = gap < OUTSIDE and at.y < LEVELS[1] + 1.0
	return shown


## Whether the insides' shells and the stairs draw for a camera at `at` (world).
static func interior_shown(at: Vector3) -> bool:
	var flat := Vector2(at.x, at.z)
	var gap := maxf(maxf(WALLS.position.x - flat.x, flat.x - WALLS.end.x), maxf(WALLS.position.y - flat.y, flat.y - WALLS.end.y))
	return gap < INTERIOR_REACH


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var inside := interior_shown(camera.global_position)
	for node in _interior:
		if node.visible != inside:
			node.visible = inside
	var shown := floors_shown(camera.global_position)
	for level in 3:
		for node: Node3D in _groups[level]:
			if node.visible != shown[level]:
				node.visible = shown[level]
