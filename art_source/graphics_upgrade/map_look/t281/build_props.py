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
OFFICE = "W2OfficeSteelLook"
kit.SIZES[OFFICE] = kit.SIZES[PAINT] = 0.5  # One repeat of wave 1's grey enamel is 50 cm.
WOOD = "W2LobbyWoodLook"
kit.SIZES[WOOD] = 0.55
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
	# Two banks of vented doors, as seen from the entrance in 08/04.
	gbox(part, PAINT, (-0.384, 0, 0.018), (0.384, 0.09, 0.448), 0.005)
	gbox(part, PAINT, (-0.404, 0.075, 0), (0.404, 2.015, 0.46), 0.008, 2)
	gbox(part, PAINT, (-0.408, 2.008, 0), (0.408, 2.04, 0.489), 0.004)
	frame(part, PAINT, 0, 1.042, 0.455, 0.808, 1.932, 0.025, 0.032, 0.004)
	gbox(part, DARK, (-0.38, 0.1, 0.46), (0.38, 1.985, 0.464))
	gbox(part, PAINT, (-0.38, 1.028, 0.464), (0.38, 1.056, 0.487), 0.002)
	gbox(part, PAINT, (-0.009, 0.1, 0.464), (0.009, 1.985, 0.485), 0.002)
	for side in (-1, 1):
		x = side * 0.194
		for mid in (0.565, 1.519):
			gbox(part, PAINT, (x - 0.181, mid - 0.457, 0.464), (x + 0.181, mid + 0.457, 0.486), 0.004, 2)
			for offset in (-0.34, 0.34):
				part.cylinder(STEEL, G(side * 0.376, mid + offset, 0.487), 0.005, 0.062, segments=10)
				# Small sloped hoods protect the recessed vents.
				for i in range(4):
					y = mid + offset + (i - 1.5) * 0.022
					gbox(part, DARK, (x - 0.078, y, 0.486), (x + 0.078, y + 0.009, 0.487))
					part.poly(PAINT, [G(x + dx, y + dy, z) for dx in (-0.079, 0.079)
						for dy, z in [(0.005, 0.485), (0.005, 0.495), (0.018, 0.485)]],
						[(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)])
			hx = side * 0.047
			pull(part, hx, mid, 0.486, mat="W1Iron")
			stud(part, BRASS, hx, mid - 0.097, 0.489, 0.012, 0.008)
			gbox(part, DARK, (hx - 0.002, mid - 0.103, 0.493), (hx + 0.002, mid - 0.091, 0.494))
	return part


def cabinet():
	part = kit.Part("ManagerCabinet")
	# Two panel doors above a pair of wide filing drawers.
	gbox(part, OFFICE, (-0.445, 0, 0.02), (0.445, 0.09, 0.38), 0.004)
	gbox(part, OFFICE, (-0.47, 0.08, 0), (0.47, 1.77, 0.397), 0.008, 2)
	gbox(part, OFFICE, (-0.477, 1.755, 0), (0.477, 1.78, 0.433), 0.004)
	frame(part, OFFICE, 0, 0.925, 0.397, 0.94, 1.69, 0.03, 0.026)
	gbox(part, DARK, (-0.44, 0.11, 0.397), (0.44, 1.74, 0.401))
	for y in (0.257, 0.549):
		gbox(part, OFFICE, (-0.434, y - 0.142, 0.401), (0.434, y + 0.142, 0.424), 0.004)
		label(part, 0, y + 0.035, 0.424)
		pull(part, 0, y - 0.041, 0.424, True)
	for side in (-1, 1):
		x = side * 0.22
		gbox(part, OFFICE, (x - 0.215, 0.704, 0.401), (x + 0.215, 1.734, 0.416), 0.004)
		frame(part, OFFICE, x, 1.219, 0.415, 0.427, 1.026, 0.072, 0.012, 0.005)
		pull(part, side * 0.04, 1.12, 0.427)
		for y in (0.81, 1.64):
			part.cylinder(STEEL, G(side * 0.438, y, 0.426), 0.006, 0.065, segments=10)
	stud(part, BRASS, 0.04, 1.255, 0.431, 0.013, 0.009)
	papers(part, 0.1, 1.78, 0.22, 5)
	return part


