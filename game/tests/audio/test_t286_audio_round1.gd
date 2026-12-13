extends TestCase
## T-286 round 1 (D-217): static & scene-level verification of Ch3Environment wiring,
## outdoor/library floor surfaces, softened grass/concrete loudness, new ReverbZones, and Ch4 drizzle.

const CHAPTER3 := preload("res://scenes/main/chapter3.tscn")
const CHAPTER4 := preload("res://scenes/main/chapter4.tscn")
const FLOOR4 := preload("res://scenes/levels/floor4/floor4.tscn")

var _scenes: Array[Node] = []
var _resume: StringName
var _mouse: Input.MouseMode


func before_each() -> void:
	_resume = Chapter1Director.resume_checkpoint
	_mouse = Input.mouse_mode
	Chapter1Director.resume_checkpoint = &""
	GameState.reset()
	RuleSystem.reset()


func after_each() -> void:
	for node in _scenes:
		if is_instance_valid(node):
			node.queue_free()
	_scenes.clear()
	await wait_frames(3)
	await tree.create_timer(0.4).timeout
	GameState.reset()
	RuleSystem.reset()
	Chapter1Director.resume_checkpoint = _resume
	Input.mouse_mode = _mouse


func _spawn_chapter(packed: PackedScene, number: int) -> Node3D:
	var chapter := packed.instantiate() as Node3D
	var director := chapter.get_node("Chapter%dDirector" % number) as Chapter1Director
	director.auto_start = false
	_scenes.append(chapter)
	tree.root.add_child(chapter)
	return chapter


func _zone_contains(zone: ReverbZone, point: Vector3) -> bool:
	for child in zone.get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var local := (child as Node3D).global_transform.affine_inverse() * point
			var half := ((child as CollisionShape3D).shape as BoxShape3D).size * 0.5
			if absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z:
				return true
	return false


func test_ch3_environment_wiring_in_chapters_3_and_4() -> void:
	var ch3 := _spawn_chapter(CHAPTER3, 3)
	await wait_frames(3)
	var env3 := ch3.get_node("Chapter3Director/Ch3Environment") as Ch3Environment
	var insects3 := ch3.get_node("Floor4/Corridor/YardInsects") as AmbientEmitter
	assert_not_null(env3, "chapter 3 creates Ch3Environment")
	assert_true(env3.insect_emitters.has(insects3), "chapter 3 wires YardInsects into Ch3Environment")
	assert_true(env3.scream_points.size() >= 4, "chapter 3 wires outdoor scream points (%d)" % env3.scream_points.size())
	for point in env3.scream_points:
		assert_true(is_instance_valid(point) and point.is_inside_tree(), "scream point valid in tree")
	env3.set_area(&"stairs")
	assert_false(insects3.playing, "YardInsects silenced in chapter 3")
	ch3.queue_free()
	_scenes.erase(ch3)
	await wait_frames(3)

	var ch4 := _spawn_chapter(CHAPTER4, 4)
	await wait_frames(3)
	var env4 := ch4.get_node("Chapter4Director/Ch3Environment") as Ch3Environment
	var insects4 := ch4.get_node("Floor4/Corridor/YardInsects") as AmbientEmitter
	assert_not_null(env4, "chapter 4 inherits Ch3Environment")
	assert_true(env4.insect_emitters.has(insects4), "chapter 4 wires YardInsects into Ch3Environment")
	EventBus.chapter_started.emit(4)
	assert_false(insects4.playing, "YardInsects silenced when chapter 4 starts")


