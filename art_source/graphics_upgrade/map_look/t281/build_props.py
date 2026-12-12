"""T-281. From the repo root: blender -b --python-exit-code 1 -P art_source/graphics_upgrade/map_look/t281/build_props.py

One static mesh per prop. Godot metres, front +Z, origin on the back at floor level
or at the centre of the wall mount. Reuse wave 2's exporter and external material bindings.
"""
import math
import sys
from pathlib import Path

from mathutils import Matrix

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "realistic_map/wave2"))
import make_wave2_materials as bindings
import w2kit as kit
from w2kit import G, gbox

PAINT = "W2LockerLook"
kit.SIZES[PAINT] = 0.5  # One repeat of wave 1's grey enamel is 50 cm.
WOOD = "W1Wood"
STEEL = "W1Steel"
DARK = "W1Black"
BRASS = "W1Brass"


def stud(part, mat, x, y, z, radius, depth, segments=12):
	return part.cylinder(mat, G(x, y, z), radius, depth, axis="Y", segments=segments)


def frame(part, mat, x, y, z, width, height, lip, depth, bevel=0.002):
	"""Four stiles and rails with a clear opening, measured from the back face."""
	a, b = x - width / 2, x + width / 2
	c, d = y - height / 2, y + height / 2
	for left in (a, b - lip):
		gbox(part, mat, (left, c, z), (left + lip, d, z + depth), bevel)
	for bottom in (c, d - lip):
		gbox(part, mat, (a + lip, bottom, z), (b - lip, bottom + lip, z + depth), bevel)


def pull(part, x, y, z, horizontal=False, mat=STEEL):
	"""Bent handle with small mounting plates at both ends."""
	points = []
	for t, depth in [(-0.06, 0), (-0.06, 0.027), (-0.054, 0.033), (0.054, 0.033), (0.06, 0.027), (0.06, 0)]:
		points.append(G(x + t, y, z + depth) if horizontal else G(x, y + t, z + depth))
	for end in (points[0], points[-1]):
		stud(part, mat, end.x, end.z, z, 0.012, 0.004)
	part.tube(mat, points, 0.006, segments=8)


def label(part, x, y, z):
	frame(part, STEEL, x, y, z, 0.134, 0.052, 0.007, 0.006, 0.001)
	gbox(part, "W1Paper", (x - 0.061, y - 0.02, z), (x + 0.061, y + 0.02, z + 0.002))


def locker():
	part = kit.Part("Room203Locker")
	# Folded steel carcass, inset kick plate and a narrow shadow line around each door.
	gbox(part, PAINT, (-0.48, 0, 0.018), (0.48, 0.11, 0.448), 0.005)
	gbox(part, PAINT, (-0.50, 0.095, 0), (0.50, 1.84, 0.46), 0.008, 2)
	gbox(part, PAINT, (-0.504, 1.825, -0.002), (0.504, 1.85, 0.489), 0.004)
	frame(part, PAINT, 0, 0.965, 0.455, 1, 1.74, 0.034, 0.032, 0.004)
	gbox(part, DARK, (-0.468, 0.127, 0.46), (0.468, 1.803, 0.464))
	for side in (-1, 1):
		x = side * 0.233
		gbox(part, PAINT, (x - 0.229, 0.135, 0.464), (x + 0.229, 1.795, 0.486), 0.004, 2)
		label(part, x, 1.485, 0.486)
		# Each louvre has a shadowed opening and a sloped, pressed-steel hood.
		for base in (0.215, 1.57):
			for i in range(5):
				y = base + 0.033 * i
				gbox(part, DARK, (x - 0.129, y, 0.486), (x + 0.129, y + 0.011, 0.487))
				part.poly(PAINT, [G(x + dx, y + dy, z) for dx in (-0.13, 0.13)
					for dy, z in [(0.006, 0.485), (0.006, 0.498), (0.022, 0.485)]],
					[(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)])
		for y in (0.28, 0.96, 1.65):
			part.cylinder(STEEL, G(side * 0.465, y, 0.487), 0.007, 0.088, segments=10)
		hx = side * 0.065
		gbox(part, DARK, (hx - 0.029, 0.83, 0.486), (hx + 0.029, 1.04, 0.491), 0.002)
		pull(part, hx, 0.958, 0.491)
		stud(part, BRASS, hx, 0.864, 0.494, 0.014, 0.008)
		gbox(part, DARK, (hx - 0.002, 0.857, 0.498), (hx + 0.002, 0.871, 0.499))
	return part


