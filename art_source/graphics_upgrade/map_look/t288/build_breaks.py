"""T-288. Blender 5.2.2 -b -P build_breaks.py. Static chips in BuildingB space."""
import math
from pathlib import Path
from random import Random

import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parents[4] / "game/assets/models/graphics_pilot/realistic_map/wave1"
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = Random(288)
verts, faces = [], []


def at(x, y, z):
    return Vector((x, -z, y))


def shard(center, size, slope=0, pitch=0, cuts=2):
    """Three offset fracture rings. Break the edges along the local long axis."""
    c = at(*center)
    a, b = math.radians(slope), math.radians(pitch)
    u = at(math.cos(a), math.sin(a), 0)
    v = at(-math.sin(a) * math.cos(b), math.cos(a) * math.cos(b), math.sin(b))
    w = u.cross(v)
    outline = []
    for x, y, dx, dy, n in [(-1, -1, 2, 0, cuts), (1, -1, 0, 2, 1),
                            (1, 1, -2, 0, cuts), (-1, 1, 0, -2, 1)]:
        for i in range(n):
            t = (i + rng.uniform(0.0, 0.38)) / n
            outline.append((x + dx * t, y + dy * t))
    count = len(outline)
    previous = 0
    for j, height in enumerate((-0.5, 0.18, 0.5)):
        ring = len(verts)
        for i, (x, y) in enumerate(outline):
            scale = rng.uniform(0.76, 1.0) if j != 1 else rng.uniform(0.94, 1.0)
            p = c + u * (size[0] * 0.5 * x * scale) + v * (size[1] * 0.5 * y * scale)
            verts.append(p + w * (size[2] * (height + rng.uniform(-0.08, 0.08))))
            k = (i + 1) % count
            if j:
                faces.extend([(previous + i, previous + k, ring + i),
                              (previous + k, ring + k, ring + i)])
        if j != 1:
            # Each cap is a fan, retaining the fractured contour.
            hub = len(verts)
            verts.append(c + w * (size[2] * height))
            for i in range(count):
                edge = [ring + i, ring + (i + 1) % count]
                faces.append([hub] + (edge if j else edge[::-1]))
        previous = ring


def emit(name):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    uv = mesh.uv_layers.new()
    for face in mesh.polygons:
        axis = max(range(3), key=lambda k: abs(face.normal[k]))
        for index in face.loop_indices:
            pos = verts[mesh.loops[index].vertex_index]
            uv.data[index].uv = (pos[(axis + 1) % 3], pos[(axis + 2) % 3])
    bpy.context.collection.objects.link(bpy.data.objects.new(name, mesh))
    print(name, len(faces), "triangles")
    verts.clear()
    faces.clear()


# The two severed upper flights: an exposed band of concrete running
# along the landing soffit (3.06), broken into the corridor-side wall.
for x0, name in [(-5, "MainCrown"), (44, "FireCrown")]:
    for i in range(9):
        x = x0 + 2.45 + i * 0.28
        shard((x, rng.uniform(3.038, 3.12), -0.035),
              (0.39, rng.uniform(0.10, 0.27), 0.32), rng.uniform(-15, 15))
    for i in range(6):
        shard((x0 + 4.89, 2.48 + 0.12 * i, -0.29 - 0.09 * i),
              (0.25, 0.24, 0.36), 18, i * 9)
    shard((x0 + 1.56, 3.65, -0.81), (1.73, 0.24, 0.94), -19, -20, 7)
    emit(name)

# Fire stairs 2A. Keep the slab and the broken nose inside the blocked
# bay, clear of the balustrade at x=46.5. The landing starts at z=0.
shard((45.26, -5.74, -0.28), (2.04, 0.27, 0.52), 22, -12, 9)
shard((45.44, -5.15, -0.41), (1.87, 0.24, 0.69), -13, 11, 8)
shard((45.01, -6.26, -0.25), (1.36, 0.15, 0.46), -8, -18, 7)
for i in range(12):
    shard((44.18, -6.39 + 0.153 * i, -0.18), (rng.uniform(0.22, 0.43), 0.32, 0.43), -27)
for i in range(10):
    shard((44.32 + 0.216 * i, -4.71 + 0.07 * math.sin(i), -0.29),
          (0.38, rng.uniform(0.20, 0.33), 0.57), -15, 23)
# A fractured lip on the underside of the flight above, rising to the landing.
for i in range(9):
    shard((44.33 + 0.23 * i, -3.68, -0.33), (0.39, 0.32, 0.64), -9, 17)
emit("FireSlabs")
for i in range(58):
    s = rng.uniform(0.012, 0.087)
    shard((rng.uniform(44.18, 46.30), -6.599 + 0.08 * s, rng.uniform(0.01, 0.26)),
          (s, s * 0.43, s * 0.78), rng.uniform(-18, 18), 0, 1)
emit("FireChips")

bpy.ops.export_scene.gltf(filepath=str(OUT / "stair_breaks_look.glb"), export_format="GLB",
                          export_materials="NONE", export_animations=False, export_yup=True)
