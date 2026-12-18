"""The Apple header: the app's own plum chips, not white on white.

The shared kit's `artkit.header_img` draws the three brand chips in white with
their labels in the ground colour. On this app's paper ground that is cream on
cream: "88 lessons", "Always free" and "EN + AR" are practically invisible in
both languages, which is the first defect the store review rejected.

This module draws the same header, with the same type, the same two phones and
the same positions, and paints the chips the way the app's own keyword pills are
painted: the brand plum behind, the ground colour on the label. Nothing else in
the banner moves.

It is app-local on purpose: the shared kit is used by every app in the batch, and
a change there would repaint other apps' headers in the same commit.
"""
from __future__ import annotations

import os

from PIL import Image, ImageDraw

from sheet import artkit as K
from sheet import counts as C
from sheet import palette as P


def header_img(W, H, palette, lang, title_lines, sub, chips, screens,
               phone_px=700, layout='fixed', margin=110, overlap=-90,
               y1=130, y2=200):
    top, bottom, pill_col, accent, text_col = palette
    img = K.decorate(K.vertical(W, H, top, bottom), accent, 0)
    d = ImageDraw.Draw(img)
    rtl = lang == 'ar'
    tx = W - 250 if rtl else 250
    anchor = 'rm' if rtl else 'lm'
    size = 250
    while size > 90:
        f = K.font(lang, size, 'black')
        if max(K.tw(d, t, f, lang) for t in title_lines) <= 1800:
            break
        size -= 6
    f = K.font(lang, size, 'black')
    y = 300
    for line in title_lines:
        d.text((tx, y), line, font=f, fill=text_col + (255,), anchor=anchor,
               **K._kw(lang))
        y += int(size * 1.18)
    sf = K.font(lang, 70, 'regular')
    d.text((tx, y + 80), sub, font=sf, fill=text_col + (230,), anchor=anchor,
           **K._kw(lang))
    # chips: the brand plum behind, the ground colour on the label, which is
    # how the app paints its own keyword pills
    cy = y + 200
    cf = K.font(lang, 46, 'bold')
    cx = tx
    for chip in chips:
        cwid = K.tw(d, chip, cf, lang) + 56
        x0 = cx - cwid if rtl else cx
        d.rounded_rectangle([x0, cy, x0 + cwid, cy + 86], radius=43,
                            fill=pill_col + (255,))
        d.text((x0 + cwid / 2, cy + 43), chip, font=cf, fill=top + (255,),
               anchor='mm', **K._kw(lang))
        cx = cx - cwid - 22 if rtl else cx + cwid + 22
    p1 = K.phone(screens[1], phone_px).rotate(3, expand=True, resample=Image.BICUBIC)
    p2 = K.phone(screens[2], phone_px).rotate(-3, expand=True, resample=Image.BICUBIC)
    if layout == 'margins':
        if rtl:
            K.paste_shadow(img, p2, margin, y2, blur=34, dy=18)
            K.paste_shadow(img, p1, margin + p2.width - overlap, y1, blur=34, dy=18)
        else:
            x2 = W - margin - p2.width
            K.paste_shadow(img, p2, x2, y2, blur=34, dy=18)
            K.paste_shadow(img, p1, x2 - p1.width + overlap, y1, blur=34, dy=18)
    elif rtl:
        K.paste_shadow(img, p2, 170, 200, blur=34, dy=18)
        K.paste_shadow(img, p1, 750, 130, blur=34, dy=18)
    else:
        K.paste_shadow(img, p2, W - 880, 200, blur=34, dy=18)
        K.paste_shadow(img, p1, W - 1460, 130, blur=34, dy=18)
    return img.convert('RGB')


def run(app_root, config):
    palette = P.store_palette(app_root, tuple(config['palette']))
    K.FONTS = os.path.join(app_root, 'assets', 'fonts')
    K.FONT_LAYOUT = (config.get('template') or {}).get('fonts', 'flat')
    K.DISPLAY = (config.get('template') or {}).get('display', 'noto')
    K.LEAD = (config.get('template') or {}).get('lead', {'en': 1.16, 'ar': 1.33})
    nums = C.load(app_root)
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        brand, tagline, chips = config['brand'][lang]
        chips = [C.fill(c, nums) for c in chips]
        names = config.get('art_shots') or [f['capture']
                                            for f in config['frames'][lang]]
        shots = [Image.open(config['captures'].format(
            root=app_root, capture=name, locale=loc)).convert('RGB')
            for name in names]
        img = header_img(3840, 1646, palette, lang, [brand], tagline, chips,
                         shots, **(config.get('template') or {}).get('header', {}))
        path = os.path.join(app_root, 'fastlane', 'screenshots', loc, 'designed',
                            'header-3840x1646.png')
        img.save(path, 'PNG', compress_level=3)
        print(f'  {os.path.relpath(path, app_root)}  {img.width}x{img.height}')
