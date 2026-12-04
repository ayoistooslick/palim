#!/usr/bin/env python3
"""Generate Android launcher PNGs from the same geometry as assets/art/icon.svg.

Android needs PNG icons, and the CI image may not have an SVG rasteriser, so the
mark is drawn here with a tiny supersampled rasteriser and written with zlib.
"""
import pathlib
import struct
import zlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "art"

INK = (0x11, 0x12, 0x17, 255)
PAPER = (0xF2, 0xEF, 0xE8, 255)
LIME = (0xD5, 0xF3, 0x6B, 255)
CLAY = (0xE9, 0x8C, 0x69, 255)
VIOLET = (0x61, 0x58, 0xA6, 255)
TRANSPARENT = (0, 0, 0, 0)

SUPERSAMPLE = 4


class Canvas:
    def __init__(self, size):
        self.size = size
        self.pixels = [[TRANSPARENT for _ in range(size)] for _ in range(size)]

    def blend(self, x, y, color, coverage):
        if coverage <= 0 or not (0 <= x < self.size and 0 <= y < self.size):
            return
        dst = self.pixels[y][x]
        alpha = coverage * (color[3] / 255.0)
        out_alpha = alpha + dst[3] / 255.0 * (1 - alpha)
        if out_alpha <= 0:
            return
        rgb = []
        for i in range(3):
            value = (color[i] * alpha + dst[i] * (dst[3] / 255.0) * (1 - alpha)) / out_alpha
            rgb.append(int(round(value)))
        self.pixels[y][x] = (rgb[0], rgb[1], rgb[2], int(round(out_alpha * 255)))

    def shape(self, bbox, inside, color):
        x0, y0, x1, y1 = bbox
        x0 = max(0, int(x0))
        y0 = max(0, int(y0))
        x1 = min(self.size, int(x1) + 1)
        y1 = min(self.size, int(y1) + 1)
        step = 1.0 / (SUPERSAMPLE + 1)
        for y in range(y0, y1):
            for x in range(x0, x1):
                hits = 0
                for sy in range(SUPERSAMPLE):
                    for sx in range(SUPERSAMPLE):
                        px = x + (sx + 0.5) * step * (SUPERSAMPLE / SUPERSAMPLE)
                        py = y + (sy + 0.5) * step * (SUPERSAMPLE / SUPERSAMPLE)
                        if inside(px, py):
                            hits += 1
                if hits:
                    self.blend(x, y, color, hits / float(SUPERSAMPLE * SUPERSAMPLE))

    def rounded_rect(self, x0, y0, x1, y1, radius, color):
        radius = min(radius, (x1 - x0) / 2, (y1 - y0) / 2)

        def inside(px, py):
            if not (x0 <= px <= x1 and y0 <= py <= y1):
                return False
            cx = min(max(px, x0 + radius), x1 - radius)
            cy = min(max(py, y0 + radius), y1 - radius)
            return (px - cx) ** 2 + (py - cy) ** 2 <= radius ** 2

        self.shape((x0 - 1, y0 - 1, x1 + 1, y1 + 1), inside, color)

    def circle(self, cx, cy, radius, color):
        def inside(px, py):
            return (px - cx) ** 2 + (py - cy) ** 2 <= radius ** 2

        self.shape((cx - radius - 1, cy - radius - 1, cx + radius + 1, cy + radius + 1), inside, color)

    def png_bytes(self):
        raw = bytearray()
        for row in self.pixels:
            raw.append(0)
            for pixel in row:
                raw.extend(pixel)
        width = height = self.size

        def chunk(tag, data):
            out = struct.pack(">I", len(data)) + tag + data
            return out + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

        header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
        return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(
            b"IDAT", zlib.compress(bytes(raw), 9)
        ) + chunk(b"IEND", b"")


def draw_mark(size, background, scale=1.0, transparent=False):
    """512-unit design space scaled into a square canvas."""
    canvas = Canvas(size)
    unit = size / 512.0 * scale
    offset = (size - 512.0 * unit) / 2.0

    def u(value):
        return offset + value * unit

    if not transparent:
        canvas.rounded_rect(0, 0, size - 1, size - 1, 116 * unit, background)

    # Lime stem
    canvas.rounded_rect(u(140), u(112), u(204), u(400), 18 * unit, LIME)
    # Paper bowl
    canvas.rounded_rect(u(196), u(112), u(372), u(236), 62 * unit, PAPER)
    # Clay spark
    canvas.circle(u(392), u(150), 26 * unit, CLAY)
    # Violet underline
    canvas.rounded_rect(u(120), u(428), u(260), u(442), 7 * unit, VIOLET)
    return canvas


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    specs = [
        ("icon_512.png", 512, INK, 1.0, False),
        ("icon_192.png", 192, INK, 1.0, False),
        ("icon_432.png", 432, TRANSPARENT, 0.72, True),
    ]
    for name, size, background, scale, transparent in specs:
        canvas = draw_mark(size, background, scale=scale, transparent=transparent)
        path = OUT / name
        path.write_bytes(canvas.png_bytes())
        print(f"  {name}: {size}x{size} {path.stat().st_size} bytes")


if __name__ == "__main__":
    main()