def table():
	part = kit.Part("LobbyTable")
	# A narrow console against the skirting. Keep the front inside the hall's z = 0.5 nav edge.
	gbox(part, WOOD, (-0.421, 0.868, 0), (0.421, 0.897, 0.285), 0.006, 3)
	gbox(part, WOOD, (-0.41, 0.855, 0.008), (0.41, 0.869, 0.277), 0.003)
	for x in (-0.375, 0.375):
		for z in (0.04, 0.245):
			gbox(part, WOOD, (x - 0.023, 0.008, z - 0.023), (x + 0.023, 0.86, z + 0.023), 0.004)
			gbox(part, DARK, (x - 0.022, 0, z - 0.022), (x + 0.022, 0.012, z + 0.022), 0.002)
		gbox(part, WOOD, (x - 0.014, 0.707, 0.055), (x + 0.014, 0.86, 0.23), 0.003)
	for z in (0.04, 0.245):
		gbox(part, WOOD, (-0.353, 0.707, z - 0.012), (0.353, 0.86, z + 0.012), 0.003)
		gbox(part, WOOD, (-0.353, 0.699, z - 0.016), (0.353, 0.718, z + 0.016), 0.003)
	papers(part, 0.19, 0.897, 0.14, 7)
	return part


def papers(part, x, y, z, layers):
	# Uneven folded bundles with printed top sheets from the same notice atlas as the wall boards.
	for i in range(layers):
		m = Matrix.Translation(G(x + 0.009 * math.sin(4 * i), y + 0.01 * i, z))
		m @= Matrix.Rotation(0.085 * math.cos(2 * i), 4, "Z")
		part.box("W1PageEdge", (-0.16, -0.108, 0), (0.16, 0.108, 0.0095), bevel=0.003, matrix=m)
		corners = [m @ G(a, 0.01, b) for a, b in [(-0.16, -0.108), (-0.16, 0.108), (0.16, 0.108), (0.16, -0.108)]]
		face = part.poly("W1Notices", corners, [(0, 1, 2, 3)], recalc=False)
		kit.planar_uv(part, face, corners[0], (corners[1] - corners[0]).normalized(),
			(corners[3] - corners[0]).normalized(), (0.675, 0.917), (0.32, 0.998), (0.216, 0.32))


def thermos():
	part = kit.Part("LobbyThermos")
	# Turned stainless body and inverted drinking cup. The handle faces the key box.
	part.lathe("W2FlaskLook", [(0.058, 0.002), (0.063, 0.006), (0.063, 0.022), (0.061, 0.027),
		(0.061, 0.234), (0.06, 0.243), (0.055, 0.254), (0.039, 0.27), (0.039, 0.28)], 40)
	part.lathe(STEEL, [(0.063, 0.012), (0.064, 0.014), (0.064, 0.021), (0.062, 0.023)], 40, close_ends=False)
	part.cylinder(DARK, (0, 0, 0.003), 0.061, 0.006, segments=40)
	part.cylinder(DARK, (0, 0, 0.272), 0.045, 0.01, segments=40)
	part.lathe("W2FlaskLook", [(0.045, 0.277), (0.046, 0.281), (0.045, 0.285), (0.042, 0.322),
		(0.04, 0.327), (0.036, 0.33)], 40)
	part.tube(DARK, [G(x, y, 0) for x, y in [(0.037, 0.271), (0.077, 0.271), (0.089, 0.265),
		(0.095, 0.251), (0.095, 0.136), (0.09, 0.121), (0.08, 0.115), (0.058, 0.115)]], 0.009, 10)
	return part


