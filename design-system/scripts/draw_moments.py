"""Draws the moments that had no picture of their own: small bears that are busy with something, a briefcase, and a few things with a face.

    python3 design-system/scripts/draw_moments.py

Writes assets/source/moment-*.svg, in the lines and colours of moment-needhug.png. The .png next to each is the same drawing,
512 pixels wide, saved by a browser. build_art.py makes the pictures for the apps from those.
"""
import pathlib
LINE = "#5A2A1D"
WHITE = dict(fill="#FCF1E3", shade="#EBD8C4", ear="#FBAFA6", muzzle=None)
BROWN = dict(fill="#EBAE72", shade="#D29160", ear="#C98A5D", muzzle="#FCF1E3")

def path(d, fill="none", width=13, line=LINE, more=""):
    return f'<path d="{d}" fill="{fill}" stroke="{line}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round" {more}/>'

def shaded(name, d, fill, shade, dx=-16, dy=-20, width=13):
    """A shape that is darker where the light doesn't reach, below and to the right."""
    return (f'<clipPath id="{name}"><path d="{d}"/></clipPath><path d="{d}" fill="{shade}"/>'
            f'<g clip-path="url(#{name})"><path d="{d}" fill="{fill}" transform="translate({dx} {dy})"/></g>' + path(d, width=width))

def shine(x, y, size=1.0, turn=38):
    return (f'<g transform="translate({x} {y}) rotate({turn}) scale({size})" fill="#fff" opacity=".95">'
            '<rect x="-8" y="-22" width="16" height="40" rx="8"/><circle cx="1" cy="-38" r="7.5"/></g>')

def heart(x, y, size, fill="#FB8490", width=11, turn=0, glow=True):
    d = "M0 34 C-14 22 -42 4 -42 -18 C-42 -36 -28 -44 -17 -44 C-8 -44 -2 -38 0 -31 C2 -38 8 -44 17 -44 C28 -44 42 -36 42 -18 C42 4 14 22 0 34 Z"
    s = f'<g transform="translate({x} {y}) rotate({turn}) scale({size})">' + path(d, fill, width / size)
    if glow: s += '<rect x="-29" y="-32" width="12" height="20" rx="6" fill="#fff" transform="rotate(38 -23 -22)"/>'
    return s + "</g>"

def star(x, y, size, fill="#FCDC7C"):
    d = "M0 -40 C6 -18 18 -6 40 0 C18 6 6 18 0 40 C-6 18 -18 6 -40 0 C-18 -6 -6 -18 0 -40 Z"
    return f'<g transform="translate({x} {y}) rotate(8) scale({size})">' + path(d, fill, 11 / size) + "</g>"

def cheek(x, y, turn=0, size=1.0):
    return (f'<g transform="translate({x} {y}) rotate({turn}) scale({size})"><ellipse rx="29" ry="21" fill="#FF9F95" opacity=".85"/>'
            '<g stroke="#F1736D" stroke-width="6.5" stroke-linecap="round"><path d="M-7 -8 L-12 8"/><path d="M9 -8 L4 8"/></g></g>')

def eye(x, y, kind, side):
    if kind == "open": return f'<ellipse cx="{x}" cy="{y}" rx="17" ry="20" fill="#4B2016"/><circle cx="{x-5}" cy="{y-8}" r="7" fill="#fff"/><circle cx="{x+6}" cy="{y+8}" r="3.6" fill="#fff"/>'
    if kind == "shut": return path(f"M{x-21} {y-4} Q{x} {y+20} {x+21} {y-4}", width=12)
    if kind == "glad": return path(f"M{x-20} {y+8} Q{x} {y-18} {x+20} {y+8}", width=12)

def mouth(x, y, kind):
    nose = f'<ellipse cx="{x}" cy="{y}" rx="15" ry="11" fill="#4B2016"/>'
    if kind == "talk":
        d = f"M{x-22} {y+19} Q{x-11} {y+30} {x} {y+17} Q{x+11} {y+30} {x+22} {y+19} Q{x+22} {y+55} {x} {y+55} Q{x-22} {y+55} {x-22} {y+19} Z"
        return nose + path(d, "#FF9A9B", 9)
    return nose + path(f"M{x-22} {y+19} Q{x-11} {y+31} {x} {y+17} Q{x+11} {y+31} {x+22} {y+19}", width=9)