def cabinet():
	part = kit.Part("ManagerCabinet")
	# Two panel doors above a pair of wide filing drawers.
	gbox(part, PAINT, (-0.445, 0, 0.02), (0.445, 0.09, 0.38), 0.004)
	gbox(part, PAINT, (-0.47, 0.08, 0), (0.47, 1.77, 0.397), 0.008, 2)
	gbox(part, PAINT, (-0.477, 1.755, 0), (0.477, 1.78, 0.433), 0.004)
	frame(part, PAINT, 0, 0.925, 0.397, 0.94, 1.69, 0.03, 0.026)
	gbox(part, DARK, (-0.44, 0.11, 0.397), (0.44, 1.74, 0.401))
	for y in (0.257, 0.549):
		gbox(part, PAINT, (-0.434, y - 0.142, 0.401), (0.434, y + 0.142, 0.424), 0.004)
		label(part, 0, y + 0.035, 0.424)
		pull(part, 0, y - 0.041, 0.424, True)
	for side in (-1, 1):
		x = side * 0.22
		gbox(part, PAINT, (x - 0.215, 0.704, 0.401), (x + 0.215, 1.734, 0.416), 0.004)
		frame(part, PAINT, x, 1.219, 0.415, 0.427, 1.026, 0.072, 0.012, 0.005)
		pull(part, side * 0.04, 1.12, 0.427)
		for y in (0.81, 1.64):
			part.cylinder(STEEL, G(side * 0.438, y, 0.426), 0.006, 0.065, segments=10)
	stud(part, BRASS, 0.04, 1.255, 0.431, 0.013, 0.009)
	return part


def table():
	part = kit.Part("ManagerSideTable")
	gbox(part, WOOD, (-0.42, 0.69, 0), (0.42, 0.727, 0.49), 0.008, 3)
	gbox(part, WOOD, (-0.404, 0.665, 0.012), (0.404, 0.692, 0.478), 0.004)
	for x in (-0.37, 0.37):
		for z in (0.05, 0.44):
			gbox(part, WOOD, (x - 0.026, 0.008, z - 0.026), (x + 0.026, 0.68, z + 0.026), 0.004)
			gbox(part, DARK, (x - 0.025, 0, z - 0.025), (x + 0.025, 0.012, z + 0.025), 0.002)
		for y, h in ((0.135, 0.04), (0.53, 0.14)):
			gbox(part, WOOD, (x - 0.014, y, 0.07), (x + 0.014, y + h, 0.42), 0.003)
	gbox(part, WOOD, (-0.35, 0.135, 0.036), (0.35, 0.175, 0.064), 0.003)
	gbox(part, WOOD, (-0.35, 0.53, 0.025), (0.35, 0.67, 0.44), 0.003)
	gbox(part, WOOD, (-0.338, 0.536, 0.44), (0.338, 0.659, 0.463), 0.004, 2)
	pull(part, 0, 0.6, 0.463, True, BRASS)
	return part


