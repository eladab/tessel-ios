#!/usr/bin/env python3
"""Write the 1024x1024 opaque App Store icon. Re-run from the repo root."""

import math
import struct
import zlib
from pathlib import Path

SIZE = 1024
PAPER = (244, 240, 232)
INK = (25, 25, 28)
TOP = (250, 247, 240)
LEFT = (154, 147, 135)
RIGHT = (36, 36, 40)
BRASS = (184, 150, 90)


def pixel(x: int, y: int) -> tuple[int, int, int]:
    cx = (SIZE - 1) / 2
    cy = (SIZE - 1) / 2 + 18
    dx = x - cx
    dy = y - cy
    dist = math.hypot(dx, dy)
    paper = blend(PAPER, (231, 224, 212), min(1.0, dist / (SIZE * 0.78)))

    if inside_hex(dx, dy, SIZE * 0.34):
        if inside_hex(dx, dy, SIZE * 0.325):
            cube = cube_color(dx, dy + 20)
            if cube is not None:
                return cube
            return paper
        return INK

    ring = abs(dist - SIZE * 0.40)
    if ring < SIZE * 0.006:
        return blend(paper, BRASS, 0.55)

    return paper


def cube_color(dx: float, dy: float):
    # Isometric cube centered in the hex.
    s = SIZE * 0.13
    # Top face
    top = [(-s, -s * 0.15), (0, -s * 0.72), (s, -s * 0.15), (0, s * 0.42)]
    left = [(-s, -s * 0.15), (0, s * 0.42), (0, s * 1.28), (-s, s * 0.70)]
    right = [(s, -s * 0.15), (0, s * 0.42), (0, s * 1.28), (s, s * 0.70)]
    if point_in_poly((dx, dy), top):
        return TOP
    if point_in_poly((dx, dy), left):
        return LEFT
    if point_in_poly((dx, dy), right):
        return RIGHT
    return None


def inside_hex(dx: float, dy: float, radius: float) -> bool:
    # Pointy-top hex.
    x = abs(dx)
    y = abs(dy)
    return y <= radius and (x * math.sqrt(3) + y) <= radius * math.sqrt(3)


def point_in_poly(point, polygon) -> bool:
    x, y = point
    inside = False
    j = len(polygon) - 1
    for i, (xi, yi) in enumerate(polygon):
        xj, yj = polygon[j]
        intersects = ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / ((yj - yi) or 1e-9) + xi)
        if intersects:
            inside = not inside
        j = i
    return inside


def blend(base, ink, amount):
    amount = max(0.0, min(1.0, amount))
    return tuple(int(base[i] + (ink[i] - base[i]) * amount) for i in range(3))


def write_png(path: Path) -> None:
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)
        for x in range(SIZE):
            raw.extend(pixel(x, y))
    compressed = zlib.compress(bytes(raw), 9)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    path.write_bytes(png)


if __name__ == "__main__":
    destination = Path(__file__).resolve().parents[1] / "Tessel" / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
    write_png(destination)
    print(f"Wrote {destination} ({destination.stat().st_size} bytes)")