def bear(name, x, y, look, eyes="open", says="smile", size=1.0, gap=66, lift=0, nose=62):
    """The head, its middle at x, y. It is 330 wide and 270 high at size 1."""
    s = f'<g transform="translate({x} {y}) scale({size})">'
    for side in (-1, 1):
        s += f'<g transform="translate({side*(112 - lift/8)} {-102 - lift})">' + shaded(f"{name}e{side+1}", "M-54 0 A54 54 0 1 1 54 0 A54 54 0 1 1 -54 0 Z", look["fill"], look["shade"], -6, -8) + f'<ellipse cx="{-side*3}" cy="5" rx="28" ry="27" fill="{look["ear"]}"/></g>'
    d = "M0 -128 C98 -128 162 -78 162 6 C162 88 96 128 0 128 C-96 128 -162 88 -162 6 C-162 -78 -98 -128 0 -128 Z"
    s += shaded(f"{name}h", d, look["fill"], look["shade"])
    if look["muzzle"]: s += f'<ellipse cx="0" cy="50" rx="{nose}" ry="{nose*.8}" fill="{look["muzzle"]}"/>'
    s += eye(-gap, 8, eyes, -1) + eye(gap, 8, eyes, 1) + cheek(-108, 48, 6) + cheek(108, 48, -6) + mouth(0, 30, says)
    return s + "</g>"

def paw(name, x, y, look, turn=0):
    return f'<g transform="translate({x} {y}) rotate({turn})">' + shaded(name, "M-36 0 A36 33 0 1 1 36 0 A36 33 0 1 1 -36 0 Z", look["fill"], look["shade"], -5, -7) + "</g>"

def lines(x, y, turn=0, size=1.0):
    return f'<g transform="translate({x} {y}) rotate({turn}) scale({size})">' + path("M-20 0 L-26 -34", width=15) + path("M16 10 L40 -16", width=15) + "</g>"

def round_box(x, y, w, h, r):
    return f"M{x+r} {y} H{x+w-r} Q{x+w} {y} {x+w} {y+r} V{y+h-r} Q{x+w} {y+h} {x+w-r} {y+h} H{x+r} Q{x} {y+h} {x} {y+h-r} V{y+r} Q{x} {y} {x+r} {y} Z"

def busy():
    """A briefcase, after the owner's picture."""
    grip = "M176 150 V118 Q176 78 216 78 H296 Q336 78 336 118 V150"
    s = path(grip, width=50) + path(grip, width=24, line="#B05F43")
    s += shaded("case", round_box(40, 138, 432, 318, 52), "#B96347", "#95472F", -14, -18)
    s += shaded("flap", "M40 190 Q40 138 92 138 H420 Q472 138 472 190 V244 C472 292 400 314 256 314 C112 314 40 292 40 244 Z", "#CC7657", "#AE5B40", -6, -14)
    s += shaded("clasp", round_box(210, 262, 92, 96, 22), "#FFD466", "#F3B03E", -6, -9, 12) + heart(256, 316, .42, width=0, glow=False)
    return s + shine(100, 200, .9)

def headset(name, colour, shade, mic):
    band = "M80 262 C80 190 150 156 256 156 C362 156 432 190 432 262"
    s = path(band, width=50) + path(band, width=25, line=colour)
    cups = ""
    for side, x in ((0, 70), (1, 442)):
        cups += shaded(f"{name}{side}", round_box(x - 37, 226, 74, 124, 36), colour, shade, -7, -10)
        cups += f'<rect x="{x-20}" y="246" width="12" height="32" rx="6" fill="#fff" opacity=".9"/>'
    if mic:
        cups += path("M442 350 C440 420 392 440 330 432", width=32) + path("M442 352 C440 418 392 438 334 431", width=10, line=colour)
        cups += shaded(f"{name}m", round_box(270, 408, 74, 46, 23), "#8C5A78", "#6E3F5C", 0, -8, 12)
    return s, cups

def meeting():
    band, cups = headset("m", "#A5CFF7", "#7DB0E6", True)
    return ('<g transform="translate(-14 38) scale(.97)">' + bear("m", 256, 292, BROWN, "open", "talk", lift=36) + band + cups + "</g>"
            + '<g transform="translate(424 88)">' + shaded("say", "M-74 -8 C-74 -50 -40 -70 2 -70 C46 -70 76 -46 76 -8 C76 30 46 52 2 52 C-8 52 -18 51 -26 48 L-54 70 L-52 34 C-66 24 -74 10 -74 -8 Z", "#FFFDFB", "#F1E1DC", -4, -9)
            + "".join(f'<circle cx="{x}" cy="-8" r="10.5" fill="#FB8490"/>' for x in (-32, 1, 34)) + "</g>")

