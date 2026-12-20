#!/usr/bin/env python3
"""Generate the EmeraldTok app icon (1024x1024 PNG) with no dependencies."""
import math
import struct
import zlib
from pathlib import Path

S = 2048  # supersampled canvas (2x)


def lerp(a, b, t):
    return a + (b - a) * t


def blend(dst, src, alpha):
    return (int(lerp(dst[0], src[0], alpha)), int(lerp(dst[1], src[1], alpha)), int(lerp(dst[2], src[2], alpha)))


def point_in_poly(x, y, pts):
    inside = False
    n = len(pts)
    j = n - 1
    for i in range(n):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi):
            inside = not inside
        j = i
    return inside


def dist_to_seg(px, py, ax, ay, bx, by):
    vx, vy = bx - ax, by - ay
    wx, wy = px - ax, py - ay
    length2 = vx * vx + vy * vy
    t = 0.0 if length2 == 0 else max(0.0, min(1.0, (wx * vx + wy * vy) / length2))
    cx, cy = ax + t * vx, ay + t * vy
    return math.hypot(px - cx, py - cy)


class Canvas:
    def __init__(self, w, h, bg):
        self.w, self.h = w, h
        self.buf = [list(bg) for _ in range(w * h)]

    def get(self, x, y):
        return self.buf[y * self.w + x]

    def put(self, x, y, c):
        self.buf[y * self.w + x] = c

    def fill_poly(self, pts, color_fn, alpha=1.0):
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        x0, x1 = max(0, int(min(xs))), min(self.w - 1, int(max(xs)) + 1)
        y0, y1 = max(0, int(min(ys))), min(self.h - 1, int(max(ys)) + 1)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if point_in_poly(x + 0.5, y + 0.5, pts):
                    c = color_fn(x, y) if callable(color_fn) else color_fn
                    self.put(x, y, blend(self.get(x, y), c, alpha))

    def stroke(self, pts, color, width, alpha=1.0, closed=True):
        segs = list(zip(pts, pts[1:] + ([pts[0]] if closed else [])))
        minx = min(p[0] for p in pts) - width
        maxx = max(p[0] for p in pts) + width
        miny = min(p[1] for p in pts) - width
        maxy = max(p[1] for p in pts) + width
        x0, x1 = max(0, int(minx)), min(self.w - 1, int(maxx) + 1)
        y0, y1 = max(0, int(miny)), min(self.h - 1, int(maxy) + 1)
        half = width / 2.0
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px, py = x + 0.5, y + 0.5
                for (ax, ay), (bx, by) in segs:
                    if dist_to_seg(px, py, ax, ay, bx, by) <= half:
                        self.put(x, y, blend(self.get(x, y), color, alpha))
                        break

    def glow(self, cx, cy, radius, color, strength, alpha_fn=None):
        x0, x1 = max(0, int(cx - radius)), min(self.w - 1, int(cx + radius))
        y0, y1 = max(0, int(cy - radius)), min(self.h - 1, int(cy + radius))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                d = math.hypot(x - cx, y - cy) / radius
                if d < 1.0:
                    a = (1.0 - d) ** 2 * strength
                    self.put(x, y, blend(self.get(x, y), color, a))

    def downsample(self, factor):
        w, h = self.w // factor, self.h // factor
        out = bytearray()
        for y in range(h):
            out.append(0)
            for x in range(w):
                r = g = b = 0
                for dy in range(factor):
                    for dx in range(factor):
                        pr, pg, pb = self.buf[(y * factor + dy) * self.w + (x * factor + dx)]
                        r += pr; g += pg; b += pb
                n = factor * factor
                out += bytes((r // n, g // n, b // n))
        return w, h, bytes(out)


def build_icon(path: Path):
    # Background gradient
    top = (7, 27, 24)
    bottom = (17, 78, 61)

    def bg_color(x, y):
        t = y / (S - 1)
        return (int(lerp(top[0], bottom[0], t)), int(lerp(top[1], bottom[1], t)), int(lerp(top[2], bottom[2], t)))

    canvas = Canvas(S, S, top)
    for y in range(S):
        c = bg_color(0, y)
        for x in range(S):
            canvas.put(x, y, list(c))

    # Halo behind the gem
    canvas.glow(S * 0.5, S * 0.46, S * 0.46, (82, 242, 166), 0.30)
    canvas.glow(S * 0.5, S * 0.50, S * 0.28, (156, 247, 208), 0.16)

    cx, cy = S / 2, S / 2

    def p(x, y):
        # coordinates designed on a 1024 grid
        return (x * S / 1024.0, y * S / 1024.0)

    outer = [p(362, 196), p(662, 196), p(824, 464), p(512, 902), p(200, 464)]
    table = [p(444, 300), p(580, 300), p(672, 464), p(512, 668), p(352, 464)]

    # silhouette underlay
    canvas.fill_poly(outer, (10, 48, 38), 1.0)

    # crown facets
    canvas.fill_poly([p(362, 196), p(662, 196), p(580, 300), p(444, 300)], (156, 247, 208))
    canvas.fill_poly([p(362, 196), p(444, 300), p(352, 464), p(200, 464)], (45, 178, 122))
    canvas.fill_poly([p(662, 196), p(824, 464), p(672, 464), p(580, 300)], (82, 242, 166))

    # pavilion facets
    canvas.fill_poly([p(200, 464), p(352, 464), p(512, 668)], (34, 150, 104))
    canvas.fill_poly([p(824, 464), p(512, 668), p(672, 464)], (24, 122, 88))
    canvas.fill_poly([p(200, 464), p(512, 668), p(512, 902)], (16, 96, 72))
    canvas.fill_poly([p(824, 464), p(512, 902), p(512, 668)], (9, 66, 52))

    # table with diagonal gradient + sheen
    ta = p(444, 300)
    tb = p(672, 464)
    min_t, max_t = ta[0] + ta[1], tb[0] + tb[1]

    def table_color(x, y):
        t = max(0.0, min(1.0, ((x + y) - min_t) / (max_t - min_t)))
        return (int(lerp(214, 52, t)), int(lerp(255, 242, t)), int(lerp(238, 166, t)))

    canvas.fill_poly(table, table_color)

    # sheen stripe across the table
    canvas.fill_poly([p(456, 300), p(506, 300), p(424, 414), p(398, 414)], (240, 255, 250), 0.42)

    # outlines and facet lines
    ink = (4, 26, 21)
    canvas.stroke(outer, ink, 12 * S / 1024)
    canvas.stroke(table, ink, 8 * S / 1024)
    for a, b in [(p(444, 300), p(362, 196)), (p(580, 300), p(662, 196)),
                 (p(352, 464), p(200, 464)), (p(672, 464), p(824, 464)),
                 (p(512, 668), p(512, 902))]:
        canvas.stroke([a, b], ink, 7 * S / 1024, closed=False)

    # rim highlight
    canvas.stroke(outer, (156, 247, 208), 4 * S / 1024, alpha=0.55)

    # sparkles
    for (sx, sy, r, a) in [(p(786, 250)[0], p(786, 250)[1], 30 * S / 1024, 0.95),
                           (p(238, 612)[0], p(238, 612)[1], 20 * S / 1024, 0.75),
                           (p(742, 766)[0], p(742, 766)[1], 15 * S / 1024, 0.6)]:
        canvas.glow(sx, sy, r * 2.4, (200, 255, 232), a)
        canvas.fill_poly([(sx, sy - r), (sx + r * 0.16, sy - r * 0.16), (sx + r, sy),
                          (sx + r * 0.16, sy + r * 0.16), (sx, sy + r),
                          (sx - r * 0.16, sy + r * 0.16), (sx - r, sy),
                          (sx - r * 0.16, sy - r * 0.16)], (238, 255, 250), a)

    # rounded corner mask (approximate the iOS mask, keep full bleed otherwise)
    w, h, raw = canvas.downsample(2)
    sig = b"\x89PNG\r\n\x1a\n"

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    png = sig + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)
    print(f"wrote {path} ({len(png)} bytes, {w}x{h})")


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    out_dir = root / "app" / "Resources" / "Assets.xcassets" / "AppIcon.appiconset"
    out_dir.mkdir(parents=True, exist_ok=True)
    build_icon(out_dir / "icon-1024.png")
    (out_dir / "Contents.json").write_text('''{
  "images" : [
    {
      "filename" : "icon-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''')
    assets = root / "app" / "Resources" / "Assets.xcassets"
    (assets / "Contents.json").write_text('''{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''')
