#!/usr/bin/env python3
"""Traces references/splash.webp into the paths that SplashTransition draws.

Needs Pillow. Run from the package root:

    python3 tool/trace_splash.py && dart format lib
"""

import base64
import struct

from PIL import Image, ImageChops, ImageFilter

SOURCE = 'references/splash.webp'
OUTPUT = 'lib/src/transitions/splash_frames.dart'

FRAMES = 41  # One splash. The file then repeats it.
# Black borders of the file, which are not part of the art.
LEFT = 8
BOTTOM = 2
SCALE = 4  # Traced at this multiple of the source size.

# Background, deep, water, shade and foam.
PALETTE = [(0, 0, 0), (19, 102, 123), (60, 127, 150), (112, 214, 216),
           (214, 245, 246)]


def labels(frame):
    """An image holding the palette index of every pixel."""
    frame = frame.crop((LEFT, 0, frame.width, frame.height - BOTTOM))
    frame = frame.resize((frame.width * SCALE, frame.height * SCALE),
                         Image.BICUBIC)
    palette = Image.new('P', (1, 1))
    flat = [v for color in PALETTE for v in color]
    palette.putpalette(flat + flat[:3] * (256 - len(PALETTE)))
    indexed = frame.quantize(palette=palette, dither=Image.Dither.NONE)
    grey = Image.frombytes('L', indexed.size, indexed.tobytes())
    grey = grey.point(lambda v: v if v < len(PALETTE) else 0)
    # Removes the slivers of in-between colors along soft edges.
    return grey.filter(ImageFilter.ModeFilter(5))


def contours(mask):
    """Closed outlines of the set pixels of [mask], along pixel edges."""
    width, height = mask.size
    data = mask.tobytes()

    def inside(x, y):
        return 0 <= x < width and 0 <= y < height and data[y * width + x] != 0

    # Directed edges with the inside on their right, keyed by start point.
    edges = {}
    for y in range(height):
        for x in range(width):
            if not data[y * width + x]:
                continue
            if not inside(x, y - 1):
                edges.setdefault((x, y), []).append((x + 1, y))
            if not inside(x + 1, y):
                edges.setdefault((x + 1, y), []).append((x + 1, y + 1))
            if not inside(x, y + 1):
                edges.setdefault((x + 1, y + 1), []).append((x, y + 1))
            if not inside(x - 1, y):
                edges.setdefault((x, y + 1), []).append((x, y))

    loops = []
    while edges:
        start = next(iter(edges))
        loop = [start]
        point = start
        while True:
            targets = edges[point]
            following = targets.pop()
            if not targets:
                del edges[point]
            point = following
            if point == start:
                break
            loop.append(point)
        loops.append(loop)
    return loops


def simplify(points, tolerance):
    """Douglas-Peucker on a closed outline."""
    far = max(range(len(points)),
              key=lambda i: (points[i][0] - points[0][0]) ** 2 +
              (points[i][1] - points[0][1]) ** 2)
    ring = points + points[:1]
    keep = {0, far, len(points)}
    stack = [(0, far), (far, len(points))]
    while stack:
        a, b = stack.pop()
        (ax, ay), (bx, by) = ring[a], ring[b]
        dx, dy = bx - ax, by - ay
        length = (dx * dx + dy * dy) ** 0.5 or 1
        worst, index = 0, None
        for i in range(a + 1, b):
            d = abs((ring[i][0] - ax) * dy - (ring[i][1] - ay) * dx) / length
            if d > worst:
                worst, index = d, i
        if worst > tolerance:
            keep.add(index)
            stack += [(a, index), (index, b)]
    return [ring[i] for i in sorted(keep) if i < len(points)]


def area(points):
    pairs = zip(points, points[1:] + points[:1])
    return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in pairs)) / 2


def layers(frame):
    """The masks to paint, back to front: everything, then each lighter color."""
    index = labels(frame)
    silhouette = index.point(lambda v: 255 if v else 0)
    masks = [silhouette]
    for color in range(2, len(PALETTE)):
        mask = index.point(lambda v, c=color: 255 if v == c else 0)
        # Grown slightly so that no seam shows between neighbouring colors.
        mask = mask.filter(ImageFilter.MaxFilter(3))
        masks.append(ImageChops.darker(mask, silhouette))
    return masks


def main():
    image = Image.open(SOURCE)
    values = []
    size = None
    for number in range(FRAMES):
        image.seek(number)
        for mask in layers(image.convert('RGB')):
            size = mask.size
            shapes = [simplify(c, 1.6) for c in contours(mask) if area(c) >= 24]
            shapes = [s for s in shapes if len(s) >= 3]
            values.append(len(shapes))
            for shape in shapes:
                values.append(len(shape))
                for point in shape:
                    values += point

    packed = struct.pack('<%dH' % len(values), *values)
    text = base64.b64encode(packed).decode()
    lines = '\n'.join(
        "    '%s'" % text[i:i + 72] for i in range(0, len(text), 72))
    with open(OUTPUT, 'w') as out:
        out.write(
            '// Generated by tool/trace_splash.py. Do not edit.\n\n'
            '/// Number of drawn frames in the splash.\n'
            'const splashFrameCount = %d;\n\n'
            '/// Width of the traced artwork.\n'
            'const splashArtWidth = %d.0;\n\n'
            '/// Height of the traced artwork.\n'
            'const splashArtHeight = %d.0;\n\n'
            '/// Base64 of little-endian 16-bit integers. For every frame, and\n'
            '/// for each of its four layers: the number of outlines, then each\n'
            '/// outline as its number of points followed by x, y pairs.\n'
            'const splashData =\n%s;\n' % (FRAMES, size[0], size[1], lines))
    print(len(values), 'values,', len(text), 'characters')


if __name__ == '__main__':
    main()
