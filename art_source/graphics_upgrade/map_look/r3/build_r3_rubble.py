"""T-278 (R3): the collapsed stairs of building B for the reference-picture look.

The wave-1 stair models pile their rubble from about 250 low-polygon shards each (thin flakes, all one size): they
read as crumpled paper. This keeps where each shard is (so the pile keeps its bulk and its collider still fits) and
puts a piece of broken concrete there instead: angular lumps cut from blocks, slab fragments with broken outlines,
and small debris between them, their faces subdivided and roughened, fracture edges kept sharp. The steps, treads,
grooves and rebar of the pile are kept as they are.

Run:  blender -b --factory-startup -P build_r3_rubble.py
Writes <model>_<node>_look.glb next to the wave-1 models (materials by name, mapped to .tres on import).
"""
import math
import random

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector, noise

WAVE1 = "D:/GAME_DEMO/game/assets/models/graphics_pilot/realistic_map/wave1/"
# (model, node of the pile, output)
JOBS = [("fire_stairs.glb", "Rubble", "fire_stairs_rubble_look.glb"),
        ("fire_stairs.glb", "Upper", "fire_stairs_upper_look.glb"),
        ("main_stairs.glb", "Upper", "main_stairs_upper_look.glb")]
SHARD_MATERIAL = "W1Concrete"
LOOK_MATERIAL = "W1RubbleLook"
# A loose part of SHARD_MATERIAL this small and this simple is a shard of the pile.
SHARD_MAX_SIZE = 1.3
SHARD_MAX_FACES = 60
SLAB_SHARE = 0.32
DEBRIS_PER_PIECE = 1.6
SHARP_ANGLE = math.radians(40.0)
UV_PER_METRE = 1.0


def random_unit(rng: random.Random) -> Vector:
    z = rng.uniform(-1.0, 1.0)
    turn = rng.uniform(0.0, math.tau)
    flat = math.sqrt(1.0 - z * z)
    return Vector((flat * math.cos(turn), flat * math.sin(turn), z))


def block(bm: bmesh.types.BMesh, half: Vector, rng: random.Random, cuts: int, in_plane: bool) -> list:
    """A box of these half sizes with corners and edges broken off by random planes. Returns its vertices."""
    made = bmesh.ops.create_cube(bm, size=2.0, matrix=Matrix.Diagonal((half.x, half.y, half.z, 1.0)))
    verts = list(made["verts"])
    for _ in range(cuts):
        normal = random_unit(rng)
        if in_plane:
            # A slab breaks across its face: the cut planes stand nearly upright on it.
            normal.z *= 0.15
            normal.normalize()
        reach = abs(normal.x) * half.x + abs(normal.y) * half.y + abs(normal.z) * half.z
        faces = list({f for v in verts for f in v.link_faces})
        edges = list({e for v in verts for e in v.link_edges})
        cut = bmesh.ops.bisect_plane(bm, geom=verts + edges + faces, dist=0.0001, plane_co=normal * reach * rng.uniform(0.5, 0.88),
            plane_no=normal, clear_outer=True)
        verts = [v for v in verts if v.is_valid]
        rim = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        verts += [v for v in cut["geom_cut"] if isinstance(v, bmesh.types.BMVert) and v not in verts]
        if len(rim) >= 3:
            bmesh.ops.contextual_create(bm, geom=rim)
    return [v for v in verts if v.is_valid]


