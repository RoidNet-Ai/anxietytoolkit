#!/usr/bin/env python3
"""Store art for Anxiety Toolkit.

The kit that draws this lives in RoidNet-Ai/roidnet-workflows under store-sheet:
the template, the sizes, the per-store frame limits and the four gates are shared
so that a new app inherits them instead of copying them. This repo supplies only
its own palette names, its copy and its captures, in store/sheet_config.py.

    STORE_SHEET_PATH=/path/to/roidnet-workflows/store-sheet \
        python3 store/make_art.py

Two of this app's sets are drawn here rather than by the kit, and both overwrite
what the kit writes in the same run:

  store/ipad_art.py    the iPad 13in set, from the tablet captures the capture
                       test writes, because the kit's default template has no
                       tablet path and puts a phone in the middle of the 3:4
                       canvas
  store/header_art.py  the Apple header, because the kit draws its brand chips
                       white on this app's paper ground
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sys.path.insert(0, os.environ.get(
    'STORE_SHEET_PATH',
    os.path.join(ROOT, '..', 'roidnet-workflows', 'store-sheet')))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sheet import render  # noqa: E402
from sheet_config import CONFIG  # noqa: E402

import header_art  # noqa: E402
import ipad_art  # noqa: E402

if __name__ == '__main__':
    render.run(ROOT, CONFIG)
    print('ipad set:')
    ipad_art.run(ROOT, CONFIG)
    print('header:')
    header_art.run(ROOT, CONFIG)
