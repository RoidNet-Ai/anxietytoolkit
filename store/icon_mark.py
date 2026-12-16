"""The app's mark: a bell, drawn as one flat mass.

This module is the only place the mark exists. `tools/make_icons.py` (in the
RoidNet skills repo) imports it to render the launcher icons, the iOS set, the
adaptive foreground and the Play listing icon, all from a single 1024 render;
`store/make_art.py` keeps the tile palette in step with `PALETTE` here.

Every edge is a filled shape, never a stroke: the mark this replaced was three
arcs, and at 48 px the gaps between them closed up and it read as a WiFi fan.
The loop and the seam are holes punched in the mask, so the tile's own
gradient shows through them instead of a flat patch.

Draw into a square canvas of `size` px, in fractions of `size` only, so the
same code is correct at 48 and at 1024.
"""

import math

from PIL import Image, ImageDraw

# The app's own palette (lib/core/theme/app_theme.dart): plum ground, apricot
# light. Store art and launcher icon both read these, so neither can drift.
PALETTE = {
    'top': (0x2A, 0x18, 0x22),
    'bottom': (0x4A, 0x25, 0x38),
    'accent': (0xDE, 0x8B, 0x57),
}


def draw(d, size, accent):
    """A bell: loop crown, cut-paper seam, clapper resting on the rim."""
    S = 4                                   # supersample, then downsample
    n = size * S
    G = n * 0.93                            # glyph height as a share of the tile
    body_v, w0, w1, ry = 0.64, 0.076, 0.300, 0.060
    lip_h, seam, band = 0.036, 0.098, 0.017
    cr = 0.052                              # clapper radius
    lip_bot = body_v + lip_h * 0.55
    cly = lip_bot + cr - 0.006              # clapper rests on the rim, no droplet
    top, bot = -0.175, cly + cr             # loop top to clapper bottom

    def w(t):
        return w0 + (w1 - w0) * (math.sin(t * math.pi / 2) ** 0.85)

    mask = Image.new("L", (n, n), 0)
    m = ImageDraw.Draw(mask)
    cx = cy = n * 0.5
    vc = (top + bot) / 2

    def X(u):
        return cx + G * u

    def Y(v):
        return cy + G * (v - vc)

    pts = []
    for i in range(201):                    # left side, bottom to top
        t = 1 - i / 200
        pts.append((X(-w(t)), Y(body_v * t)))
    for i in range(1, 80):                  # dome
        a = math.pi + math.pi * i / 80
        pts.append((X(w0 * math.cos(a)), Y(ry * math.sin(a))))
    for i in range(201):                    # right side, top to bottom
        t = i / 200
        pts.append((X(w(t)), Y(body_v * t)))
    m.polygon(pts, fill=255)
    ro, ri, rcy = 0.062, 0.030, -0.075      # loop: crown wide enough to read at 48
    m.ellipse([X(-ro), Y(rcy - ro), X(ro), Y(rcy + ro)], fill=255)
    m.ellipse([X(-ri), Y(rcy - ri), X(ri), Y(rcy + ri)], fill=0)
    m.rounded_rectangle(
        [X(-0.336), Y(body_v - lip_h * 0.45), X(0.336), Y(lip_bot)],
        radius=G * 0.013, fill=255)
    m.ellipse([X(-cr), Y(cly - cr), X(cr), Y(cly + cr)], fill=255)
    m.rectangle([0, Y(seam - band / 2), n, Y(seam + band / 2)], fill=0)

    mask = mask.rotate(-5.0, resample=Image.BICUBIC, center=(cx, cy))
    x0, y0, x1, y1 = mask.getbbox()         # centre the tilted mark on its own box
    mask = mask.transform(
        mask.size, Image.AFFINE,
        (1, 0, -((n - 1 - x1) - x0) / 2, 0, 1, -((n - 1 - y1) - y0) / 2),
        resample=Image.BICUBIC)
    mask = mask.resize((size, size), Image.LANCZOS)
    base = getattr(d, "_image", None) or d.im
    base.paste(Image.new("RGBA", (size, size), tuple(accent) + (255,)),
               (0, 0), mask)
