"""T-288. Seamless 14 m road wear mask: fissures, repair cuts, eroded paint."""
from pathlib import Path
from random import Random

import cv2
import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[4] / "game/assets/textures/graphics_pilot/realistic_map/wave7"
rng = Random(288)
noise = np.random.default_rng(288)
N = 1024
y, x = np.mgrid[:N, :N].astype(np.float32)
cracks = np.zeros((N, N), np.uint8)
repairs = np.zeros_like(cracks)


def field(n):
    grid = noise.standard_normal((n, n), dtype=np.float32)
    return cv2.remap(grid, x * n / N, y * n / N, cv2.INTER_CUBIC, borderMode=cv2.BORDER_WRAP)


def split(a, b, depth):
    if depth == 0:
        return [a]
    m = (a + b) / 2 + noise.normal(0, np.linalg.norm(b - a) * 0.14, 2)
    return split(a, m, depth - 1) + split(m, b, depth - 1)


def fracture(a, b, width):
    points = split(a, b, 5) + [b]
    for dx in (-N, 0, N):
        for dy in (-N, 0, N):
            line = np.int32(np.array(points) + (dx, dy))
            cv2.polylines(cracks, [line], False, 255, width, cv2.LINE_AA)
    if width > 1:
        for _ in range(3):
            start = rng.choice(points[4:-3])
            fracture(start, start + (b - a) * 0.18 + noise.normal(0, 52, 2), width - 1)


for _ in range(18):
    origin = noise.uniform(0, N, 2)
    fracture(origin, origin + noise.uniform(-295, 295, 2), rng.choice([2, 2, 3]))
for a, b, w, h in [(61, 53, 198, 113), (172, 580, 93, 291), (605, 318, 210, 153),
                   (531, 385, 108, 79), (788, 820, 186, 123), (345, 244, 118, 59)]:
    cv2.rectangle(repairs, (a, b), (a + w, b + h), rng.randint(146, 242), -1)
repairs = cv2.remap(repairs, x + field(25) * 3 + field(310), y + field(26) * 4 + field(400),
                    cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)
wear = np.clip(129 + 39 * field(48) + 33 * field(186) + 38 * field(N), 0, 255)
Image.fromarray(np.dstack([cracks, repairs, np.uint8(wear)])).save(OUT / "road_wear_look.png")
