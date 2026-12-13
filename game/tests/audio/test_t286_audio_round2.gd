extends TestCase
## T-286 round 2 (D-217): the quiet sounds added after the map look: doors turned by hand (rooms 401-408's hinged
## doors and main doors, room 407's door, chapter 2's balcony door), the flashlight key, the extinguisher, the fire
## door, the fire bell, the stadium breaker, the chapter 4 hatch, vent and slats, a few lamp hums and two drips.
## All of them reuse clips already in the game; levels follow T-285's measurements.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const CANTEEN_LOOK := preload("res://scenes/levels/campus/canteen_look.gd")
const SEARCH_FEEDBACK := preload("res://scenes/levels/ch4/search_feedback.gd")
const PHONE_ITEM := preload("res://scripts/player/phone_item.gd")
var fixture: Node3D
var _was_on := false
var _was_read := false


func before_each() -> void:
	_was_on = MAP_LOOK.enabled
	_was_read = MAP_LOOK._args_read
	fixture = Node3D.new()
	tree.root.add_child(fixture)


func after_each() -> void:
	fixture.queue_free()
	MAP_LOOK.enabled = _was_on
	MAP_LOOK._args_read = _was_read
	await wait_frames(3)


func _one_shots(root: Node) -> Array:
	return root.find_children("SfxOneShot*", "AudioStreamPlayer3D", true, false)


func test_one_shot_is_quiet_on_the_sfx_bus_and_frees_itself() -> void:
	var player := SfxOneShot.play_at(fixture, SfxOneShot.WOOD_OPEN, Vector3(1, 2, 3), -6.0, 1.0, 8.0)
	assert_not_null(player, "a player")
	if player == null:
		return
	assert_eq(player.bus, &"SFX", "SFX bus")
	assert_eq(player.volume_db, -6.0, "its level")
	assert_eq(player.max_db, -6.0, "never louder up close")
	assert_true(player.global_position.is_equal_approx(Vector3(1, 2, 3)), "where it was asked")
	assert_true(player.playing, "plays at once")
	assert_true(player.finished.is_connected(player.queue_free), "frees itself when done")
	assert_true(SfxOneShot.play_at(null, SfxOneShot.WOOD_OPEN, Vector3.ZERO, 0.0) == null, "no host, no sound")


func test_a_door_opens_with_its_sound_and_latches_when_the_leaf_arrives() -> void:
	var opening := SfxOneShot.door_swing(fixture, Vector3.ZERO, true, 0.4)
	assert_true(opening.playing and opening.stream == SfxOneShot.WOOD_OPEN, "the open sound as it starts")
	var closing := SfxOneShot.door_swing(fixture, Vector3.ZERO, false, 0.2)
	assert_true(not closing.playing and closing.stream == SfxOneShot.WOOD_CLOSE, "the latch waits for the leaf")
	assert_eq(closing.volume_db, SfxOneShot.DOOR_DB, "T-244's door level")
	await tree.create_timer(0.3).timeout
	assert_true(is_instance_valid(closing) and closing.playing, "then latches")


func _room_door() -> RoomDoor:
	var door := RoomDoor.new()
	door.name = "RoomDoor"
	var blocker := StaticBody3D.new()
	blocker.name = "Blocker"
	door.add_child(blocker)
	var hinge := Node3D.new()
	hinge.name = "Hinge"
	door.add_child(hinge)
	fixture.add_child(door)
	return door


func test_room_doors_sound_when_the_player_turns_them_and_not_for_the_story() -> void:
	var door := _room_door()
	var hand := RoomDoorHand.fit(door, false)
	await wait_frames(1)
	door.set_open(true)
	assert_eq(_one_shots(door).size(), 0, "a door the story opens keeps its own sounds")
	door.set_open(false)
	var someone := Node.new()
	hand._on_interact(someone)
	someone.free()
	await wait_frames(1)
	assert_true(door.is_open, "the player opened it")
	assert_eq(_one_shots(door).size(), 1, "with one quiet wooden sound")


