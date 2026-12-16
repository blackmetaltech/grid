#!/usr/bin/env python3
"""Builds every GRID icon from one motif. Run: python3 godot/icons/build.py
Needs cairosvg and Pillow (pip install cairosvg pillow). See README.md here."""
import io, os, sys
import cairosvg
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
AMBER = "#f2b705"   # the game's accent in the launcher catalogue

DEFS = f'''<defs>
  <radialGradient id="bg" cx="50%" cy="38%" r="75%">
    <stop offset="0" stop-color="#1d2128"/><stop offset="0.6" stop-color="#0c0e12"/><stop offset="1" stop-color="#040506"/>
  </radialGradient>
  <radialGradient id="dusk" cx="50%" cy="100%" r="62%">
    <stop offset="0" stop-color="{AMBER}" stop-opacity="0.34"/><stop offset="1" stop-color="{AMBER}" stop-opacity="0"/>
  </radialGradient>
  <linearGradient id="steel" gradientUnits="userSpaceOnUse" x1="0" y1="70" x2="0" y2="446">
    <stop offset="0" stop-color="#fbf7ee"/><stop offset="0.5" stop-color="#d3d4d4"/><stop offset="1" stop-color="#868d96"/>
  </linearGradient>
  <linearGradient id="rim" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#5a606a"/><stop offset="0.5" stop-color="#1c1f24"/><stop offset="1" stop-color="#33373e"/>
  </linearGradient>
  <radialGradient id="halo" cx="50%" cy="50%" r="50%">
    <stop offset="0" stop-color="{AMBER}" stop-opacity="0.55"/><stop offset="1" stop-color="{AMBER}" stop-opacity="0"/>
  </radialGradient>
  <radialGradient id="lamp" cx="50%" cy="40%" r="60%">
    <stop offset="0" stop-color="#fff3c2"/><stop offset="0.55" stop-color="{AMBER}"/><stop offset="1" stop-color="#c98a00"/>
  </radialGradient>
</defs>'''

# Insulator tips, where the conductors hang: upper arm, lower arm.
TIPS = [(148, 210), (364, 210), (96, 296), (416, 296)]

def tower(stroke):
    """The pylon in a 512 box. One path set, so the monochrome layer is the same shape."""
    s = f'stroke="{stroke}" fill="none" stroke-linecap="round" stroke-linejoin="round"'
    return f'''<g {s}>
  <path d="M256 70 L224 176 L172 446 M256 70 L288 176 L340 446" stroke-width="29"/>
  <path d="M148 176 H364 M96 262 H416" stroke-width="27"/>
  <path d="M148 176 L256 122 L364 176 M96 262 L210 214 M416 262 L302 214" stroke-width="14"/>
  <path d="M207 262 L326 372 M305 262 L186 372 M186 372 H326" stroke-width="15"/>
  <path d="M148 176 V196 M364 176 V196 M96 262 V282 M416 262 V282" stroke-width="12"/>
</g>'''

def lamps(mono=False):
    out = []
    for x, y in TIPS:
        if mono:
            out.append(f'<circle cx="{x}" cy="{y}" r="22" fill="#fff"/>')
        else:
            out.append(f'<circle cx="{x}" cy="{y}" r="52" fill="url(#halo)"/><circle cx="{x}" cy="{y}" r="22" fill="url(#lamp)"/>')
    return "\n".join(out)

def wires(opacity=0.9, colour=AMBER):
    """Conductors sag away to both sides; they may be cropped by any mask."""
    s = f'stroke="{colour}" stroke-opacity="{opacity}" fill="none" stroke-width="8" stroke-linecap="round"'
    return f'''<g {s}>
  <path d="M148 210 Q60 262 -40 232 M364 210 Q452 262 552 232"/>
  <path d="M96 296 Q30 340 -40 326 M416 296 Q482 340 552 326"/>
</g>'''

def motif(mono=False):
    if mono:
        return tower("#fff") + lamps(True)
    return wires() + tower("url(#steel)") + lamps()

def svg(body, size=512):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 512 512">\n{body}\n</svg>\n'

def master():
    # Desktop, store and project icon: a rounded tile with a thin steel rim.
    return svg(f'''{DEFS}
<rect x="8" y="8" width="496" height="496" rx="112" fill="url(#rim)"/>
<clipPath id="tile"><rect x="16" y="16" width="480" height="480" rx="104"/></clipPath>
<g clip-path="url(#tile)">
  <rect width="512" height="512" fill="url(#bg)"/>
  <rect width="512" height="512" fill="url(#dusk)"/>
  <g transform="translate(256 258) scale(0.97) translate(-256 -258)">{motif()}</g>
</g>''')

# Android adaptive layers are 108 dp, of which a 66 dp circle is always shown: 0.61 of the side.
SAFE = 0.70   # scale that puts the tower and its lamps inside that circle
def adaptive_fg(mono=False):
    return svg(f'''{DEFS}
<g transform="translate(256 256) scale({SAFE}) translate(-256 -258)">{motif(mono)}</g>''')

def adaptive_bg():
    return svg(f'''{DEFS}
<rect width="512" height="512" fill="url(#bg)"/>
<rect width="512" height="512" fill="url(#dusk)"/>''')

def legacy():
    # Android's pre-8 launcher icon: the tile itself, no rim.
    return master()

def png(text, size, name):
    data = cairosvg.svg2png(bytestring=text.encode(), output_width=size, output_height=size)
    path = os.path.join(HERE, name)
    open(path, "wb").write(data)
    return Image.open(io.BytesIO(data)).convert("RGBA")

def main():
    m = master()
    open(os.path.join(HERE, "icon.svg"), "w").write(m)
    open(os.path.join(HERE, "..", "icon.svg"), "w").write(m)   # res://icon.svg, the project and macOS icon
    for n, t in (("adaptive_foreground.svg", adaptive_fg()), ("adaptive_background.svg", adaptive_bg()),
                 ("adaptive_monochrome.svg", adaptive_fg(True))):
        open(os.path.join(HERE, n), "w").write(t)
    big = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=m.encode(), output_width=1024, output_height=1024))).convert("RGBA")
    for s in (512, 256, 192, 128, 96, 48):
        png(m, s, f"icon_{s}.png")
    png(legacy(), 192, "android_main_192.png")
    png(adaptive_fg(), 432, "android_adaptive_foreground_432.png")
    png(adaptive_bg(), 432, "android_adaptive_background_432.png")
    png(adaptive_fg(True), 432, "android_adaptive_monochrome_432.png")
    big.save(os.path.join(HERE, "icon.ico"), sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
    big.save(os.path.join(HERE, "icon.icns"))

if __name__ == "__main__":
    main()
