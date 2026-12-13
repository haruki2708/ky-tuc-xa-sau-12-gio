class_name CampusAudioSetup
extends RefCounted
## T-286 (D-217): runtime campus surface metadata, outdoor road/track surface resolution,
## and campus ReverbZones kept outside Campus so standalone wave MD5 contracts stay intact.

const SURFACE_OVERRIDES := {
	"Garden/Paving": &"concrete",
	"Gate/Court": &"concrete",
	"Stadium/TrackBounds": &"grass",
	"Library/Floor2_Main": &"concrete",
	"Library/Floor2_South": &"concrete",
	"Library/Floor2_North": &"concrete",
	"Library/Stairs0": &"concrete",
	"Library/Stairs1": &"concrete",
}

## Stadium grass pitch geometry (wave4/stadium_layout.py): inside TRACK_R_IN is turf, outside is track/concrete.
const STADIUM_BOUNDS := Rect2(110.0, 120.0, 176.0, 92.0)
const TRACK_CX := Vector2(155.805, 240.195)
const TRACK_CZ: float = 166.0
const TRACK_R_IN: float = 36.19

## Paved roads, walkways and concrete forecourts resting on the shared 50 x 50 m grass ground tiles.
const CONCRETE_RECTS: Array[Rect2] = [
	Rect2(0.0, -19.0, 220.0, 8.0),      # Avenue
	Rect2(76.0, -15.0, 8.0, 210.0),     # WestBranch
	Rect2(306.0, -30.0, 8.0, 199.0),    # EastBranch
	Rect2(284.0, 163.0, 28.0, 6.0),     # StadiumEastAccess
	Rect2(217.0, -20.0, 6.0, 33.0),     # GateWalkN
	Rect2(186.0, 7.0, 31.0, 6.0),       # GateWalkW
	Rect2(168.0, 13.0, 49.0, 7.0),      # CanteenFrontPaved
	Rect2(184.0, 52.0, 30.0, 6.5),      # CanteenYard
	Rect2(-1.0, 50.0, 46.0, 4.0),       # BuildingAForecourt
	Rect2(-52.0, 172.0, 84.0, 8.0),     # LectureForecourt
	Rect2(-62.0, 82.0, 64.0, 8.0),      # GymForecourt
	Rect2(43.5, 193.5, 43.0, 33.0),     # LibraryApron
]

## T-286 round 2 (D-217): a fluorescent hum at a few lamps only, 2 dB under floor 4's (fluorescent_hum.ogg, -44
## LUFS), heard within a few metres. Building B: the middle lamp of floors 1-3. The canteen hall's hums hang on
## the look's tube lamps (canteen_look.gd); with the look off, on its middle ceiling lamp.
const HUM_DB := -12.0
const HUM_UNIT := 2.0
const HUM_RANGE := 5.0
const BUILDING_B_HUMS: Array[String] = ["BuildingB/KitDetail1/Light21", "BuildingB/KitDetail2/Light21",
	"BuildingB/KitDetail3/Light21"]
const CANTEEN_HUM_LOOK_OFF := "Canteen/CeilingLight33"
## T-286 round 2: water dripping, sparse (one drop every 6-15 s) and quiet, where the look draws wet concrete: over
## the collapsed fire stairs of building B and in the canteen store's back corner. Campus world space.
const DRIPS: Array = [["FireStairsDrip", Vector3(46.2, -6.4, -1.3)], ["CanteenStoreDrip", Vector3(207.5, -7.6, 50.6)]]
const DRIP_CLIPS: Array[AudioStream] = [preload("res://audio/sfx/water_drip_01.ogg"),
	preload("res://audio/sfx/water_drip_02.ogg"), preload("res://audio/sfx/water_drip_03.ogg")]
const DRIP_DB := -16.0

