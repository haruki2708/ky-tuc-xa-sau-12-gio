class_name HingedDoorAudio
extends AudioStreamPlayer3D
## T-244: quiet leaf-mounted sounds. Door motion remains owned by HingedDoor.

const WOOD_OPEN := preload("res://audio/hinged_doors/wood_open.ogg")
const WOOD_CLOSE := preload("res://audio/hinged_doors/wood_close.ogg")
const GLASS_OPEN := preload("res://audio/hinged_doors/aluminium_glass_open.ogg")
const GLASS_CLOSE := preload("res://audio/hinged_doors/aluminium_glass_close.ogg")
const DOORS: Array[String] = ["Extension/BathroomDoor", "Extension/BalconyDoor"]

var _open_clip: AudioStream
var _close_clip: AudioStream
var _close_pending: bool = false


## Call after Protagonist.attach. Safe to repeat; unfitted doors remain untouched.
static func attach_all(room: Node3D) -> void:
	if not is_instance_valid(room):
		return
	for path: String in DOORS:
		attach(HingedDoor.of(room.get_node_or_null(path)), path == DOORS[0])


## T-286 round 2 (D-217): one door's sounds, wood (a bathroom door) or aluminium and glass (a balcony door). Also
## used for the bathroom and balcony doors of rooms 401-406 and 408 (floor4_rooms.gd). Safe to repeat.
static func attach(door: HingedDoor, wood: bool) -> HingedDoorAudio:
	if door == null or door.has_node("HingedDoorAudio"):
		return null
	var source := HingedDoorAudio.new()
	source.name = "HingedDoorAudio"
	source._open_clip = WOOD_OPEN if wood else GLASS_OPEN
	source._close_clip = WOOD_CLOSE if wood else GLASS_CLOSE
	source.bus = &"SFX"
	source.volume_db = -6.0
	source.max_db = -6.0
	source.unit_size = 1.0
	source.max_distance = 8.0
	source.max_polyphony = 1
	door.add_child(source)
	# Grip markers are on the moving leaf, so a fixed local offset follows it. A door built before its room is in the
	# tree (floor4_rooms.gd) gets the offset when it arrives.
	if not door.grips.is_empty():
		var grip: Node3D = door.grips[0]
		if source.is_inside_tree():
			source.global_position = grip.global_position
		else:
			source.tree_entered.connect(func() -> void:
				if is_instance_valid(grip) and grip.is_inside_tree():
					source.global_position = grip.global_position, CONNECT_ONE_SHOT)
	door.swung.connect(source._on_swung)
	door.settled.connect(source._on_settled)
	return source


func _on_swung(open: bool, seconds: float) -> void:
	stop()
	_close_pending = false
	# Instant chapter/reset changes and interrupted motion must never leave a latch queued.
	if not is_finite(seconds) or seconds <= 0.0:
		return
	_close_pending = not open
	if open:
		stream = _open_clip
		play()


func _on_settled(open: bool) -> void:
	stop()
	if not open and _close_pending:
		stream = _close_clip
		play()
	_close_pending = false
