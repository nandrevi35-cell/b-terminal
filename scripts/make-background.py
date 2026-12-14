#!/usr/bin/env python3
"""Genera assets/background.jpg: un eclipse abstracto (degradado + anillo carmesí). Requiere Pillow."""
import math, os, random, sys
from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "assets", "background.jpg")
random.seed(7)
img = Image.new("RGB", (W, H), (8, 6, 6))
px = img.load()
for y in range(H):            # degradado vertical cálido
    t = y / H
    for x in range(W):
        v = int(10 + 8 * (1 - t))
        px[x, y] = (v + 2, v - 2, v - 2)
cx, cy, r = int(W * 0.80), int(H * 0.30), 170
glow = Image.new("RGB", (W, H), (0, 0, 0)); g = ImageDraw.Draw(glow)
for i in range(60, 0, -1):    # corona carmesí difusa
    rr = r + i * 5; a = int(60 * (1 - i / 60) ** 2)
    g.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(a + 25, a // 8, a // 8))
glow = glow.filter(ImageFilter.GaussianBlur(40))
img = Image.blend(img, glow, 0.55)
d = ImageDraw.Draw(img)
d.ellipse([cx - r - 6, cy - r - 6, cx + r + 6, cy + r + 6], fill=(170, 22, 30))  # anillo
d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(4, 3, 3))                        # disco oscuro
img = img.filter(ImageFilter.GaussianBlur(1.2))
noise = Image.effect_noise((W, H), 10).convert("RGB")                              # grano sutil
img = Image.blend(img, noise, 0.035)
img.save(out, quality=90)
print("background:", out)