def studying():
    s = bear("s", 256, 178, BROWN, "open", gap=72, nose=46)
    for x in (184, 328): s += f'<circle cx="{x}" cy="186" r="45" fill="#fff" fill-opacity=".12" stroke="{LINE}" stroke-width="11"/>'
    s += path("M229 180 Q256 164 283 180", width=11)
    pages = "M256 330 C214 296 130 288 62 304 V446 C130 432 214 440 256 474 C298 440 382 432 450 446 V304 C382 288 298 296 256 330 Z"
    s += path(pages, "#FFFBF3", 13)
    left = "M256 352 C212 318 122 310 40 326 V468 C122 452 212 460 256 492 Z"; right = "M256 352 C300 318 390 310 472 326 V468 C390 452 300 460 256 492 Z"
    s += shaded("bl", left, "#A9E0B4", "#82C594", -10, -14) + shaded("br", right, "#A9E0B4", "#82C594", -10, -14)
    return s + heart(366, 396, .7, turn=6) + shine(128, 408, .75) + paw("p3", 66, 398, BROWN, -80) + paw("p4", 446, 398, BROWN, 80)

def focusing():
    band, cups = headset("f", "#FBA3B6", "#EE7F98", False)
    note = path("M-14 30 V-30 L30 -42 V18", width=12) + f'<ellipse cx="-27" cy="32" rx="17" ry="13" fill="#B79CF0" stroke="{LINE}" stroke-width="10"/><ellipse cx="17" cy="20" rx="17" ry="13" fill="#B79CF0" stroke="{LINE}" stroke-width="10"/>'
    return ('<g transform="translate(0 44)">' + bear("f", 256, 292, WHITE, "shut", lift=36) + band + cups + "</g>"
            + f'<g transform="translate(430 74) rotate(8)">{note}</g>' + star(66, 92, 1.0))

def onway():
    s = path("M4 238 H40", width=15) + path("M-14 316 H34", width=15) + path("M8 394 H40", width=15)
    s = '<g transform="translate(22 14) scale(.98)">' + s + '</g><g transform="translate(52 4) rotate(5 256 256) scale(.88)">'
    s += path("M112 214 C96 40 416 40 400 214", width=46) + path("M112 214 C96 40 416 40 400 214", width=20, line="#F7B27C")
    s += shaded("bag", round_box(62, 176, 388, 292, 74), "#FFC98F", "#EDA468", -14, -18)
    s += shaded("flap", "M62 250 Q62 176 136 176 H376 Q450 176 450 250 V262 C450 296 360 318 256 318 C152 318 62 296 62 262 Z", "#FFDBAF", "#F6BF86", -8, -12)
    s += heart(256, 316, 1.0) + shine(118, 232, .85)
    s += eye(170, 372, "glad", -1) + eye(342, 372, "glad", 1) + cheek(122, 412, 6) + cheek(390, 412, -6) + path("M236 398 Q256 420 276 398", width=10)
    return s + "</g>"

def rest():
    s = path("M372 268 C470 236 494 396 366 402", width=62) + path("M372 268 C470 236 494 396 366 402", width=36, line="#FBB3C0")
    s += shaded("cup", "M70 190 H396 V356 C396 430 346 474 280 474 H186 C120 474 70 430 70 356 Z", "#FFC4CF", "#F49DB0", -14, -18)
    s += f'<ellipse cx="233" cy="192" rx="163" ry="44" fill="#FFDCE2" stroke="{LINE}" stroke-width="13"/><ellipse cx="233" cy="196" rx="128" ry="27" fill="#A9694A"/><ellipse cx="205" cy="190" rx="52" ry="9" fill="#C98A67"/>'
    s += eye(160, 322, "glad", -1) + eye(306, 322, "glad", 1) + cheek(118, 364, 6) + cheek(348, 364, -6) + path("M211 344 Q233 368 255 344", width=10) + shine(106, 286, .7)
    return s + heart(233, 80, 1.15) + path("M130 118 C112 98 146 82 130 56", width=15) + path("M336 118 C318 98 352 82 336 56", width=15)

def awake():
    s = '<g transform="translate(15 15) scale(.94)">'
    for i in range(8): s += f'<g transform="translate(256 256) rotate({i*45})">' + shaded(f"r{i}", round_box(-25, -246, 50, 82, 25), "#FFD65C", "#F9B93E", -3, -8) + "</g>"
    s += shaded("sun", "M110 256 A146 146 0 1 1 402 256 A146 146 0 1 1 110 256 Z", "#FFDA66", "#FBBB45")
    return s + shine(168, 186, .95) + eye(200, 250, "glad", -1) + eye(312, 250, "glad", 1) + cheek(168, 296, 6) + cheek(344, 296, -6) + path("M228 284 Q256 326 284 284 Z", "#F9777F", 10) + "</g>"

ALL = dict(busy=busy, meeting=meeting, studying=studying, focusing=focusing, onway=onway, awake=awake) | {"break": rest}
if __name__ == "__main__":
    source = pathlib.Path(__file__).parents[2] / "assets/source"
    for name, draw in ALL.items():
        (source / f"moment-{name}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{draw()}</svg>\n')