## [node_name, ReverbZone.Preset, mix_priority, center, size] in Campus world space.
const REVERB_ZONES: Array = [
	["BuildingBCorridors", ReverbZone.Preset.CORRIDOR, 1, Vector3(22.0, -4.975, -1.75), Vector3(44.0, 9.85, 11.7)],
	["MainStairs", ReverbZone.Preset.STAIRS, 2, Vector3(-2.575, -3.45, -1.2), Vector3(5.25, 12.9, 10.6)],
	["FireStairs", ReverbZone.Preset.STAIRS, 2, Vector3(46.575, -3.45, -1.2), Vector3(5.25, 12.9, 10.6)],
	["CanteenHall", ReverbZone.Preset.CANTEEN, 1, Vector3(190.0, -7.6, 32.0), Vector3(40.0, 4.6, 24.0)],
	["CanteenKitchenStore", ReverbZone.Preset.ROOM, 2, Vector3(198.0, -7.6, 48.025), Vector3(24.0, 4.6, 7.95)],
	["Library", ReverbZone.Preset.LIBRARY, 1, Vector3(65.0, -4.9, 210.0), Vector3(40.0, 10.0, 30.0)],
	["Stadium", ReverbZone.Preset.STADIUM, 1, Vector3(198.0, -3.9, 166.0), Vector3(176.0, 12.0, 120.0)],
]


static func apply(director: Node, campus: Node3D, player: Node3D) -> Node3D:
	if campus != null:
		for path: String in SURFACE_OVERRIDES:
			var body := campus.get_node_or_null(path)
			if body != null:
				body.set_meta(&"surface", SURFACE_OVERRIDES[path])
	if player != null:
		var footsteps := player.get_node_or_null("Footsteps") as FootstepPlayer
		if footsteps != null:
			footsteps.surface_resolver = Callable(CampusAudioSetup, "resolve_surface")
	if campus != null:
		for path: String in BUILDING_B_HUMS:
			add_hum(campus.get_node_or_null(path) as Light3D)
		if not MapLook.is_on():
			add_hum(campus.get_node_or_null(CANTEEN_HUM_LOOK_OFF) as Light3D)
	if director == null:
		return null
	var existing := director.get_node_or_null("CampusReverbZones") as Node3D
	if existing != null:
		return existing
	var holder := Node3D.new()
	holder.name = "CampusReverbZones"
	for entry: Array in REVERB_ZONES:
		var zone := ReverbZone.new()
		zone.name = String(entry[0])
		zone.preset = int(entry[1]) as ReverbZone.Preset
		zone.mix_priority = int(entry[2])
		zone.position = entry[3] as Vector3
		var shape_node := CollisionShape3D.new()
		shape_node.name = "Shape"
		var box := BoxShape3D.new()
		box.size = entry[4] as Vector3
		shape_node.shape = box
		zone.add_child(shape_node)
		holder.add_child(zone)
	for entry: Array in DRIPS:
		var drip := AmbientEmitter.new()
		drip.name = String(entry[0])
		drip.position = entry[1] as Vector3
		drip.playback_mode = AmbientEmitter.PlaybackMode.RANDOM_INTERVAL
		drip.clips = DRIP_CLIPS
		drip.interval_min = 6.0
		drip.interval_max = 15.0
		drip.bus = &"Ambience"
		drip.volume_db = DRIP_DB
		drip.unit_size = 3.0
		drip.max_distance = 14.0
		holder.add_child(drip)
	director.add_child(holder)
	return holder


## T-286 round 2: a quiet LightHum on `light` (follows the lamp: silent while it is hidden or off). Safe to repeat.
static func add_hum(light: Light3D) -> LightHum:
	if light == null or light.has_node("LightHum"):
		return null
	var hum := LightHum.new()
	hum.name = "LightHum"
	hum.light = light
	hum.bus = &"Ambience"
	hum.volume_db = HUM_DB
	hum.unit_size = HUM_UNIT
	hum.max_distance = HUM_RANGE
	hum.pitch_variation = 0.0
	hum.volume_variation_db = 0.0
	light.add_child(hum)
	return hum


static func inside_stadium_pitch(x: float, z: float) -> bool:
	var cx := clampf(x, TRACK_CX.x, TRACK_CX.y)
	return Vector2(x - cx, z - TRACK_CZ).length() <= TRACK_R_IN


static func resolve_surface(surface: StringName, at: Vector3) -> StringName:
	if surface != &"grass" or at.y >= -9.2:
		return surface
	var flat := Vector2(at.x, at.z)
	if STADIUM_BOUNDS.has_point(flat):
		return &"grass" if inside_stadium_pitch(at.x, at.z) else &"concrete"
	for rect: Rect2 in CONCRETE_RECTS:
		if rect.has_point(flat):
			return &"concrete"
	return surface
