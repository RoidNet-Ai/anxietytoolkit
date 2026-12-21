"""The iPad 13in set: a real tablet render inside a tablet frame.

The shared kit's default template composes the iPad canvas with the phone
layout at another bleed, so the device is a phone standing in the middle of a
3:4 canvas: narrow, bleeding off the bottom edge, with a wide band of empty
ground on each side and the app's own text too small to read. That is the
"narrow phone frame, not a tablet composition" the store review rejected.

This module draws the iPad set instead, from the tablet captures the app's own
capture test writes at 2048x2732 (fastlane/screenshots/<locale>/raw-tablet/):

  * the copy block (pill, headline, subline) is measured before anything is
    drawn, and every frame in the set starts its device at the same y, one gap
    below the tallest block, so the set lines up when a shopper swipes and no
    device can cover a line of its own copy;
  * the tablet is shown whole at 80% of the canvas height, with its bezel
    following the capture's own 3:4 aspect. The raw viewport may end while a
    scrollable list continues; judge the last visible text, not the card border.
    A finished phrase or value may bleed at the device edge, but a sentence
    left mid-clause is a defect.

The palette, the copy and the counts are the app's own, read the same way the
phone frames read them.
"""
from __future__ import annotations

import os

import numpy as np
from PIL import Image, ImageDraw

from sheet import artkit as K
from sheet import counts as C
from sheet import palette as P

TABLET_FRAC = 0.80      # device height as a share of the canvas: a 13" plate is
                        # the frame's subject, so it takes the room the brand
                        # block does not need
TOP_FLOOR = 0.13        # the device never starts above this share of the canvas
BOTTOM_MARGIN = 0.04    # ground left under the device
BEZEL = 0.0157          # bezel thickness as a share of the device height
FRAME = (14, 14, 18)    # the same bezel colour the phone frames use

# The tablet canvas's own type scale. The phone frames set 54/112/40 at 1320
# wide; a 2064-wide canvas with a 68%-height device has less room above the
# device, so the block is set smaller and measured rather than assumed.
PILL = 34
TITLE = 104
TITLE_MIN = 72
SUB = 34
TOP = 64
PILL_GAP = 28
SUB_GAP = 36


def _wrap(d, text, f, lang, max_w):
    return K.wrap(d, text, f, lang, max_w)


def _block(d, lang, frame, max_w, nums):
    """Pill, headline and subline measured for one frame."""
    pill = C.fill(frame['pill'], nums)
    sub = C.fill(frame['sub'], nums)
    lines = [[(C.fill(t, nums), a) for t, a in line] for line in frame['lines']]
    label = pill.upper() if lang == 'en' else pill
    pf = K.font(lang, PILL, 'black')
    ph = int(PILL * 1.62)
    pw = K.tw(d, label, pf, lang) + int(PILL * 1.7)
    size = TITLE
    while size > TITLE_MIN:
        hf = K.font(lang, size, 'black')
        widest = max(sum(K.tw(d, t, hf, lang) for t, _ in line)
                     + int(size * 0.22) * max(0, len(line) - 1)
                     for line in lines)
        if widest <= max_w:
            break
        size -= 4
    hf = K.font(lang, size, 'black')
    sub_size = SUB
    while True:
        sf = K.font(lang, sub_size, 'bold')
        wrapped = _wrap(d, sub, sf, lang, int(max_w * 1.02))
        if len(wrapped) <= 2 or sub_size <= int(SUB * 0.8):
            break
        sub_size -= 2
    lead = K.LEAD.get(lang, 1.16)
    h = (ph + PILL_GAP + int(size * lead) * len(lines) + SUB_GAP
         + int(sub_size * 1.42) * len(wrapped))
    return {'label': label, 'pill_w': pw, 'pill_h': ph, 'lines': lines,
            'title': size, 'sub': sub_size, 'sub_lines': wrapped, 'h': h}