def clock():
	part = kit.Part("LobbyClock")
	axis = Matrix.Rotation(math.pi / 2, 4, "X")
	part.lathe(DARK, [(0.196, 0), (0.212, 0.007), (0.215, 0.034), (0.211, 0.053),
		(0.202, 0.057), (0.19, 0.054), (0.187, 0.04), (0.187, 0.029)], 64, axis, close_ends=False)
	part.lathe(STEEL, [(0.213, 0.046), (0.212, 0.052), (0.21, 0.054)], 64, axis, close_ends=False)
	dial = stud(part, "W1ClockDial", 0, 0, 0.029, 0.189, 0.004, 64)
	kit.planar_uv(part, [f for f in dial if len(f.verts) > 4], G(-0.189, -0.189, 0.031),
		G(1, 0, 0), G(0, 1, 0), size=(0.378, 0.378))
	# Match the stopped hands on the chapter 3 duty clock. No time updates.
	for mat, angle, length, w, z in [(DARK, 120, 0.104, 0.007, 0.035), (DARK, 0, 0.159, 0.005, 0.038),
			("W1ClockSecond", 222, 0.167, 0.0014, 0.041)]:
		part.box(mat, (-w, -z, -0.029), (w, -z - 0.002, length), matrix=Matrix.Rotation(math.radians(angle), 4, "Y"))
	stud(part, BRASS, 0, 0, 0.039, 0.008, 0.017, 20)
	return part


def notice_board():
	part = kit.Part("LobbyBoard")
	gbox(part, WOOD, (-0.78, -0.47, 0), (0.78, 0.47, 0.012))
	gbox(part, "W1Cork", (-0.751, -0.441, 0.012), (0.751, 0.441, 0.022))
	frame(part, "W1Alu", 0, 0, 0.012, 1.56, 0.94, 0.032, 0.034, 0.004)
	frame(part, DARK, 0, 0, 0.022, 1.497, 0.877, 0.008, 0.008)
	# Existing wave-1 notice atlas. Curl each free lower edge a few millimetres away from the cork.
	rects = [(0, 0, 680, 1000), (690, 0, 1370, 1000), (1380, 0, 1880, 700),
		(1380, 710, 1880, 1020), (0, 190, 680, 908), (1380, 0, 1880, 536), (690, 168, 1370, 1000)]
	for index, x, y, w, angle in [(1, -0.54, 0.12, 0.287, -3), (0, -0.20, 0.145, 0.30, 1),
			(5, 0.115, 0.105, 0.21, -4), (2, 0.39, 0.18, 0.23, 2), (3, 0.61, 0.24, 0.145, 6),
			(3, -0.46, -0.234, 0.20, 4), (4, -0.055, -0.232, 0.21, -2), (3, 0.23, -0.235, 0.18, -4),
			(6, 0.53, -0.16, 0.226, -3)]:
		u0, v0, u1, v1 = rects[index]
		h = w * (v1 - v0) / (u1 - u0)
		rot = Matrix.Rotation(math.radians(angle), 3, "Y")
		centre = G(x, y, 0.024)
		points = [centre + rot @ G(dx, h * t, curl) for t, curl in [(-0.5, 0.014), (-0.425, 0.004),
			(-0.29, 0), (0.5, 0)] for dx in (-w / 2, w / 2)]
		faces = part.poly("W1Notices", points, [(i, i + 1, i + 3, i + 2) for i in (0, 2, 4)], smooth=True, recalc=False)
		kit.planar_uv(part, faces, points[0], rot @ G(1, 0, 0), rot @ G(0, 1, 0),
			(u0 / 2048, u1 / 2048), (1 - v1 / 1024, 1 - v0 / 1024), (w, h))
		for dx in (-0.42, 0.42) if w > 0.20 else (0,):
			p = centre + rot @ G(w * dx, h / 2 - 0.015, 0.004)
			stud(part, "W1PinBlue" if angle > 0 else "W1PinRed", p.x, p.z, -p.y, 0.006, 0.009, 8)
	return part