func test_floor_surfaces_and_outdoor_resolution() -> void:
	var ch3 := _spawn_chapter(CHAPTER3, 3)
	await wait_frames(3)
	var campus := ch3.get_node("Campus") as Node3D
	var ground := campus.get_node("Ground")
	assert_eq(ground.get_child_count(), 70, "all 70 campus ground tiles present")
	for tile in ground.get_children():
		assert_eq(tile.get_meta(&"surface", &""), &"grass", "ground tile %s is grass" % tile.name)
	assert_eq(campus.get_node("Garden/Paving").get_meta(&"surface", &""), &"concrete", "garden paving is concrete")
	assert_eq(campus.get_node("Gate/Court").get_meta(&"surface", &""), &"concrete", "gate court is concrete")
	assert_eq(campus.get_node("Stadium/TrackBounds").get_meta(&"surface", &""), &"grass", "stadium field base is grass")
	assert_eq(campus.get_node("Stadium/MainBleachers").get_meta(&"surface", &""), &"concrete", "main bleachers concrete")
	for path: String in ["Library/Floor2_Main", "Library/Floor2_South", "Library/Floor2_North", "Library/Stairs0", "Library/Stairs1"]:
		assert_eq(campus.get_node(path).get_meta(&"surface", &""), &"concrete", "%s is concrete" % path)
	for path: String in ["Library/Floor0_Main", "Library/Floor1_Main"]:
		assert_eq(campus.get_node(path).get_meta(&"surface", &""), &"tile", "%s stays tile" % path)
	# Spatial refinement on shared ground/stadium slabs:
	assert_eq(CampusAudioSetup.resolve_surface(&"grass", Vector3(198.0, -9.9, 166.0)), &"grass", "stadium infield is grass")
	assert_eq(CampusAudioSetup.resolve_surface(&"grass", Vector3(198.0, -9.9, 206.0)), &"concrete", "stadium running track is concrete")
	assert_eq(CampusAudioSetup.resolve_surface(&"grass", Vector3(100.0, -9.9, -15.0)), &"concrete", "avenue asphalt road is concrete")
	assert_eq(CampusAudioSetup.resolve_surface(&"grass", Vector3(80.0, -9.9, 80.0)), &"concrete", "west branch asphalt road is concrete")
	assert_eq(CampusAudioSetup.resolve_surface(&"grass", Vector3(130.0, -9.9, 80.0)), &"grass", "open campus lawn stays grass")
	var footsteps := ch3.get_node("Player/Footsteps") as FootstepPlayer
	assert_true(footsteps.surface_resolver.is_valid(), "FootstepPlayer gets campus spatial resolver")


func test_reverb_zones_cover_floor4_rooms_and_campus_spaces() -> void:
	var floor4 := FLOOR4.instantiate() as Node3D
	_scenes.append(floor4)
	tree.root.add_child(floor4)
	await wait_frames(2)
	var rooms_zone := floor4.get_node_or_null("Corridor/RoomsReverbZone") as ReverbZone
	assert_not_null(rooms_zone, "Floor4/Corridor/RoomsReverbZone exists")
	assert_eq(rooms_zone.preset, ReverbZone.Preset.ROOM, "rooms 401-406 and 408 use ROOM reverb")
	for x: float in [8.0, 12.0, 16.0, 20.0, 24.0, 28.0, 41.0]:
		assert_true(_zone_contains(rooms_zone, Vector3(x, 1.5, -3.5)), "RoomsReverbZone covers room at x=%.1f" % x)
	assert_false(_zone_contains(rooms_zone, Vector3(34.0, 1.5, -3.5)), "RoomsReverbZone excludes room 407")
	assert_false(_zone_contains(rooms_zone, Vector3(3.0, 1.5, -2.5)), "RoomsReverbZone excludes washroom")
	floor4.queue_free()
	_scenes.erase(floor4)
	await wait_frames(2)

	var ch3 := _spawn_chapter(CHAPTER3, 3)
	await wait_frames(3)
	var holder := ch3.get_node_or_null("Chapter3Director/CampusReverbZones") as Node3D
	assert_not_null(holder, "CampusReverbZones placed under director")
	var expected := {
		"BuildingBCorridors": [ReverbZone.Preset.CORRIDOR, Vector3(22.0, -6.0, 1.5)],
		"MainStairs": [ReverbZone.Preset.STAIRS, Vector3(-2.5, -4.0, -1.0)],
		"FireStairs": [ReverbZone.Preset.STAIRS, Vector3(46.5, -4.0, -1.0)],
		"CanteenHall": [ReverbZone.Preset.CANTEEN, Vector3(190.0, -8.5, 32.0)],
		"CanteenKitchenStore": [ReverbZone.Preset.ROOM, Vector3(198.0, -8.5, 48.0)],
		"Library": [ReverbZone.Preset.LIBRARY, Vector3(65.0, -5.0, 210.0)],
		"Stadium": [ReverbZone.Preset.STADIUM, Vector3(198.0, -8.0, 166.0)],
	}
	for zone_name: String in expected:
		var zone := holder.get_node_or_null(zone_name) as ReverbZone
		assert_not_null(zone, "ReverbZone %s exists" % zone_name)
		if zone != null:
			assert_eq(zone.preset, expected[zone_name][0], "%s preset matches" % zone_name)
			assert_true(_zone_contains(zone, expected[zone_name][1]), "%s covers expected point" % zone_name)
			var spec := ReverbZone.PRESETS[zone.preset]
			assert_true(spec.z <= 0.25, "%s keeps reverb wet light (%.2f)" % [zone_name, spec.z])
	assert_true(ReverbZone.PRESETS[ReverbZone.Preset.CANTEEN].x >= 0.8, "CANTEEN room_size expanded for 40x24 hall")
	assert_true(ReverbZone.PRESETS[ReverbZone.Preset.LIBRARY].y >= 0.65, "LIBRARY has book damping")


