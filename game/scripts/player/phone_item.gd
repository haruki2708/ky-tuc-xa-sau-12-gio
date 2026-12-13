extends Node3D
## Physical phone only. The screen/call flow belongs to lane D and core.

signal battery_empty

## T-286 round 2 (D-217): a soft click when the player turns the flashlight on or off (the CCTV app's switch,
## -46 LUFS: very quiet). Only the player's own key clicks; a flat battery or putting the phone away is silent.
const FLASHLIGHT_CLICK := preload("res://audio/ch1v2/cctv_switch.ogg")
const FLASHLIGHT_CLICK_DB := 0.0

@export_range(0.0, 100.0) var battery: float = 100.0:
	set(value):
		battery = clampf(value, 0.0, 100.0) if is_finite(value) else 0.0
		if is_node_ready():
			_sync_battery()
@export var drain_per_second_flashlight: float = 0.2
@export var drain_per_second_call: float = 0.05

@onready var model: Node3D = $Model
@onready var flashlight: SpotLight3D = $Flashlight

var raised: bool = false
var in_call: bool = false
var _charge_rate: float = 0.0
var _reported_percent: int = -1
var _empty: bool = false
var decoy: PhoneDecoy
var away: bool = false
var _return_raised: bool = false
var _return_flashlight: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	model.hide()
	flashlight.hide()
	_sync_battery()


func _unhandled_input(event: InputEvent) -> void:
	var ancestor: Node = get_parent()
	while ancestor != null:
		if ancestor.has_method("keyboard_input_blocked"):
			if ancestor.call("keyboard_input_blocked"):
				return
			break
		if ancestor.has_method("controls_locked"):
			if ancestor.call("controls_locked"):
				return
			break
		ancestor = ancestor.get_parent()
	if event.is_echo():
		return
	if InputMap.has_action("throw_phone") and event.is_action_pressed("throw_phone"):
		if throw_decoy():
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("phone"):
		set_raised(not raised)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("flashlight"):
		var was_on := flashlight.visible
		set_flashlight(not flashlight.visible)
		if flashlight.visible != was_on:
			_click_flashlight()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	var drain: float = maxf(0.0, drain_per_second_flashlight) if flashlight.visible else 0.0
	if in_call:
		drain += maxf(0.0, drain_per_second_call)
	set_battery(battery + (_charge_rate - drain) * delta)


func set_raised(value: bool) -> void:
	value = value and not away
	if raised == value:
		return
	raised = value
	model.visible = raised
	EventBus.phone_raised.emit(raised)


## T-286 round 2: the flashlight key's click, on the UI side (the phone is in the player's hand).
func _click_flashlight() -> void:
	var click := get_node_or_null("FlashlightClick") as AudioStreamPlayer
	if click == null:
		click = AudioStreamPlayer.new()
		click.name = "FlashlightClick"
		click.stream = FLASHLIGHT_CLICK
		click.bus = &"SFX"
		click.volume_db = FLASHLIGHT_CLICK_DB
		add_child(click)
	click.play()


func set_flashlight(value: bool) -> void:
	value = value and battery > 0.0 and not away
	if flashlight.visible == value:
		return
	flashlight.visible = value
	EventBus.flashlight_toggled.emit(value)


func throw_decoy() -> bool:
	var player: Node = _player()
	var count: int = clampi(int(GameState.get_flag(&"ch4_phone_charges", 0)), 0, 3)
	if away or GameState.chapter != 4 or count <= 0 or not CarryItem.player_can_use(player):
		return false
	if player.has_method("is_hidden") and player.call("is_hidden"):
		return false
	var camera: Camera3D = get_parent() as Camera3D
	if camera == null:
		return false
	var destination: Dictionary = PhoneDecoy.landing_point(camera)
	if destination.is_empty():
		return false
	_return_raised = raised
	_return_flashlight = flashlight.visible
	away = true
	set_raised(false)
	set_flashlight(false)
	GameState.set_flag(&"ch4_phone_charges", count - 1)
	decoy = PhoneDecoy.new()
	decoy.charges_left = count - 1
	add_child(decoy)
	decoy.launch(camera.global_position, destination.position, model)
	decoy.returned.connect(_return_phone)
	return true


func _player() -> Node:
	var node: Node = get_parent()
	while node != null and not node.has_method("keyboard_input_blocked"):
		node = node.get_parent()
	return node


func _return_phone() -> void:
	away = false
	decoy = null
	var player: Node = _player()
	if CarryItem.player_can_use(player):
		set_raised(_return_raised)
		set_flashlight(_return_flashlight)


func set_in_call(value: bool) -> void:
	in_call = value


func set_battery(percent: float) -> void:
	battery = percent


func charge(percent_per_second: float) -> void:
	# A persistent rate; charge(0) disconnects the charger. Drain still applies.
	_charge_rate = maxf(0.0, percent_per_second) if is_finite(percent_per_second) else 0.0


func _sync_battery() -> void:
	var percent: int = int(ceilf(battery))
	if percent != _reported_percent:
		_reported_percent = percent
		EventBus.phone_battery_changed.emit(float(percent))
	if battery <= 0.0:
		set_flashlight(false)
		if not _empty:
			_empty = true
			battery_empty.emit()
	else:
		_empty = false


func _exit_tree() -> void:
	if raised:
		EventBus.phone_raised.emit(false)
	if is_instance_valid(flashlight) and flashlight.visible:
		EventBus.flashlight_toggled.emit(false)
