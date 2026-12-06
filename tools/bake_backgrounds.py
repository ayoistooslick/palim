#!/usr/bin/env python3
"""Bake parallax strips from the Kenney background tilesheet (CC0).

The pack's background tiles are opaque with a white sky, which bands badly when
tiled. This cuts the hill silhouette out of its tile, keys the white sky to
transparency (flood fill from the top edge only, so white highlights inside the
art survive), doubles it and repeats it, and writes a seamless strip.

    python3 tools/bake_backgrounds.py
"""
from __future__ import annotations

import pathlib
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[1]
SHEETS = ROOT / "assets" / "kenney" / "new-platformer" / "sheets"
OUT = ROOT / "assets" / "palim" / "bg"
ATLAS = SHEETS / "spritesheet-backgrounds-default.xml"


def _rects() -> dict[str, tuple[int, int]]:
    tree = ET.parse(ATLAS)
    return {node.get("name"): (int(node.get("x")), int(node.get("y"))) for node in tree.getroot()}


def _crop(sheet: Image.Image, name: str) -> Image.Image:
    x, y = _rects()[name]
    return sheet.crop((x, y, x + 256, y + 256))


def _content_start(tile: Image.Image) -> int:
    rgb = tile.convert("RGB")
    for y in range(tile.height):
        painted = 0
        for x in range(0, tile.width, 3):
            r, g, b = rgb.getpixel((x, y))
            if not (r > 246 and g > 246 and b > 246):
                painted += 1
        if painted > 2:
            return y
    return 0


def _key_white(image: Image.Image) -> Image.Image:
    """Flood fill the near-white sky from the top edge into transparency."""
    image = image.convert("RGBA")
    width, height = image.size
    pixels = image.load()
    stack = [(x, 0) for x in range(width)] + [(0, y) for y in range(height)] + [(width - 1, y) for y in range(height)]
    seen = set()
    while stack:
        x, y = stack.pop()
        if (x, y) in seen or not (0 <= x < width and 0 <= y < height):
            continue
        seen.add((x, y))
        r, g, b, a = pixels[x, y]
        if a == 0:
            continue
        if r > 240 and g > 240 and b > 240:
            pixels[x, y] = (r, g, b, 0)
            stack.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    return image


def _key_sky_blue(image: Image.Image) -> Image.Image:
    """Key the cloud tile's flat blue sky to transparency, keeping the white clouds."""
    image = image.convert("RGBA")
    width, height = image.size
    pixels = image.load()
    stack = [(x, 0) for x in range(width)] + [(x, height - 1) for x in range(width)] + [(0, y) for y in range(height)] + [(width - 1, y) for y in range(height)]
    seen = set()
    while stack:
        x, y = stack.pop()
        if (x, y) in seen or not (0 <= x < width and 0 <= y < height):
            continue
        seen.add((x, y))
        r, g, b, a = pixels[x, y]
        if a == 0:
            continue
        if b > r + 6 and b > 200:
            pixels[x, y] = (r, g, b, 0)
            stack.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    return image


def _strip(tile_name: str, scale: int = 2, repeats: int = 2) -> Image.Image:
    sheet = Image.open(SHEETS / "spritesheet-backgrounds-default.png")
    tile = _crop(sheet, tile_name)
    band = tile.crop((0, _content_start(tile), 256, 256))
    band = _key_white(band)
    band = band.crop((0, 1, band.width, band.height - 1))
    band = band.resize((band.width * scale, band.height * scale), Image.LANCZOS)
    strip = Image.new("RGBA", (band.width * repeats, band.height), (0, 0, 0, 0))
    for i in range(repeats):
        strip.alpha_composite(band, (i * band.width, 0))
    return strip


def _recolor(image: Image.Image, sky: tuple[int, int, int], amount: float) -> Image.Image:
    """Blend opaque pixels toward the sky so far layers read as distance."""
    out = image.copy()
    pixels = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            pixels[x, y] = (
                int(r + (sky[0] - r) * amount),
                int(g + (sky[1] - g) * amount),
                int(b + (sky[2] - b) * amount),
                a,
            )
    return out


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(SHEETS / "spritesheet-backgrounds-default.png")
    clouds = _key_sky_blue(_crop(sheet, "background_clouds"))
    clouds.save(OUT / "clouds.png")

    near = _strip("background_color_hills", 3, 2)
    near.save(OUT / "hills_near.png")
    _recolor(near, (168, 214, 242), 0.55).save(OUT / "hills_far.png")
    _strip("background_fade_trees", 3, 2).save(OUT / "trees_far.png")

    for name in ("clouds", "hills_far", "hills_near", "trees_far"):
        image = Image.open(OUT / f"{name}.png")
        print(f"{name}.png  {image.width}x{image.height}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