func test_softened_footsteps_levels_and_ch4_drizzle_levels() -> void:
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://../audio_source/ch3/build_report.json"))
	var checked := 0
	for entry: Dictionary in report["assets"]:
		var clip_name: String = entry["name"]
		if clip_name.begins_with("run_grass_") or clip_name.begins_with("run_concrete_"):
			checked += 1
			assert_true(float(entry["lufs"]) <= -52.0, "%s lowered near slipper_run (%.2f LUFS)" % [clip_name, float(entry["lufs"])])
			assert_true(float(entry["true_peak_db"]) <= -25.0, "%s stays soft peak (%.2f dBTP)" % [clip_name, float(entry["true_peak_db"])])
	assert_eq(checked, 8, "all 8 grass and concrete footstep clips verified")

	var steps := FootstepPlayer.new()
	steps.volume_variation_db = 0.0
	_scenes.append(steps)
	tree.root.add_child(steps)
	for surface: StringName in [&"grass", &"concrete"]:
		steps.play_footstep(surface, 0.5)
		var walk_db := steps.volume_db
		steps.play_footstep(surface, 1.0)
		var run_db := steps.volume_db
		assert_true(walk_db <= run_db - 5.5, "%s walking stays quieter than running (%.1f vs %.1f dB)" % [surface, walk_db, run_db])

	var music := Ch4Music.new()
	_scenes.append(music)
	tree.root.add_child(music)
	music.set_area(&"road")
	assert_true(music._rain.playing, "drizzle plays outdoors on road")
	assert_eq(music._rain.stream, Ch4AudioBank.clip("drizzle"))
	var outdoor_db := music._rain.volume_db
	assert_true(outdoor_db <= 0.0, "outdoor drizzle does not boost above 0 dB")
	music.set_area(&"return_b")
	assert_true(music._rain.playing, "drizzle plays outdoors on return_b")
	assert_eq(music._rain.volume_db, outdoor_db)
	music.set_area(&"library")
	assert_true(music._rain.playing, "drizzle plays muffled inside library")
	assert_true(music._rain.volume_db < outdoor_db, "library drizzle is quieter than outdoors (%.1f < %.1f)" % [music._rain.volume_db, outdoor_db])
	music.set_area(&"407")
	assert_false(music._rain.playing, "drizzle stops inside room 407")
	music.set_area(&"hospital")
	assert_false(music._rain.playing, "drizzle stops in hospital")