## A bathroom leaf as floor4_rooms.gd builds one: room_hinge.gd with Pivot/Leaf/Collision.
func _hinged_leaf() -> Node3D:
	var door := Marker3D.new()
	door.set_script(load("res://scenes/levels/floor4/room_hinge.gd"))
	door.name = "BathroomDoor"
	var pivot := Node3D.new()
	pivot.name = "Pivot"
	door.add_child(pivot)
	var leaf := StaticBody3D.new()
	leaf.name = "Leaf"
	pivot.add_child(leaf)
	var shape := CollisionShape3D.new()
	shape.name = "Collision"
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(0.8, 2.0, 0.04)
	leaf.add_child(shape)
	fixture.add_child(door)
	return door


func test_hinged_doors_of_rooms_401_to_408_take_room_407s_sounds() -> void:
	var hand := HingedDoor.fit(_hinged_leaf())
	assert_not_null(hand, "a hand-opened leaf")
	if hand == null:
		return
	var wood := HingedDoorAudio.attach(hand, true)
	assert_not_null(wood, "a source on the leaf")
	assert_true(wood._open_clip == HingedDoorAudio.WOOD_OPEN and wood._close_clip == HingedDoorAudio.WOOD_CLOSE, "wood")
	assert_eq(wood.volume_db, -6.0, "T-244's level")
	assert_true(HingedDoorAudio.attach(hand, true) == null, "safe to repeat")
	assert_true(HingedDoorAudio.attach(null, false) == null, "nothing without a door")
	var source := (load("res://scenes/levels/floor4/floor4_rooms.gd") as GDScript).source_code
	assert_true(source.contains("HingedDoorAudio.attach(HingedDoor.fit(door), bathroom)"),
		"floor4_rooms.gd gives each hand-opened bathroom (wood) and balcony (glass) door its sound")


func test_chapter3_events_use_quiet_existing_clips() -> void:
	assert_eq(Chapter3Director.FIRE_BELL_STREAM, "res://audio/graphics_upgrade/fire_bell_soft.ogg", "T-212's soft bell")
	assert_true(ResourceLoader.exists(Chapter3Director.FIRE_BELL_STREAM), "the bell exists")
	for clip: AudioStream in [Chapter3Director.EXTINGUISHER_BANG, Chapter3Director.FIRE_DOOR_LATCH,
			Chapter3Director.FIRE_DOOR_OPEN, Chapter3Director.STADIUM_BREAKER_ON, Chapter3Director.STADIUM_BREAKER_OFF]:
		assert_not_null(clip, "a clip already in the game")
		if clip is AudioStreamOggVorbis:
			assert_false((clip as AudioStreamOggVorbis).loop, "a one-shot: " + clip.resource_path)


func test_flashlight_clicks_only_for_the_players_key() -> void:
	assert_eq(PHONE_ITEM.FLASHLIGHT_CLICK.resource_path, "res://audio/ch1v2/cctv_switch.ogg", "the phone's own switch")
	var source: String = (load("res://scripts/player/phone_item.gd") as GDScript).source_code
	assert_eq(source.count("\t_click_flashlight()\n"), 1, "one call: the flashlight key")
	var key: int = source.find("is_action_pressed(\"flashlight\")")
	var click: int = source.find("\t_click_flashlight()\n")
	assert_true(key > 0 and click > key and click - key < 200, "the click follows the key, not set_flashlight")
	assert_false(source.substr(source.find("func set_flashlight("), 300).contains("_click"), "a flat battery is silent")


func test_chapter4_hatch_vent_and_slats_have_quiet_sounds() -> void:
	for marker: String in ["FakeCeiling", "FakeVent"]:
		assert_true(SEARCH_FEEDBACK.SOUNDS.has(marker) and SEARCH_FEEDBACK.SOUND_DB.has(marker), marker)
		assert_true(float(SEARCH_FEEDBACK.SOUND_DB[marker]) <= 0.0, marker + " no louder than its clip")
	assert_eq(BedSlat.FLIP_SOUND.resource_path, "res://audio/ch1/bunk_creak.ogg", "the bunk creaks")


