extends RefCounted
## T-288: one packed texture, loaded only with MapLook. A second pass on
## the wall surface cannot project onto a nearby prop or a moving door.
const MASK := "res://assets/textures/graphics_pilot/realistic_map/wave1/plaster_loss_look.png"


static func create(dust: bool = false) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://rendering/plaster_loss_look.gdshader")
	material.set_shader_parameter("loss", load(MASK))
	material.set_shader_parameter("dust", dust)
	return material
