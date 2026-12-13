extends RefCounted
## T-279 (R6 of docs/design/MAP_REALISM_PLAN.md; D-200, D-208): the canteen, kitchen and store in the look of the
## owner's reference pictures (build/graphics/anh_gpt/16_nha_an). Used only while MapLook is on (`-- --look=1`),
## which calls apply() for the campus scene; with it off the canteen is as before.
##
## Here: the hall's light. The scene lights the hall with three unshadowed lamps of 19 m (CeilingLight25/33/40 on
## the hall's middle line; MapLook.tune_light makes them 30 m), so the hall was evenly bright, the light went through
## the back wall into the kitchen and the store, and the torch's pool was lost. The pictures have a pool under each
## of the 20 tube battens (wave6/canteen_layout.py TUBES) and the kitchen and store dark but for the torch. The look
## hides the three lamps and hangs a short lamp under each batten; the back row reaches less far, so the kitchen and
## store keep MapLook's interior night (INTERIORS).
## The rest of R6 is not here: the dark interiors are MapLook's INTERIORS, the surfaces are look_* values in the
## wave-6 materials (rendering/room407_shell.gdshader).

const OLD_LAMPS: Array[StringName] = [&"CeilingLight25", &"CeilingLight33", &"CeilingLight40"]
## The battens' tubes in campus space (the canteen sits at the campus origin): x by z, under the ceiling at -5.92.
const TUBE_X: Array[float] = [175.0, 183.0, 191.0, 199.0, 207.0]
const TUBE_Z: Array[float] = [24.0, 30.0, 36.0, 41.0]
const LAMP_Y := -6.25
## The back row (z 41) is 3 m from the kitchen and store wall (z 44).
const BACK_Z := 41.0
const LAMP := {"light_color": Color(0.93, 0.96, 0.9), "light_energy": 1.0, "omni_range": 7.0,
	"omni_attenuation": 1.3, "light_size": 0.12, "light_specular": 0.5, "shadow_enabled": false,
	"distance_fade_enabled": true, "distance_fade_begin": 45.0, "distance_fade_length": 10.0}
const BACK_RANGE := 5.0
const HOLDER := "MapLookCanteenLights"
## T-286 round 2 (D-217): three of the tubes hum, quietly and only near them (CampusAudioSetup.add_hum), spread
## across the hall: west, middle, east.
const HUM_TUBES: Array[String] = ["Tube_175_30", "Tube_191_36", "Tube_207_30"]


static func apply(canteen: Node3D) -> void:
	var counter := canteen.get_node_or_null("Real/Counter")
	if counter:
		_counter_finish(counter)
	for lamp_name: StringName in OLD_LAMPS:
		var old := canteen.get_node_or_null(NodePath(lamp_name)) as Light3D
		if old != null:
			old.visible = false
	var holder := Node3D.new()
	holder.name = HOLDER
	canteen.add_child(holder)
	for x: float in TUBE_X:
		for z: float in TUBE_Z:
			var lamp := OmniLight3D.new()
			lamp.name = "Tube_%d_%d" % [int(x), int(z)]
			# MapLook.tune_light leaves a light with this meta as it is.
			lamp.set_meta(&"map_look", true)
			for property: String in LAMP:
				lamp.set(property, LAMP[property])
			if z == BACK_Z:
				lamp.omni_range = BACK_RANGE
			lamp.position = Vector3(x, LAMP_Y, z)
			holder.add_child(lamp)
	for tube: String in HUM_TUBES:
		CampusAudioSetup.add_hum(holder.get_node_or_null(tube) as Light3D)


## W6Stainless also occurs on the tanks, tables, trays and in the ward.
## Keep this treatment on the serving counter and its pans only.
static func _counter_finish(counter: Node) -> void:
	var original := load("res://assets/models/graphics_pilot/realistic_map/wave6/materials/W6Stainless.tres") as ORMMaterial3D
	var finish := ShaderMaterial.new()
	finish.shader = load("res://rendering/counter_look.gdshader")
	finish.set_shader_parameter("steel", original.albedo_texture)
	finish.set_shader_parameter("orm", original.orm_texture)
	finish.set_shader_parameter("noise", load("res://assets/textures/graphics_pilot/room407_shell/noise.png"))
	finish.set_shader_parameter("look_tint", Color(1.48, 1.44, 1.38))
	finish.set_shader_parameter("look_roughness", 0.29)
	for mesh: MeshInstance3D in counter.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i) == original:
				mesh.set_surface_override_material(i, finish)