func _campus() -> Dictionary:
	var campus := Node3D.new()
	campus.name = "Campus"
	for floor_name: String in ["KitDetail1", "KitDetail2", "KitDetail3"]:
		var kit := Node3D.new()
		kit.name = floor_name
		var building := campus.get_node_or_null("BuildingB") as Node3D
		if building == null:
			building = Node3D.new()
			building.name = "BuildingB"
			campus.add_child(building)
		building.add_child(kit)
		var lamp := OmniLight3D.new()
		lamp.name = "Light21"
		kit.add_child(lamp)
	var canteen := Node3D.new()
	canteen.name = "Canteen"
	campus.add_child(canteen)
	for lamp_name: StringName in CANTEEN_LOOK.OLD_LAMPS:
		var lamp := OmniLight3D.new()
		lamp.name = lamp_name
		canteen.add_child(lamp)
	fixture.add_child(campus)
	var director := Node3D.new()
	director.name = "Director"
	fixture.add_child(director)
	return {"campus": campus, "canteen": canteen, "director": director}


func test_a_few_lamps_hum_and_two_places_drip() -> void:
	MAP_LOOK.enabled = false
	MAP_LOOK._args_read = true
	var rig := _campus()
	var campus := rig.campus as Node3D
	var holder := CampusAudioSetup.apply(rig.director as Node, campus, null)
	for path: String in CampusAudioSetup.BUILDING_B_HUMS:
		var hum := campus.get_node_or_null(path + "/LightHum") as LightHum
		assert_not_null(hum, path)
		if hum != null:
			assert_true(is_equal_approx(hum.volume_db, CampusAudioSetup.HUM_DB) and hum.max_distance <= 6.0 and hum.bus == &"Ambience",
				path + ": quiet, near the lamp only")
	assert_not_null(campus.get_node_or_null(CampusAudioSetup.CANTEEN_HUM_LOOK_OFF + "/LightHum"), "canteen, look off")
	for entry: Array in CampusAudioSetup.DRIPS:
		var drip := holder.get_node_or_null(String(entry[0])) as AmbientEmitter
		assert_not_null(drip, String(entry[0]))
		if drip != null:
			assert_eq(drip.playback_mode, AmbientEmitter.PlaybackMode.RANDOM_INTERVAL, "drop by drop")
			assert_true(drip.interval_min >= 6.0 and drip.interval_max <= 15.0, "sparse")
			assert_true(is_equal_approx(drip.volume_db, CampusAudioSetup.DRIP_DB), "quiet")
			assert_eq(drip.clips.size(), 3, "three drops")
	# Again: nothing doubles.
	CampusAudioSetup.apply(rig.director as Node, campus, null)
	assert_eq(campus.find_children("LightHum", "", true, false).size(), CampusAudioSetup.BUILDING_B_HUMS.size() + 1,
		"one hum per lamp")


func test_with_the_look_the_canteen_hums_on_three_tubes() -> void:
	MAP_LOOK.enabled = true
	MAP_LOOK._args_read = true
	var rig := _campus()
	CampusAudioSetup.apply(rig.director as Node, rig.campus as Node3D, null)
	var canteen := rig.canteen as Node3D
	assert_true(canteen.get_node_or_null(CampusAudioSetup.CANTEEN_HUM_LOOK_OFF.trim_prefix("Canteen/") + "/LightHum") == null,
		"the hidden ceiling lamp does not hum")
	CANTEEN_LOOK.apply(canteen)
	var hums := canteen.get_node(CANTEEN_LOOK.HOLDER).find_children("LightHum", "", true, false)
	assert_eq(hums.size(), CANTEEN_LOOK.HUM_TUBES.size(), "three tubes hum")
	for hum: Node in hums:
		assert_true(is_equal_approx((hum as LightHum).volume_db, CampusAudioSetup.HUM_DB), "quietly")
