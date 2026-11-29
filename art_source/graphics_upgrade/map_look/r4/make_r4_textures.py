"""T-275 (R4 round 2): the phượng leaf atlas for the reference-picture look, drawn by code (numpy + Pillow, wave 3's
leaf canvas), no AI image, no download.

  leaf_phuong_look.png   same four cells as wave 7's leaf_phuong.png (three of fronds, one with flowers), so the tree
                         meshes need no change. Wave 7 drew every leaflet near its true size: past a few metres the
                         crown turned into one flat speckled sheet. The pictures show each frond: fewer fronds per
                         card, pinnae set apart with sky between them, leaflets about three times larger, a lighter
                         olive green with paler tips.

Run: python -B art_source/graphics_upgrade/map_look/r4/make_r4_textures.py
"""
from pathlib import Path
import math
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "art_source/graphics_upgrade/realistic_map/wave3"))
import make_wave3_textures as T3  # noqa: E402  (canvas; its main is guarded)

T3.OUT = ROOT / "game/assets/textures/graphics_pilot/realistic_map/wave7"


def leaf_phuong_look():
	c = T3.Canvas(1024, 1024, 275_04)
	rng = c.rng
	green = (0.30, 0.42, 0.13)

	def frond(x0, y0, angle, length, scale=1.0, pinnae=8):
		tip = (x0 + math.cos(angle) * length, y0 + math.sin(angle) * length)
		c.stem([(x0, y0), tip], 5 * scale, 2, (0.34, 0.38, 0.17))
		for k in range(1, pinnae + 1):
			t = k / (pinnae + 0.6)
			px, py = x0 + (tip[0] - x0) * t, y0 + (tip[1] - y0) * t
			for side in (-1, 1):
				a = angle + side * (1.2 - 0.35 * t) + rng.uniform(-0.06, 0.06)
				pl = length * 0.28 * (1.0 - 0.75 * abs(t - 0.4)) * scale
				ptip = (px + math.cos(a) * pl, py + math.sin(a) * pl)
				c.stem([(px, py), ptip], 3, 1, (0.30, 0.38, 0.15))
				count = max(3, int(pl / 15))
				for j in range(1, count + 1):
					s = j / (count + 0.3)
					lx, ly = px + (ptip[0] - px) * s, py + (ptip[1] - py) * s
					tone = T3.jitter(rng, tuple(v * (0.85 + 0.35 * s) for v in green), 0.1)
					for side2 in (-1, 1):
						c.leaf((lx, ly), a + side2 * 1.25, 30 * scale, 11 * scale, tone, shape=(1.0, 0.8), veins=0, vein_light=0.0,
							fold=0.08)

	for cell, (ox, oy) in enumerate([(0, 0), (512, 0), (0, 512)]):
		spread = (-0.3, 0.3) if cell < 2 else (-0.1,)
		for k, lean in enumerate(spread):
			frond(ox + 256 + (k - 0.5) * 40 * (len(spread) - 1), oy + 500, -math.pi / 2 + lean + rng.uniform(-0.05, 0.05), 420,
				1.0, pinnae=8 if cell < 2 else 9)
	# Flowers: scarlet five-petal blooms in two loose clusters over one frond.
	ox, oy = 512, 512
	frond(ox + 250, oy + 505, -math.pi / 2 - 0.3, 390, 0.9, pinnae=7)
	for cx, cy, n in ((330, 190, 13), (210, 300, 9)):
		for k in range(n):
			x, y = ox + cx + rng.uniform(-85, 85), oy + cy + rng.uniform(-70, 70)
			c.flower((x, y), rng.uniform(28, 40), 5, T3.jitter(rng, (0.82, 0.17, 0.06), 0.1), eye=(0.95, 0.75, 0.3), eye_r=0.18,
				rot=rng.uniform(0, math.tau), twist=0.3, shape=(1.2, 0.6))
	T3.save_rgba("leaf_phuong_look.png", c)


if __name__ == "__main__":
	leaf_phuong_look()