def clock():
	part = kit.Part("LobbyClock")
	axis = Matrix.Rotation(math.pi / 2, 4, "X")
	part.lathe(DARK, [(0.196, 0), (0.212, 0.007), (0.215, 0.034), (0.211, 0.053),
		(0.202, 0.057), (0.19, 0.054), (0.187, 0.04), (0.187, 0.029)], 64, axis, close_ends=False)
	part.lathe(STEEL, [(0.213, 0.046), (0.212, 0.052), (0.21, 0.054)], 64, axis, close_ends=False)
	dial = stud(part, "W2DialLook", 0, 0, 0.029, 0.189, 0.004, 64)
	kit.planar_uv(part, [f for f in dial if len(f.verts) > 4], G(-0.189, -0.189, 0.031),
		G(1, 0, 0), G(0, 1, 0), size=(0.378, 0.378))
	# Match the stopped hands on the chapter 3 duty clock. No time updates.
	for mat, angle, length, w, z in [(DARK, 120, 0.104, 0.007, 0.035), (DARK, 0, 0.159, 0.005, 0.038),
			("W1ClockSecond", 222, 0.167, 0.0014, 0.041)]:
		part.box(mat, (-w, -z, -0.029), (w, -z - 0.002, length), matrix=Matrix.Rotation(math.radians(angle), 4, "Y"))
	stud(part, BRASS, 0, 0, 0.039, 0.008, 0.017, 20)
	return part


def pin_papers(part, sheets, depth):
	# UV rectangles of the wave-1 notice atlas. Curl free edges slightly towards the viewer.
	rects = [(0, 0, 680, 1000), (690, 0, 1370, 1000), (1380, 0, 1880, 700),
		(0, 190, 680, 908), (1380, 0, 1880, 536), (690, 168, 1370, 1000)]
	for index, x, y, w, angle in sheets:
		u0, v0, u1, v1 = rects[index]
		h = w * (v1 - v0) / (u1 - u0)
		rot = Matrix.Rotation(math.radians(angle), 3, "Y")
		centre = G(x, y, depth)
		points = [centre + rot @ G(dx, h * t, curl) for t, curl in [(-0.5, 0.012), (-0.425, 0.004),
			(-0.29, 0), (0.5, 0)] for dx in (-w / 2, w / 2)]
		faces = part.poly("W2FormsLook", points, [(i, i + 1, i + 3, i + 2) for i in (0, 2, 4)], smooth=True, recalc=False)
		kit.planar_uv(part, faces, points[0], rot @ G(1, 0, 0), rot @ G(0, 1, 0),
			(u0 / 2048, u1 / 2048), (1 - v1 / 1024, 1 - v0 / 1024), (w, h))
		for dx in (-0.42, 0.42):
			p = centre + rot @ G(w * dx, h / 2 - 0.012, 0.003)
			stud(part, BRASS, p.x, p.z, -p.y, 0.005, 0.008, 8)


def notice_board():
	part = kit.Part("LobbyBoard")
	gbox(part, WOOD, (-0.565, -0.42, 0), (0.565, 0.42, 0.012))
	gbox(part, "W2BoardLinenLook", (-0.536, -0.391, 0.012), (0.536, 0.391, 0.022))
	frame(part, WOOD, 0, 0, 0.012, 1.13, 0.84, 0.032, 0.034, 0.004)
	frame(part, "W1Iron", 0, 0, 0.022, 1.067, 0.777, 0.007, 0.008)
	for x in (-0.55, 0.55):
		for y in (-0.392, 0.392):
			stud(part, BRASS, x, y, 0.047, 0.005, 0.004, 8)
	pin_papers(part, [(2, -0.421, 0.19, 0.193, -2), (1, -0.215, 0.21, 0.188, 1),
		(4, -0.018, 0.255, 0.178, 2), (5, -0.418, -0.132, 0.19, -1),
		(3, -0.212, -0.122, 0.18, -3), (2, 0.194, -0.045, 0.199, 2), (5, 0.407, -0.023, 0.201, -2)], 0.024)
	return part