def piece(rng: random.Random, centre: Vector, size: float, kind: str, uv_name: str) -> bpy.types.Object:
    bm = bmesh.new()
    if kind == "slab":
        half = Vector((size * rng.uniform(0.9, 1.5), size * rng.uniform(0.55, 1.0), rng.uniform(0.04, 0.07)))
        block(bm, half, rng, rng.randint(4, 7), True)
        turn = Euler((rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(0.0, math.tau)))
    else:
        half = Vector((size * rng.uniform(0.6, 1.0), size * rng.uniform(0.5, 0.9), size * rng.uniform(0.4, 0.8)))
        block(bm, half, rng, rng.randint(6, 11), False)
        turn = Euler((rng.uniform(0.0, math.tau), rng.uniform(0.0, math.tau), rng.uniform(0.0, math.tau)))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    if kind != "debris":
        bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=2 if size > 0.3 else 1, use_grid_fill=True, smooth=0.0)
    bm.normal_update()
    seed = Vector((rng.uniform(0, 50), rng.uniform(0, 50), rng.uniform(0, 50)))
    rough = min(1.0, size / 0.3)
    for v in bm.verts:
        p = v.co + seed
        v.co += v.normal * (noise.noise(p * 7.0) * 0.02 + noise.noise(p * 21.0) * 0.008) * rough
    bm.normal_update()
    uv = bm.loops.layers.uv.verify()
    offset = Vector((rng.uniform(0, 4), rng.uniform(0, 4), rng.uniform(0, 4)))
    for face in bm.faces:
        n = face.normal
        axis = max(range(3), key=lambda k: abs(n[k]))
        a, b = [k for k in range(3) if k != axis]
        for loop in face.loops:
            loop[uv].uv = ((loop.vert.co[a] + offset[a]) * UV_PER_METRE, (loop.vert.co[b] + offset[b]) * UV_PER_METRE)
        face.smooth = True
    mesh = bpy.data.meshes.new("Piece")
    bm.to_mesh(mesh)
    bm.free()
    # Joined meshes merge their UV layers by name: the pieces use the name of the kept parts' first layer.
    mesh.uv_layers[0].name = uv_name
    mesh.set_sharp_from_angle(angle=SHARP_ANGLE)
    mesh.materials.append(bpy.data.materials.get(LOOK_MATERIAL) or bpy.data.materials.new(LOOK_MATERIAL))
    obj = bpy.data.objects.new("Piece", mesh)
    obj.matrix_world = Matrix.Translation(centre) @ turn.to_matrix().to_4x4()
    bpy.context.collection.objects.link(obj)
    return obj


def build(model: str, node: str, output: str) -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=WAVE1 + model)
    pile = bpy.data.objects[node]
    uv_name = pile.data.uv_layers[0].name
    for obj in list(bpy.data.objects):
        if obj != pile:
            bpy.data.objects.remove(obj, do_unlink=True)
    bpy.context.view_layer.objects.active = pile
    pile.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    # The models are exported flat-shaded (every face its own vertices): weld, then each shard is one loose part.
    bpy.ops.mesh.remove_doubles(threshold=0.0008)
    bpy.ops.mesh.separate(type='LOOSE')
    bpy.ops.object.mode_set(mode='OBJECT')
    rng = random.Random(27800 + len(output))
    parts = list(bpy.context.selected_objects)
    kept: list[bpy.types.Object] = []
    spots: list[tuple[Vector, float]] = []
    for obj in parts:
        mesh = obj.data
        used = {obj.material_slots[p.material_index].material.name for p in mesh.polygons}
        points = np.array([obj.matrix_world @ v.co for v in mesh.vertices])
        extent = points.max(axis=0) - points.min(axis=0)
        if used == {SHARD_MATERIAL} and float(extent.max()) <= SHARD_MAX_SIZE and 8 <= len(mesh.polygons) <= SHARD_MAX_FACES:
            spots.append((Vector(points.mean(axis=0)), float(np.sort(extent)[1])))
            bpy.data.objects.remove(obj, do_unlink=True)
        else:
            kept.append(obj)
    made: list[bpy.types.Object] = []
    for centre, width in spots:
        kind = "slab" if rng.random() < SLAB_SHARE else "lump"
        size = width * (rng.uniform(0.5, 0.8) if kind == "slab" else rng.uniform(0.4, 0.7))
        made.append(piece(rng, centre, size, kind, uv_name))
        debris = int(DEBRIS_PER_PIECE) + (1 if rng.random() < DEBRIS_PER_PIECE % 1.0 else 0)
        for _ in range(debris):
            # Small pieces lie in the gaps around the big one, never above the top of the pile.
            near = centre + Vector((rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(-0.25, 0.05)))
            made.append(piece(rng, near, rng.uniform(0.035, 0.09), "debris", uv_name))
    bpy.ops.object.select_all(action='DESELECT')
    for obj in kept + made:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = (kept or made)[0]
    bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = node
    joined.data.name = node
    triangles = sum(len(p.vertices) - 2 for p in joined.data.polygons)
    bpy.ops.export_scene.gltf(filepath=WAVE1 + output, export_format='GLB', use_selection=True, export_tangents=True,
        export_materials='EXPORT', export_image_format='NONE', export_yup=True, export_apply=True)
    print("R3_RUBBLE %s %s: %d pieces at %d shards, %d parts kept, %d triangles -> %s" % (model, node, len(made), len(spots), len(kept), triangles, output))


for job in JOBS:
    build(*job)
