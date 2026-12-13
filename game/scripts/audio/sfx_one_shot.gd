class_name SfxOneShot
extends RefCounted
## T-286 round 2 (D-217): short, quiet one-shot sounds for interactions that had none (doors opened by hand, the
## chapter 4 search spots, the bed slats, the extinguisher, the fire door, the stadium breaker). Each plays from a
## temporary AudioStreamPlayer3D that frees itself when done. Levels follow T-285's measurements: the clip's own
## loudness plus `volume_db`, and max_db is held at volume_db so standing on the source never makes it louder.

const WOOD_OPEN := preload("res://audio/hinged_doors/wood_open.ogg")
const WOOD_CLOSE := preload("res://audio/hinged_doors/wood_close.ogg")
## T-244's level for the doors it voiced (the bathroom and balcony doors of room 407).
const DOOR_DB := -6.0
const DOOR_UNIT := 1.0
const DOOR_RANGE := 8.0


## Plays `stream` at `at` (world space) under `host`, after `delay` seconds if given. Returns the player, or null when
## there is nothing to play or nowhere to put it.
static func play_at(host: Node, stream: AudioStream, at: Vector3, volume_db: float, unit_size: float = 1.0,
		max_distance: float = 8.0, delay: float = 0.0) -> AudioStreamPlayer3D:
	if host == null or not host.is_inside_tree() or stream == null:
		return null
	var player := AudioStreamPlayer3D.new()
	player.name = "SfxOneShot"
	player.stream = stream
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.max_db = volume_db
	player.unit_size = unit_size
	player.max_distance = max_distance
	host.add_child(player)
	player.global_position = at
	player.finished.connect(player.queue_free)
	if delay > 0.0 and is_finite(delay):
		# Bound to the player itself (no lambda capture): if the scene goes first, freeing the player drops the call.
		host.get_tree().create_timer(delay, false).timeout.connect(player.play)
	else:
		player.play()
	return player


## A wooden door turned by hand: the open sound as it starts, the close (the latch) when the leaf arrives `seconds`
## later, as T-244's HingedDoorAudio does for room 407's doors.
static func door_swing(host: Node, at: Vector3, opening: bool, seconds: float) -> AudioStreamPlayer3D:
	if opening:
		return play_at(host, WOOD_OPEN, at, DOOR_DB, DOOR_UNIT, DOOR_RANGE)
	return play_at(host, WOOD_CLOSE, at, DOOR_DB, DOOR_UNIT, DOOR_RANGE, maxf(seconds, 0.0))
