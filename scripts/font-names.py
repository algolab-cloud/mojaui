#!/usr/bin/env python3
"""Small font files for the theme builder's lists of fonts.

Each holds only the letters of its own font's name and "Aa", in the normal weight, so a list
can show every name in its own font for about 2 KB each. Reads the fonts in
docs/priv/static/fonts and the names in lib/moja_ui/theme/catalog.ex; writes
docs/priv/static/fonts/names/*.woff2 and docs/assets/css/font-names.css.

Run after a font is added or renewed:  python3 scripts/font-names.py
Needs fonttools and brotli (pip install fonttools brotli).
"""
import re
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "docs/priv/static/fonts"
OUT = FONTS / "names"
CSS = ROOT / "docs/assets/css/font-names.css"

catalog = (ROOT / "lib/moja_ui/theme/catalog.ex").read_text()
fonts = re.findall(r'\{"([a-z0-9-]+)", "([^"]+)", "(?:sans|serif|mono)", "[\d ]+", "[\d.]+"\}', catalog)
OUT.mkdir(exist_ok=True)
rules = []

for number, (id, name) in enumerate(fonts, 1):
    font = TTFont(FONTS / f"{id}-latin.woff2")
    low = next(a.minValue for a in font["fvar"].axes if a.axisTag == "wght")
    font = instancer.instantiateVariableFont(font, {a.axisTag: max(400, low) if a.axisTag == "wght" else None for a in font["fvar"].axes})
    options = subset.Options(flavor="woff2", layout_features=["kern"], hinting=False, notdef_outline=True)
    # The licence keeps some names for the whole font, so a part of it goes by a number. The
    # copyright and the licence stay inside.
    for record in list(font["name"].names):
        if record.nameID in (1, 3, 4, 6, 16, 25):
            record.string = f"Sample{number}"
        elif record.nameID not in (0, 2, 5, 13, 14):
            font["name"].names.remove(record)
    options.name_IDs = ["*"]
    cut = subset.Subsetter(options)
    cut.populate(text=name + " Aa")
    cut.subset(font)
    subset.save_font(font, OUT / f"{id}.woff2", options)
    rules.append(
        f'@font-face {{ font-family: "sample-{id}"; font-display: swap; '
        f'src: url("/fonts/names/{id}.woff2") format("woff2"); }}'
    )

CSS.write_text("/* Written by scripts/font-names.py: the names of the theme builder's fonts. */\n" + "\n".join(rules) + "\n")
print(len(fonts), "fonts,", sum(f.stat().st_size for f in OUT.iterdir()), "bytes")
