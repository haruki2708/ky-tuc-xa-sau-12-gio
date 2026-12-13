"""T-288: tileable spalling, mineral grain and dust masks, no input images."""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
OUT = ROOT / "game/assets/textures/graphics_pilot/realistic_map/wave1"
rng = np.random.default_rng(288)
N = 1024
y, x = np.mgrid[:N, :N].astype(np.float32) / N


def field(w, h):
    grid = rng.standard_normal((h, w), dtype=np.float32)
    return cv2.remap(grid, x * w, y * h, cv2.INTER_CUBIC, borderMode=cv2.BORDER_WRAP)


# Large contiguous scars broken into flakes along their boundaries. The coat
# thickness varies independently of the sand and the pores in the mortar.
grain = field(N, N)
pores = np.clip(field(420, 420) - 0.9, 0, 1)
coat = sum(field(5 * 2**i, 6 * 2**i) * 0.71**i for i in range(8))
sand = 0.6 + 0.11 * field(34, 29) + 0.10 * field(185, 240) + 0.15 * grain - 0.31 * pores
dust = 0.5 + field(11, 9) * 0.17 + grain * 0.12 + field(88, 56) * 0.11
rgb = np.stack([0.44 + 0.11 * coat + 0.023 * grain, sand, dust], axis=-1)
Image.fromarray(np.uint8(np.clip(rgb, 0, 1) * 255)).save(OUT / "plaster_loss_look.png")
