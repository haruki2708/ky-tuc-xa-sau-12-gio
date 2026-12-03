extends RefCounted
## T-278 (R3 of docs/design/MAP_REALISM_PLAN.md; D-200, D-208): building B's stairs, halls and lobby in the look of the
## owner's reference pictures (build/graphics/anh_gpt/05_cau_thang_chinh .. 09_tang_1_sanh). Used only while MapLook
## is on (`-- --look=1`), which calls apply() for the campus scene; with it off building B is as before.
##
## Here: the collapsed stairs. The wave-1 stair models pile their rubble from low-polygon shards; the look draws
## rebuilt piles in their place (art_source/graphics_upgrade/map_look/r3/build_r3_rubble.py: the same pieces in the
## same places as broken concrete, so the piles keep their shape and the scene's colliders still fit).
## The rest of R3 is not here: the dark interiors are MapLook's INTERIORS, the dados and floors are look_* values in
## the wave-1 and wave-2 materials (rendering/room407_shell.gdshader).

const WAVE1 := "res://assets/models/graphics_pilot/realistic_map/wave1/"
## [the wave-1 stairs under BuildingB, its node the look hides, the model drawn instead]
const PILES := [
	["FireStairs/W1Stairs", "Rubble", "fire_stairs_rubble_look.glb"],
	["FireStairs/W1Stairs", "Upper", "fire_stairs_upper_look.glb"],
	["MainStairs/W1Stairs", "Upper", "main_stairs_upper_look.glb"],
]
const PILE_PREFIX := "MapLook"


static func apply(building: Node3D) -> void:
	for row: Array in PILES:
		var stairs := building.get_node_or_null(row[0]) as Node3D
		var old := stairs.find_child(row[1], true, false) as Node3D if stairs != null else null
		if old == null:
			continue
		var model := (load(WAVE1 + row[2]) as PackedScene).instantiate() as Node3D
		model.name = PILE_PREFIX + row[1]
		# The look model is in the stairs model's own space, as the node it stands in for.
		old.get_parent().add_child(model)
		old.visible = false
