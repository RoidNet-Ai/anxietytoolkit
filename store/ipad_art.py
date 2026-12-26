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
    following the capture's own 3:4 aspect. The raw viewport ends wherever the
    scroll left it, so each capture is cut at the lowest row that is the page's
    own paper and the ground it releases is filled in that row's own colour: a
    frame ends in a whole card and paper, never in half a word. A capture with
    no such row is a capture to re-shoot at a state where the page ends in its
    own paper - the program page at the top of its scroll is the case that
    taught us this - and the guard stops the run rather than shipping a slice.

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
EDGE_ROWS = 3       # the rows above the cut that must carry no ink
MIN_BAND = 0.015    # paper that must sit under the last ink, as a share of the
                    # viewport: less than this and a line reads as clipped even
                    # when every glyph is whole

# A frame ends in the page's own paper: the last thing a shopper sees is a whole
# card, then paper, then the device edge. That is what "nothing clipped" means
# at the bottom of a scrolling screen, and it belongs to the set, not to one
# frame, so the check runs on every capture of every run.
#
# There is no exception, and the reason is a frame that shipped under one. The
# program page's two staggered columns run to the bottom edge, so no row in the
# lower viewport is paper across the width; an earlier version named that
# capture here and cut it at the lowest band free of *dark* ink. A plum section
# heading and a pale stage icon are not dark, so the band it chose ran through
# "Stage 3" and the device edge sliced the heading and its icon - the defect the
# store review found on en-US frame 05. The capture was re-shot at the end of
# the list instead, where the page ends in its own paper. A capture that cannot
# end in paper is now a capture to re-shoot, and the guard says so.


