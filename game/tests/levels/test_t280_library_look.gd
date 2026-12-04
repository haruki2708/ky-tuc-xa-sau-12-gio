extends TestCase
## T-280 (R7): the library in the look of the reference pictures, behind MapLook's switch: an INTERIORS box (dark
## inside, the phone's own torch beam, D-207) and the look values of the wave-8 materials. The library keeps its six
## lamps as they are.

const MAP_LOOK := preload("res://rendering/map_look.gd")
const MATERIALS := "res://assets/models/graphics_pilot/realistic_map/wave8/materials/"
## The capture views of build/graphics/anh_gpt/17_thu_vien (capture_atlas.gd, chapter 4): their eyes.
const EYES_INSIDE: Array[Vector3] = [Vector3(65.0, -8.3, 224.2), Vector3(80.5, -8.25, 213.6), Vector3(66.5, -8.3, 212.5),
	Vector3(61.4, -8.35, 209.4), Vector3(47.25, -8.3, 211.0), Vector3(66.2, -8.3, 201.0), Vector3(77.7, -8.3, 196.4),
	Vector3(81.0, -5.0, 210.6), Vector3(75.5, -5.0, 211.5), Vector3(61.2, -5.0, 213.0), Vector3(66.0, -5.0, 210.0),
	Vector3(80.6, -1.7, 213.4), Vector3(65.0, -1.7, 210.0), Vector3(57.7, -1.7, 213.6)]
const EYES_OUTSIDE: Array[Vector3] = [Vector3(59.0, -8.3, 180.5), Vector3(92.0, -8.3, 186.0), Vector3(98.0, -8.3, 203.0),
	Vector3(66.0, -8.3, 231.0), Vector3(40.5, -8.3, 230.0), Vector3(15, -8.2, 168)]


func _inside(at: Vector3) -> bool:
	for box: AABB in MAP_LOOK.INTERIORS:
		if box.has_point(at):
			return true
	return false


func test_the_library_box_holds_its_three_floors_and_not_its_grounds() -> void:
	for at: Vector3 in EYES_INSIDE:
		assert_true(_inside(at), "inside the library: %s" % at)
	for at: Vector3 in EYES_OUTSIDE:
		assert_false(_inside(at), "outdoors: %s" % at)


func test_look_values_are_only_on_the_look_uniforms() -> void:
	for path: String in ["W8CeilingPanel.tres", "W8CeilingConcrete.tres"]:
		var ceiling := load(MATERIALS + path) as ShaderMaterial
		assert_true(float(ceiling.get_shader_parameter("look_lift")) > 0.0, "%s: lighter with the look" % path)
		var tint: Color = ceiling.get_shader_parameter("look_tint")
		assert_true(tint.r > tint.b, "%s: warmer with the look" % path)
	for path: String in ["W8FloorCement.tres", "W8FloorCeramic.tres"]:
		var floor_material := load(MATERIALS + path) as ShaderMaterial
		assert_true(float(floor_material.get_shader_parameter("look_dry")) > 0.0, "%s: a soft sheen, not a mirror" % path)
		assert_true(float(floor_material.get_shader_parameter("look_lift")) > 0.0, "%s: lighter with the look" % path)
	assert_eq((load(MATERIALS + "W8FloorCement.tres") as ShaderMaterial).get_shader_parameter("base_tint"), Color(0.725, 0.72, 0.697, 1), "its own tint is not touched")
	for path: String in ["W8FacadeYellow.tres", "W8FacadeWhite.tres"]:
		assert_eq(float((load(MATERIALS + path) as ShaderMaterial).get_shader_parameter("look_weather")), 1.0, "%s weathered as R4, R5" % path)