def _draw_block(img, lang, b, cx, top):
    d = ImageDraw.Draw(img)
    pf = K.font(lang, PILL, 'black')
    d.rounded_rectangle([cx - b['pill_w'] / 2, top, cx + b['pill_w'] / 2,
                         top + b['pill_h']], radius=b['pill_h'] / 2,
                        fill=b['pill_fill'] + (255,))
    d.text((cx, top + b['pill_h'] / 2), b['label'], font=pf,
           fill=b['pill_ink'] + (255,), anchor='mm', **K._kw(lang))
    y = top + b['pill_h'] + PILL_GAP
    hf = K.font(lang, b['title'], 'black')
    for line in b['lines']:
        total = sum(K.tw(d, t, hf, lang) for t, _ in line) + \
            int(b['title'] * 0.22) * max(0, len(line) - 1)
        x = cx - total / 2
        for text, accent in line:
            col = b['accent'] if accent else b['ink']
            d.text((x, y), text, font=hf, fill=col + (255,),
                   stroke_width=1 if lang == 'en' else 0, stroke_fill=col + (255,),
                   **K._kw(lang))
            x += K.tw(d, text, hf, lang) + int(b['title'] * 0.22)
        y += int(b['title'] * K.LEAD.get(lang, 1.16))
    y += SUB_GAP
    sf = K.font(lang, b['sub'], 'bold')
    for line in b['sub_lines']:
        d.text((cx, y), line, font=sf, fill=b['ink'] + (235,), anchor='ma',
               **K._kw(lang))
        y += int(b['sub'] * 1.42)
    return y


GROUND_TOL = 10     # a pixel this close to the screen's own ground is ground
DARK = 140          # below this the pixel is a glyph, an icon or a hairline
MAX_CUT = 0.20      # never give back more than a fifth of the viewport
ICON_SAT = 26       # above the ground's own 22: a coloured icon, not a card edge
GROUND_MAX = 0.10   # a ground cut may give back a tenth, no more: a wider
                    # band of empty paper is its own defect


def _sliced(a):
    """True when the capture's last row is not one flat colour, so the edge
    crosses a glyph, an icon or a card's edge. A flat last row cuts nothing."""
    w = a.shape[1]
    band = a[-1, int(w * 0.04):int(w * 0.96)]
    med = np.median(band, axis=0)
    return (np.abs(band - med).max(axis=1) > 12).mean() > 0.002


