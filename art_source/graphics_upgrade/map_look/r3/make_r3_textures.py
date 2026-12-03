"""T-278 (R3): broken concrete for the rubble of building B's collapsed stairs, drawn by code (no scan, no AI image).

Writes rubble_concrete_look_color.png, _normal.png and _orm.png (1024 px, tiling) into assets/textures/graphics_pilot/realistic_map/wave1:
a grey cement matrix with fine pores, the stones of the aggregate showing where it broke, and a little dust.

Run:  python -I make_r3_textures.py
"""
import numpy as np
from PIL import Image

OUT = "D:/GAME_DEMO/game/assets/textures/graphics_pilot/realistic_map/wave1/"
SIZE = 1024
rng = np.random.default_rng(27801)


def tiling_noise(octaves: list[tuple[int, float]]) -> np.ndarray:
    """Sum of smooth periodic value noise: (cells across, weight)."""
    total = np.zeros((SIZE, SIZE))
    ys, xs = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    for cells, weight in octaves:
        grid = rng.random((cells, cells))
        fx, fy = xs * cells, ys * cells
        x0, y0 = np.floor(fx).astype(int) % cells, np.floor(fy).astype(int) % cells
        x1, y1 = (x0 + 1) % cells, (y0 + 1) % cells
        tx, ty = fx - np.floor(fx), fy - np.floor(fy)
        tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
        total += weight * ((grid[y0, x0] * (1 - tx) + grid[y0, x1] * tx) * (1 - ty) + (grid[y1, x0] * (1 - tx) + grid[y1, x1] * tx) * ty)
    return total / sum(weight for _, weight in octaves)


def stamp(height: np.ndarray, shade: np.ndarray, count: int, radius: tuple[float, float], lift: float, tones: tuple[float, float]) -> None:
    """Rounded stones of the aggregate, wrapped at the edges."""
    for _ in range(count):
        r = rng.uniform(*radius)
        cx, cy = rng.uniform(0, SIZE, 2)
        squash, turn = rng.uniform(0.45, 1.0), rng.uniform(0, np.pi)
        box = int(r + 2)
        ys, xs = np.mgrid[-box:box + 1, -box:box + 1]
        u = xs * np.cos(turn) + ys * np.sin(turn)
        v = (-xs * np.sin(turn) + ys * np.cos(turn)) / squash
        # Crushed stone, not pebbles: a squarish outline (between a circle and a diamond).
        d = (np.abs(u) ** 1.4 + np.abs(v) ** 1.4) ** (1 / 1.4) / r
        inside = np.clip(1.0 - d, 0.0, 1.0)
        dome = np.sqrt(np.clip(1.0 - d * d, 0.0, 1.0))
        iy, ix = (ys + int(cy)) % SIZE, (xs + int(cx)) % SIZE
        mask = inside > 0
        height[iy[mask], ix[mask]] = np.maximum(height[iy[mask], ix[mask]], 0.5 + lift * dome[mask])
        tone = rng.uniform(*tones)
        edge = np.clip(inside[mask] * 6.0, 0.0, 1.0)
        shade[iy[mask], ix[mask]] = shade[iy[mask], ix[mask]] * (1 - edge) + tone * edge


coarse = tiling_noise([(4, 1.0), (9, 0.6), (21, 0.35)])
fine = tiling_noise([(64, 1.0), (160, 0.7), (380, 0.5)])
height = 0.5 + (coarse - 0.5) * 0.25 + (fine - 0.5) * 0.18
shade = 0.58 + (coarse - 0.5) * 0.24 + (fine - 0.5) * 0.16
stamp(height, shade, 90, (7.0, 15.0), 0.26, (0.44, 0.66))
stamp(height, shade, 1100, (2.0, 6.0), 0.16, (0.42, 0.68))
# Pores: small dark pits.
for _ in range(2600):
    r = rng.uniform(0.8, 2.4)
    cx, cy = rng.integers(0, SIZE, 2)
    ys, xs = np.mgrid[-3:4, -3:4]
    pit = np.clip(1.0 - np.sqrt(xs * xs + ys * ys) / r, 0.0, 1.0)
    iy, ix = (ys + cy) % SIZE, (xs + cx) % SIZE
    height[iy, ix] -= 0.22 * pit
    shade[iy, ix] *= 1.0 - 0.45 * pit
# Dust settles pale in the hollows.
hollow = np.clip((0.5 - height) * 3.0, 0.0, 1.0)
shade = shade * (1 - 0.25 * hollow) + 0.70 * 0.25 * hollow
warm = tiling_noise([(6, 1.0), (15, 0.5)])
color = np.stack([shade * (1.0 + 0.035 * (warm - 0.5)), shade * 0.985, shade * (0.94 - 0.04 * (warm - 0.5))], axis=-1)
Image.fromarray((np.clip(color, 0, 1) * 255).astype(np.uint8)).save(OUT + "rubble_concrete_look_color.png")

dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5
dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5
strength = 26.0
normal = np.stack([-dx * strength, dy * strength, np.ones_like(height)], axis=-1)
normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
Image.fromarray(((normal * 0.5 + 0.5) * 255).astype(np.uint8)).save(OUT + "rubble_concrete_look_normal.png")

ao = np.clip(0.55 + (height - 0.3) * 1.1, 0.35, 1.0)
rough = np.clip(0.9 - 0.12 * (height - 0.5), 0.75, 0.97)
orm = np.stack([ao, rough, np.zeros_like(height)], axis=-1)
Image.fromarray((orm * 255).astype(np.uint8)).save(OUT + "rubble_concrete_look_orm.png")
print("R3_TEXTURES written")
