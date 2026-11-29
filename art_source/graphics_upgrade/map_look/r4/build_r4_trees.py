"""T-275 (R4 round 2): the phượng tree for the reference-picture look -> wave7/tree_phuong_look.glb.

Wave 7's phượng (build_wave7_pilot.build_tree) lays six flat 2 m cards at every twig point: about 360 cards in one
plane, which reads as a solid green umbrella. The pictures show an open, layered crown: single fronds with sky between
them, drooping at the tips, flowers in clumps on top. Here: the same trunk rule (only the trunk below 3 m, radius
<= 0.22 m: the TreeTrunk collider is 0.5 x 3 x 0.5), the same four parts (Bark, Leaves, LeavesMid, Far) and materials,
so rest_real.gd can swap the file. Half the cards, each tilted its own way and bent down toward its tip, a second
sparser layer under the first, flower cards raised above the fronds.

    blender -b --factory-startup -P art_source/graphics_upgrade/map_look/r4/build_r4_trees.py

No extension, no download. The game uses the file only when the look is on (rendering/map_look.gd).
"""
import math
from pathlib import Path
import random
import sys

from mathutils import Vector

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parents[1] / "realistic_map" / "wave7"))
import build_wave7_rest as R  # noqa: E402  (sets up the wave 1/3/5 kits; its main is guarded)

P, TP = R.P, R.TP
UP = Vector((0, 0, 1))


def build_phuong_look():
	P.w1kit.reset()
	rnd = random.Random(27504)
	bark, leaves, mid, far = TP.Buf("Bark"), TP.Buf("Leaves"), TP.Buf("LeavesMid"), TP.Buf("Far")
	bm, lm = "W7BarkPhuong", "W7LeafPhuong"
	count = [0]

	def frond(at, heading, size, cell, lift=0.0, bend=0.16):
		"""One card running outward along `heading`, rolled a little about that line and drooping at its tip."""
		out = Vector((math.cos(heading), math.sin(heading), rnd.uniform(-0.05, 0.22)))
		side = Vector((-math.sin(heading), math.cos(heading), 0.0))
		normal = UP + side * rnd.uniform(-0.45, 0.45)
		origin = at + Vector((0, 0, lift))
		TP.card(leaves, lm, origin, out, normal, size, size, cell, base=0.25, bend=bend, radial_from=(0, 0, 4.0), normal_mix=0.5)
		count[0] += 1
		if count[0] % 2 == 0:
			TP.card(mid, lm, origin, out, normal, size * 1.3, size * 1.3, cell, base=0.25, bend=bend, radial_from=(0, 0, 4.0),
				normal_mix=0.5)

	TP.tube(bark, bm, [Vector((0, 0, 0)), Vector((0.02, 0, 1.5)), Vector((0.03, 0.01, 3.4))], [0.21, 0.19, 0.17], 9)
	for k in range(5):
		a = k / 5 * math.tau + rnd.uniform(-0.3, 0.3)
		d = Vector((math.cos(a) * 0.8, math.sin(a) * 0.8, 0.7))
		pts = P._limb(bark, bm, (0.03, 0.01, 3.4), d, 4.2, 0.12, 0.05, rnd, droop=0.1)
		for j in range(4):
			b = a + rnd.uniform(-0.7, 0.7)
			d2 = Vector((math.cos(b), math.sin(b), 0.15))
			sub = P._limb(bark, bm, pts[-2], d2, 2.6, 0.05, 0.015, rnd, droop=0.2, segs=3)
			for step, at in enumerate(sub[1:]):
				# Upper layer: three fronds fanned around the twig's own direction.
				for n in range(3):
					c = b + (n - 1) * 0.95 + rnd.uniform(-0.35, 0.35)
					spot = at + Vector((rnd.uniform(-0.5, 0.5), rnd.uniform(-0.5, 0.5), 0.0))
					frond(spot, c, rnd.uniform(1.6, 2.2), P.CELLS[rnd.randrange(3)], lift=rnd.uniform(0.15, 0.45))
				# Lower layer, outer twigs only: one frond hanging under the crown's rim.
				if step >= 1 and rnd.random() < 0.4:
					c = b + rnd.uniform(-1.0, 1.0)
					frond(at + Vector((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), 0.0)), c, rnd.uniform(1.5, 2.0),
						P.CELLS[rnd.randrange(3)], lift=rnd.uniform(-0.55, -0.25), bend=0.26)
				# Flowers sit above the fronds, in clumps.
				if rnd.random() < 0.55:
					c = rnd.uniform(0.0, math.tau)
					frond(at + Vector((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), 0.0)), c, rnd.uniform(1.2, 1.5), P.CELLS[3],
						lift=rnd.uniform(0.5, 0.75), bend=0.05)
	for n in (Vector((1, 0, 0)), Vector((0, 1, 0))):
		TP.card(far, "W7FarPhuong", Vector((0, 0, 0)), UP, n, 14.0, 14.0, (0.0, 0.0, 1.0, 1.0), base=0.0, radial_from=(0, 0, 8.0),
			normal_mix=0.45)
	low = [v for v in leaves.v if v.z < 3.0] + [v for v in mid.v if v.z < 2.0]
	trunk_out = [v for v in bark.v if v.z < 3.0 and math.hypot(v.x, v.y) > 0.24]
	print("T275_TREE phuong_look: bark %d tris, leaves %d tris, mid %d tris, %d low leaf verts, %d bark verts outside the trunk box" % (
		bark.tris(), leaves.tris(), mid.tris(), len(low), len(trunk_out)))
	P.export("tree_phuong_look.glb", [bark.build(), leaves.build(), mid.build(), far.build()])


if __name__ == "__main__":
	build_phuong_look()