def manager_notices():
	# W2ManagerRoom already has a dark glazed wooden frame. Pin sheets to its existing face.
	part = kit.Part("ManagerNotices")
	pin_papers(part, [(5, -0.112, 0.024, 0.185, 2), (3, 0.108, 0.117, 0.177, -1),
		(4, 0.11, -0.101, 0.176, -2)], 0.002)
	return part


def key_box():
	part = kit.Part("LobbyKeyBox")
	gbox(part, OFFICE, (-0.201, -0.32, 0), (0.201, 0.32, 0.013), 0.003)
	gbox(part, OFFICE, (-0.19, -0.307, 0.013), (0.19, 0.307, 0.016))
	frame(part, OFFICE, 0, 0, 0.013, 0.402, 0.64, 0.014, 0.067)
	frame(part, OFFICE, 0, 0, 0.081, 0.402, 0.64, 0.024, 0.023, 0.003)
	frame(part, STEEL, 0, 0, 0.094, 0.357, 0.595, 0.005, 0.009, 0.001)
	kit.quad(part, "W2Glass", (-0.178, -0.298, 0.09), (0.178, -0.298, 0.09),
		(0.178, 0.298, 0.09), (-0.178, 0.298, 0.09))
	for y in (-0.21, 0.21):
		part.cylinder(STEEL, G(-0.201, y, 0.08), 0.006, 0.07, segments=10)
	stud(part, STEEL, 0.182, 0, 0.105, 0.016, 0.014)
	gbox(part, DARK, (0.18, -0.007, 0.112), (0.184, 0.007, 0.113))
	for row in range(3):
		y = 0.211 - row * 0.172
		for col in range(5):
			x = (col - 2) * 0.069
			gbox(part, "W1WoodPale", (x - 0.021, y + 0.028, 0.016), (x + 0.021, y + 0.045, 0.018))
			stud(part, BRASS, x, y, 0.032, 0.004, 0.033, 8)
			if (row, col) in [(1, 2), (2, 1)]:
				continue
			# Brass key and plain plastic tag on a split ring. No room numbers or readable clues.
			ring = Matrix.Translation(G(x, y - 0.012, 0.041)) @ Matrix.Rotation(math.pi / 2, 4, "X")
			part.lathe(STEEL, [(0.016, 0), (0.016, 0.002), (0.013, 0.002), (0.013, 0), (0.016, 0)],
				12, ring, close_ends=False)
			mat = ("W1WoodPale", "W1RedPlastic", "W1WoodPale", "W1PinBlue")[(row * 3 + col) % 4]
			tilt = math.sin(5 * row + 2 * col) * 0.16
			tag = Matrix.Translation(G(x - 0.007, y - 0.023, 0.041)) @ Matrix.Rotation(0.08 + tilt, 4, "Y")
			part.box(mat, G(-0.014, -0.06, -0.002), G(0.014, 0, 0.002), 0.002, matrix=tag)
			part.box("W1PageEdge", G(-0.010, -0.053, 0.002), G(0.010, -0.012, 0.0025), matrix=tag)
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
			("lobby_key_box", key_box), ("lobby_table", table), ("lobby_thermos", thermos),
			("manager_cabinet", cabinet), ("manager_notices", manager_notices)]:
		kit.reset()
		kit.materials()
		part = make()
		part.bm.normal_update()
		obj = kit.build(part)
		count = kit.triangles([obj])
		total += count * (2 if name in ("lobby_clock", "lobby_key_box") else 1)
		assert 0 < count <= 15000 and total <= 50000, (name, count, total)
		filename = name + "_look.glb"
		kit.export(filename, [obj])
		bindings.write_import(kit.OUT / filename, known)
	print("T281 total:", total, "triangles")


if __name__ == "__main__":
	main()