def _rows(a):
    """Per row: the share that is the page's own ground, and whether it has ink."""
    h, w, _ = a.shape
    band = a[:, int(w * 0.04):int(w * 0.96)]
    paper = (np.abs(band - a[2, w // 2]).max(axis=2) < GROUND_TOL).mean(axis=1)
    ink = (band.sum(axis=2) < DARK * 3).any(axis=1)
    return paper, ink


def _last_ink(ink, upto):
    """The lowest row that carries ink at or above [upto], or -1."""
    rows = np.where(ink[:upto + 1])[0]
    return int(rows.max()) if len(rows) else -1


def _cut_row(a):
    """Where to cut the capture so the frame ends in the page's own paper.

    The capture is a viewport, so its last row lands wherever the scroll left
    it: inside a sentence, a card, an icon. The cut goes at the lowest row in
    the bottom fifth that is the page's own paper across its width, so the
    frame ends the way a screen ends: a whole card, then ground. A row that is
    merely free of dark ink is not enough: a plum heading and a pale icon are
    ink too, and a cut through them is the sliced heading this rule replaced.
    """
    h = a.shape[0]
    paper, ink = _rows(a)
    floor = int(h * (1 - MAX_CUT))
    need = MIN_BAND * h
    rows = [r for r in range(floor, h)
            if paper[r] >= 0.999 and not ink[r]
            and (h - 1 - _last_ink(ink, r)) >= need]
    return max(rows) if rows else None


def clean_bottom(screen: Image.Image, lang: str, capture: str) -> Image.Image:
    """End the capture in the page's own paper, with no glyph halved.

    The rows below the cut are given back in the cut row's own colour, so the
    screen still ends at the device edge and every frame in a locale keeps one
    device geometry. A capture that cannot end cleanly stops the run rather
    than shipping: that guard is why this defect cannot come back silently.
    """
    a = np.asarray(screen.convert('RGB')).astype(int)
    paper, ink = _rows(a)
    h = a.shape[0]
    if (paper[-1] >= 0.999 and not ink[-1 - EDGE_ROWS:].any()
            and (h - 1 - _last_ink(ink, h - 1)) >= MIN_BAND * h):
        return screen
    cut = _cut_row(a)
    if cut is None:
        raise SystemExit(
            f'{lang} capture {capture}: the bottom edge cuts content and no row '
            f"in the last fifth of the viewport is the page's own paper across "
            f'its width; re-shoot the capture where the page ends in its paper')
    band = a[cut, int(screen.width * 0.04):int(screen.width * 0.96)]
    fill = tuple(int(v) for v in np.median(band.reshape(-1, 3), axis=0))
    out = Image.new('RGB', screen.size, fill)
    out.paste(screen.crop((0, 0, screen.width, cut + 1)), (0, 0))
    # the guard, run on the frame that is about to be written
    paper2, ink2 = _rows(np.asarray(out).astype(int))
    if ink2[cut] or paper2[cut] < 0.999:
        raise SystemExit(
            f'{lang} capture {capture}: the cut at {cut} is not the page paper')
    band = h - 1 - _last_ink(ink2, cut)
    if band < MIN_BAND * h:
        raise SystemExit(
            f'{lang} capture {capture}: only {band} rows of paper under the last '
            f'ink at the cut of {cut}; a line would read as clipped')
    print(f'    bottom cut at {cut} of {screen.height - 1}, filled {fill}')
    return out


MAX_TOP_CUT = 0.20   # never take more than a fifth of the viewport off the top
TOP_RUN = 8          # a paper band has to be a band, not one row between glyphs


HEADER_MAX = 0.15   # an ink block shorter than this share of the viewport is
                   # a page header, not content


def clean_top(screen: Image.Image, lang: str, capture: str,
              mode: str = 'band') -> Image.Image:
    """Start the capture on the page's own paper, not mid-row.

    A capture is a viewport, so its top row lands wherever the scroll left it.
    On this app's program page the list is scrolled under the app bar, so under
    the bar sits the bottom half of a row of cards: the store review read that
    as cut cards at the top of frame 05, in both languages. The app bar goes
    with the crop; a bar over half a row reads worse than no bar, and the
    frame's own headline says what the page is.

    Two cuts, because the two captures differ under the bar:

    ``band``  the crop goes to the last paper band before the list. This is what
              the Arabic capture needs: under its bar there is a half row and
              then a band, and the frame was reviewed and approved at that cut.
    ``block`` the crop goes to the end of the half row itself. The English
              capture's columns are staggered: its half row is followed by a
              card in one column and paper in the other, so there is no band
              across the width to cut on, and the last row of the half row is
              the row that leaves both columns starting at a card's own edge.

    This cut keeps the capture's own height, which is what the Arabic frame was
    reviewed and approved at; the English one is cut by crop_top, which gives
    the rows back so its device matches the rest of its set.
    """
    a = np.asarray(screen.convert('RGB')).astype(int)
    paper, ink = _rows(a)
    h = a.shape[0]

    def band(r):
        while r < h and not (paper[r] >= 0.999 and not ink[r]):
            r += 1
        k = r
        while k < h and paper[k] >= 0.999 and not ink[k]:
            k += 1
        return (k - 1) if k - r >= TOP_RUN else None

    def block(r):
        j = r
        while j < h and (ink[j] or paper[j] < 0.999):
            j += 1
        return j

    i = 0
    while i < h and paper[i] >= 0.999 and not ink[i]:
        i += 1
    cut = band(i)
    if cut is None:
        return screen
    after = block(cut + 1)
    if (after - cut) < h * 0.06:            # a half row, not the list
        if mode == 'block':
            cut = after - 1
        else:
            nxt = band(after)
            if nxt is not None:
                cut = nxt
    if cut > h * MAX_TOP_CUT:
        print(f'    {lang} capture {capture}: the first clean row under the header '
              f'is at {cut}, past the {int(MAX_TOP_CUT * 100)}% this crop allows; '
              f'left as it is')
        return screen
    out = screen.crop((0, cut, screen.width, screen.height))
    paper2, ink2 = _rows(np.asarray(out.convert('RGB')).astype(int))
    if paper2[0] < 0.999 or ink2[0] or not ink2[1:].any():
        print(f'    {lang} capture {capture}: the top cut at {cut} is not a clean '
              f'row over content; left as it is')
        return screen
    print(f'    top cut at {cut} of {screen.height - 1}')
    return out


def crop_top(screen: Image.Image, cut: int) -> Image.Image:
    """Crop the capture at a measured row and give the rows back at the bottom.

    Used where no rule can find the row on its own. The English program capture
    is two staggered columns: the half row under the app bar ends at row 133 in
    one column and its cards begin at 134, while the other column stays on paper
    until 152, so every row in between is paper in one column and card in the
    other and no "a band across the width" rule can pick it. The row was read
    off this capture by measuring, not guessed: rows 113-131 are 95% card, row
    134 is 48% card and 51% paper, and 134 is the top edge of card 50.

    The rows taken off the top are given back under the device in the paper the
    capture already ends in, so the device keeps the size it has in every other
    frame of the set.
    """
    if not 0 < cut < screen.height // 2:
        raise SystemExit(f'top crop {cut} is not inside the capture')
    out = screen.crop((0, cut, screen.width, screen.height))
    tail = np.asarray(out.convert('RGB'))[-1]
    fill = tuple(int(v) for v in np.median(tail, axis=0))
    padded = Image.new('RGB', screen.size, fill)
    padded.paste(out, (0, 0))
    print(f'    top crop at {cut}, {cut} rows of paper added under the device')
    return padded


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
            root=app_root, capture=frame['capture'], locale=loc)).convert('RGB'),
            lang, frame['capture'])
        if frame.get('top_crop_px'):
            shot = crop_top(shot, frame['top_crop_px'])
        elif frame.get('top_crop'):
            shot = clean_top(shot, lang, frame['capture'], frame['top_crop'])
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