def key_box():
	part = kit.Part("LobbyKeyBox")
	gbox(part, WOOD, (-0.34, -0.295, 0), (0.34, 0.295, 0.013), 0.003)
	frame(part, WOOD, 0, 0, 0.013, 0.68, 0.59, 0.022, 0.062)
	frame(part, WOOD, 0, 0, 0.076, 0.68, 0.59, 0.041, 0.025, 0.004)
	kit.quad(part, "W2Glass", (-0.30, -0.255, 0.085), (0.30, -0.255, 0.085),
		(0.30, 0.255, 0.085), (-0.30, 0.255, 0.085))
	for y in (-0.18, 0.18):
		part.cylinder(BRASS, G(-0.34, y, 0.078), 0.006, 0.07, segments=10)
	stud(part, BRASS, 0.318, 0, 0.102, 0.014, 0.008)
	gbox(part, DARK, (0.316, -0.007, 0.106), (0.32, 0.007, 0.107))
	for row in range(3):
		y = 0.202 - row * 0.163
		gbox(part, "W1WoodPale", (-0.29, y - 0.021, 0.013), (0.29, y + 0.021, 0.024), 0.002)
		for col in range(6):
			x = (col - 2.5) * 0.094
			stud(part, BRASS, x, y, 0.037, 0.004, 0.029, 8)
			if (row, col) in [(0, 4), (1, 0), (1, 3), (2, 2), (2, 5)]:
				continue
			# Brass key and plain plastic tag on a split ring. No room numbers or readable clues.
			ring = Matrix.Translation(G(x, y - 0.012, 0.041)) @ Matrix.Rotation(math.pi / 2, 4, "X")
			part.lathe(STEEL, [(0.016, 0), (0.016, 0.002), (0.013, 0.002), (0.013, 0), (0.016, 0)],
				12, ring, close_ends=False)
			mat = ("W1Paper", "W1RedPlastic", "W1Paper", "W1PinBlue")[(row * 3 + col) % 4]
			tilt = math.sin(5 * row + 2 * col) * 0.16
			tag = Matrix.Translation(G(x - 0.007, y - 0.023, 0.041)) @ Matrix.Rotation(0.08 + tilt, 4, "Y")
			part.box(mat, G(-0.014, -0.06, -0.002), G(0.014, 0, 0.002), 0.002, matrix=tag)
			part.cylinder(STEEL, G(0, -0.006, 0.002), 0.003, 0.002, axis="Y", segments=8, matrix=tag)
			key = Matrix.Translation(G(x + 0.01, y - 0.033, 0.045)) @ Matrix.Rotation(-0.11 - tilt, 4, "Y")
			metal = STEEL if (col + row) % 3 == 0 else BRASS
			part.lathe(metal, [(0.012, 0), (0.012, 0.002), (0.01, 0.003), (0.005, 0.003), (0.005, 0), (0.012, 0)],
				12, key @ Matrix.Rotation(math.pi / 2, 4, "X"), close_ends=False)
			length = 0.047 + ((col + 2 * row) % 4) * 0.004
			part.box(metal, G(-0.004, -length, 0), G(0.004, -0.009, 0.003), 0.0006, matrix=key)
			for dy in (length - 0.01, length):
				part.box(metal, G(0.004, -dy, 0), G(0.008, -dy + 0.005, 0.003), matrix=key)
	return part


def main():
	known = bindings.wave1_names() | {p.stem for p in bindings.MATS.glob("*.tres")}
	total = 0
	for name, make in [("room203_locker", locker), ("lobby_clock", clock), ("lobby_board", notice_board),
			("lobby_key_box", key_box), ("manager_cabinet", cabinet), ("manager_side_table", table)]:
		kit.reset()
		kit.materials()
		part = make()
		part.bm.normal_update()
		obj = kit.build(part)
		count = kit.triangles([obj])
		total += count
		assert 0 < count <= 15000 and total <= 50000, (name, count, total)
		filename = name + "_look.glb"
		kit.export(filename, [obj])
		bindings.write_import(kit.OUT / filename, known)
	print("T281 total:", total, "triangles")


if __name__ == "__main__":
	main()