def _cut_row(a):
    """Where to cut the capture so its bottom edge cuts no word.

    The capture is a viewport, so its last row can land inside a line of text:
    the frame then shows half a word at the device's bottom edge, which is the
    cut the review named. A row of pure ground drops the partial row whole and
    is preferred while it costs less than a tenth of the viewport, because a
    wider band of empty paper is its own defect. Otherwise the cut goes at the
    lowest row that carries no dark pixel: a card or an icon may then bleed at
    the edge, which is how a screen edge looks, but no letter is halved.
    """
    h, w, _ = a.shape
    band = a[:, int(w * 0.04):int(w * 0.96)]
    paper = (np.abs(band - a[2, w // 2]).max(axis=2) < GROUND_TOL).mean(axis=1)
    dark = (band.sum(axis=2) < DARK * 3).any(axis=1)
    floor = int(h * (1 - MAX_CUT))
    rows = np.where(paper >= 0.97)[0]
    rows = rows[rows >= floor]
    ground_cut = int(rows.max()) if len(rows) else None
    if ground_cut is not None and (h - 1 - ground_cut) <= GROUND_MAX * h:
        return ground_cut, 'ground'
    rows = np.where(~dark)[0]
    rows = rows[rows >= floor]
    # a row with no letter can still slice an icon, which reads as a defect in
    # the same way: take the lowest clean row that nothing coloured crosses
    sat = (band.max(axis=2) - band.min(axis=2)) > ICON_SAT
    for r in sorted((int(r) for r in rows), reverse=True):
        if not sat[r:r + 5].any():
            return r, 'text'
    if len(rows):
        return int(rows.max()), 'text'
    return ground_cut, 'ground'


def clean_bottom(screen: Image.Image) -> Image.Image:
    """Cut the capture where its last row cuts nothing, and give the ground it
    releases back in that row's own colour, so the screen still ends at the
    device edge and the set keeps one geometry."""
    a = np.asarray(screen.convert('RGB'))
    if not _sliced(a.astype(int)):
        return screen
    cut, why = _cut_row(a.astype(int))
    if cut is None or cut >= screen.height - 1:
        return screen
    band = a[cut, int(screen.width * 0.04):int(screen.width * 0.96)]
    fill = tuple(int(v) for v in np.median(band.reshape(-1, 3), axis=0))
    out = Image.new('RGB', screen.size, fill)
    out.paste(screen.crop((0, 0, screen.width, cut + 1)), (0, 0))
    if _sliced(np.asarray(out).astype(int)):
        raise SystemExit(f'a tablet capture still ends mid-element at {cut}')
    print(f'    bottom cut at {cut} of {screen.height - 1} ({why} row), '
          f'filled {fill}')
    return out


def tablet(screen: Image.Image, outer_h: int) -> Image.Image:
    """A capture inside a tablet bezel: whole, at the capture's own 3:4 aspect."""
    bez = max(int(outer_h * BEZEL), 8)
    inner_h = outer_h - 2 * bez
    inner_w = round(inner_h * screen.width / screen.height)
    outer_w = inner_w + 2 * bez
    radius = int(outer_w * 0.042)
    frame = Image.new('RGBA', (outer_w, outer_h), (0, 0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([0, 0, outer_w - 1, outer_h - 1], radius=radius,
                        fill=FRAME + (255,))
    shot = screen.convert('RGB').resize((inner_w, inner_h), Image.LANCZOS)
    mask = Image.new('L', (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, inner_w - 1, inner_h - 1], radius=max(radius - bez, 6), fill=255)
    frame.paste(shot, (bez, bez), mask)
    d.rounded_rectangle([1, 1, outer_w - 2, outer_h - 2], radius=radius,
                        outline=(255, 255, 255, 34), width=max(outer_w // 320, 2))
    # front camera on the top bezel, so the frame reads as a tablet and not as
    # a phone stretched to 3:4
    r = max(int(bez * 0.16), 3)
    d.ellipse([outer_w / 2 - r, bez / 2 - r, outer_w / 2 + r, bez / 2 + r],
              fill=(96, 92, 88, 255))
    return frame


def render_lang(app_root, config, lang, loc, palette, nums, frames):
    W, H = 2064, 2752
    u = W / 1320.0
    top, bottom, pill_col, accent, text_col = palette
    img = K.decorate(K.vertical(W, H, top, bottom), accent, 3)
    d = ImageDraw.Draw(img)
    max_w = W * 0.88
    blocks = [_block(d, lang, f, max_w, nums) for f in frames]
    for b in blocks:
        b['pill_fill'] = pill_col
        b['pill_ink'] = top
        b['accent'] = accent
        b['ink'] = text_col
    block_end = max(TOP + b['h'] for b in blocks)
    device_top = max(int(block_end + int(34 * u)), int(H * TOP_FLOOR))
    device_h = min(int(H * TABLET_FRAC), int(H - device_top - H * BOTTOM_MARGIN))

    out = []
    for i, (frame, b) in enumerate(zip(frames, blocks), start=1):
        page = K.decorate(K.vertical(W, H, top, bottom), accent, 3)
        _draw_block(page, lang, b, W / 2, TOP)
        shot = clean_bottom(Image.open(config['tablet_captures'].format(
            root=app_root, capture=frame['capture'], locale=loc)).convert('RGB'))
        tab = tablet(shot, device_h)
        K.paste_shadow(page, tab, int((W - tab.width) / 2), device_top,
                       blur=int(40 * u), dy=int(20 * u))
        path = os.path.join(app_root, 'fastlane', 'screenshots', loc, 'ipad13',
                            f'{i:02d}.png')
        os.makedirs(os.path.dirname(path), exist_ok=True)
        page.convert('RGB').save(path, 'PNG', compress_level=3)
        print(f'  {os.path.relpath(path, app_root)}  {page.width}x{page.height} '
              f'(device {tab.width}x{tab.height} at y={device_top})')
        out.append(path)
    return out


def run(app_root, config):
    palette = P.store_palette(app_root, tuple(config['palette']))
    K.FONTS = os.path.join(app_root, 'assets', 'fonts')
    K.FONT_LAYOUT = (config.get('template') or {}).get('fonts', 'flat')
    K.DISPLAY = (config.get('template') or {}).get('display', 'noto')
    K.LEAD = (config.get('template') or {}).get('lead', {'en': 1.16, 'ar': 1.33})
    nums = C.load(app_root)
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        frames = (config.get('ipad_frames') or {}).get(lang) or config['frames'][lang]
        # the kit's phone-template pass writes ten frames into this folder
        # first; the tablet set has its own length, so clear it or a stale
        # phone-shaped plate stays behind as the last frame
        folder = os.path.join(app_root, 'fastlane', 'screenshots', loc, 'ipad13')
        if os.path.isdir(folder):
            for name in os.listdir(folder):
                if name.endswith('.png'):
                    os.remove(os.path.join(folder, name))
        print(f'{loc} ipad 2064x2752:')
        render_lang(app_root, config, lang, loc, palette, nums, frames)
