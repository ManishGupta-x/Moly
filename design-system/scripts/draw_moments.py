"""Draws the moments that had no picture of their own: small bears that are busy with something, a briefcase, and a few things with a face.

    python3 design-system/scripts/draw_moments.py

Writes assets/source/moment-*.svg, and icon-*.svg for two of the gestures, in the lines and colours of moment-needhug.png. The .png next to each is the same drawing,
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
    if kind == "worn":  # shut, with a worried brow
        return path(f"M{x-20} {y-2} Q{x} {y+18} {x+20} {y-2}", width=12) + path(f"M{x-17} {y-(20 if side < 0 else 34)} L{x+17} {y-(34 if side < 0 else 20)}", width=10)
    if kind == "glad": return path(f"M{x-20} {y+8} Q{x} {y-18} {x+20} {y+8}", width=12)

def mouth(x, y, kind):
    nose = f'<ellipse cx="{x}" cy="{y}" rx="15" ry="11" fill="#4B2016"/>'
    if kind == "low": return nose + path(f"M{x-22} {y+30} Q{x-11} {y+18} {x} {y+28} Q{x+11} {y+38} {x+22} {y+26}", width=9)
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

def thinking():
    cloud = "M-66 52 C-104 52 -116 6 -84 -8 C-88 -48 -40 -66 -16 -44 C6 -76 62 -64 64 -26 C104 -26 112 38 72 52 Z"
    s = bear("t", 212, 346, WHITE, "glad", size=.96)
    s += '<g transform="translate(352 104) scale(1.22)">' + shaded("cloud", cloud, "#FFFDFB", "#E6E3F8", -5, -9, 11) + "</g>" + heart(350, 104, .92)
    return s + "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#FFFDFB" stroke="{LINE}" stroke-width="{w}"/>' for x, y, r, w in ((290, 196, 15, 11), (262, 216, 8, 9)))

def love():
    s = "".join(path(d, width=62) for d in ARMS) + "".join(path(d, width=37, line="#F9808F") for d in ARMS)
    body = "M256 446 C190 392 74 316 74 208 C74 130 132 92 180 92 C218 92 246 114 256 146 C266 114 294 92 332 92 C380 92 438 130 438 208 C438 316 322 392 256 446 Z"
    s += shaded("love", body, "#FB8795", "#E9667C", -14, -18) + shine(128, 176, 1.05)
    s += eye(188, 232, "glad", -1) + eye(324, 232, "glad", 1) + cheek(142, 272, 6) + cheek(370, 272, -6)
    s += path("M220 262 Q256 324 292 262 Z", "#A8324B", 11) + '<path d="M238 290 Q256 276 274 290 Q256 306 238 290 Z" fill="#FFB3BC"/>'
    return s + heart(64, 72, .62, "#FFB9C4", turn=-14) + heart(450, 66, .74, "#FFB9C4", turn=12)

ARMS = ("M104 300 C66 300 42 268 38 226", "M408 300 C446 300 470 268 474 226")

def eating():
    s = path("M476 60 L330 214", width=27) + path("M476 60 L330 214", width=8, line="#E3A15F") + path("M436 32 L292 204", width=27) + path("M436 32 L292 204", width=8, line="#E3A15F")
    s += shaded("noodles", "M88 270 C84 206 150 168 256 168 C362 168 428 206 424 270 Z", "#FFE29A", "#F3C566", -6, -10)
    s += "".join(path(d, width=8, line="#E0A94A") for d in ("M300 200 C336 196 372 212 388 238", "M286 224 C322 218 350 228 364 246", "M112 246 C118 226 126 218 136 210"))
    s += '<g transform="translate(206 214) rotate(-8)">' + shaded("egg", "M-60 0 C-60 -34 -30 -46 0 -46 C34 -46 62 -32 62 0 C62 30 32 42 0 42 C-32 42 -60 30 -60 0 Z", "#FFFDF8", "#EDE3D6", -4, -6, 11) + '<circle r="22" cx="2" cy="-3" fill="#FFB84D"/><circle r="6" cx="-6" cy="-11" fill="#fff" opacity=".9"/></g>'
    s += shaded("bowl", "M52 262 H460 C460 396 384 462 256 462 C128 462 52 396 52 262 Z", "#A3D3F2", "#74B0DF", -14, -18)
    s += shaded("rim", round_box(38, 244, 436, 44, 22), "#C6E5F9", "#94C8EC", 0, -8)
    s += eye(186, 352, "glad", -1) + eye(326, 352, "glad", 1) + cheek(142, 392, 6) + cheek(370, 392, -6) + path("M234 374 Q256 398 278 374", width=10)
    return s + heart(150, 84, .82) + path("M66 140 C50 120 82 104 66 78", width=15) + path("M232 136 C216 116 248 100 232 74", width=15)

def gym():
    s = bear("g", 256, 206, BROWN, "open", "talk")
    s += path("M104 164 Q256 98 408 164", width=52) + path("M104 164 Q256 98 408 164", width=27, line="#FB8490") + path("M148 146 Q256 106 364 146", width=6, line="#FFD3D8")
    s += path("M40 400 H472", width=40) + path("M40 400 H472", width=16, line="#DDE1EE")
    for side, x in ((0, 88), (1, 424)):
        s += shaded(f"small{side}", round_box((x - 56) if side else (x + 14), 338, 42, 124, 20), "#C9B8F4", "#A995E2", -5, -9)
        s += shaded(f"plate{side}", round_box(x - 28 + (14 if side else -14), 312, 56, 176, 26), "#B7A2F0", "#957FDB", -6, -10)
    drop = "M0 -26 C14 -6 20 4 20 14 A20 20 0 0 1 -20 14 C-20 4 -14 -6 0 -26 Z"
    s += f'<g transform="translate(462 92) rotate(14)">{path(drop, "#A5D8F8", 11)}</g><g transform="translate(46 120) rotate(-14) scale(.8)">{path(drop, "#A5D8F8", 13)}</g>'
    return s + paw("p5", 188, 398, BROWN) + paw("p6", 324, 398, BROWN)

def watching():
    s = bear("w", 256, 186, WHITE, "open", "talk")
    for i, (x, y, r) in enumerate(((172, 322, 34), (338, 322, 34), (226, 304, 36), (288, 302, 36), (256, 332, 34))):
        s += f'<g transform="translate({x} {y})">' + shaded(f"pop{i}", f"M-{r} 0 A{r} {r} 0 1 1 {r} 0 A{r} {r} 0 1 1 -{r} 0 Z", "#FFF3C9", "#F6D98C", -5, -7, 11) + f'<path d="M-10 -8 Q0 2 11 -9" fill="none" stroke="#E5B85E" stroke-width="7" stroke-linecap="round"/></g>'
    cup = "M126 338 H386 L360 466 Q357 482 340 482 H172 Q155 482 152 466 Z"
    s += f'<clipPath id="cup"><path d="{cup}"/></clipPath><g clip-path="url(#cup)"><rect x="100" y="330" width="312" height="160" fill="#FFFDFB"/>'
    s += "".join(f'<path d="M{a} 330 H{a+44} L{b+36} 490 H{b} Z" fill="#FB8490"/>' for a, b in ((126, 152), (218, 222), (308, 292))) + '<path d="M100 466 H412 V490 H100 Z" fill="#5A2A1D" opacity=".12"/></g>' + path(cup)
    return s + paw("p7", 130, 414, WHITE, -70) + paw("p8", 382, 414, WHITE, 70)

def unwell():
    s = bear("u", 256, 252, BROWN, "worn", "low")
    s += '<g opacity=".55">' + cheek(148, 300, 6, 1.25) + cheek(364, 300, -6, 1.25) + "</g>"
    s += shaded("ice", "M150 126 C120 60 186 44 226 52 C232 30 280 30 286 52 C330 44 392 62 362 126 C340 152 172 152 150 126 Z", "#BDE3FA", "#8CC4EC", -8, -12)
    s += path("M222 56 Q256 74 290 56", width=11) + shine(190, 104, .62)
    wrap = "M34 486 C28 398 84 352 140 372 C190 408 322 408 372 372 C428 352 484 398 478 486 Z"
    stick = '<g transform="translate(288 322) rotate(-16)">' + shaded("stick", round_box(-8, -15, 142, 30, 15), "#FFFFFF", "#E2E2EA", 0, -5, 11) + '<path d="M26 0 H88" stroke="#FB6B7B" stroke-width="9" stroke-linecap="round"/><circle cx="112" cy="0" r="5" fill="#FB6B7B"/></g>'
    return s + stick + shaded("wrap", wrap, "#FFC0CC", "#F2A0B2", -10, -14) + path("M256 402 C246 430 248 456 256 484", width=11) + heart(156, 440, .42, width=0, glow=False, fill="#FB8490") + heart(366, 440, .42, width=0, glow=False, fill="#FB8490")

def travelling():
    """A small aeroplane that is glad to fly, above a cloud."""
    cloud = "M-66 52 C-104 52 -116 6 -84 -8 C-88 -48 -40 -66 -16 -44 C6 -76 62 -64 64 -26 C104 -26 112 38 72 52 Z"
    s = '<g transform="translate(60 12) scale(.87) rotate(-13 256 256)">'
    s += path("M4 214 H-26", width=15) + path("M14 296 H-32", width=15)
    s += shaded("far", "M214 186 L186 88 Q182 68 204 68 H232 Q246 68 254 80 L334 186 Z", "#8CC4EC", "#6FA9DA", -6, -8)
    s += shaded("fin", "M52 262 L34 118 Q32 96 54 96 H84 Q102 96 110 112 L182 226 Z", "#FB8795", "#E9667C", -8, -8)
    s += shaded("hull", "M44 262 C44 208 140 168 284 168 C420 168 492 214 492 268 C492 330 414 366 284 366 C134 366 44 326 44 262 Z", "#FFFDFB", "#DCE3F6", -8, -26)
    for x in (116, 180): s += shaded(f"pane{x}", f"M{x-23} 250 A23 23 0 1 1 {x+23} 250 A23 23 0 1 1 {x-23} 250 Z", "#BDE3FA", "#8CC4EC", -5, -6, 11)
    s += eye(322, 254, "glad", -1) + eye(436, 254, "glad", 1) + cheek(286, 298, 6, .9) + cheek(462, 296, -6, .8) + path("M352 278 Q379 316 406 278 Z", "#F9777F", 10)
    s += shaded("near", "M150 318 L84 452 Q76 474 100 474 H138 Q154 474 166 460 L296 330 Q250 306 150 318 Z", "#BDE3FA", "#8CC4EC", -10, -10) + "</g>"
    s += '<g transform="translate(412 424) scale(.88)">' + shaded("cloud", cloud, "#FFFDFB", "#E6E3F8", -5, -9, 12) + "</g>"
    return s + heart(446, 76, .62, turn=12)

def gaming():
    """A controller whose two sticks are its eyes. Its buttons are plain dots: the signs on real ones belong to their makers."""
    s = '<g transform="translate(10 34) scale(.96)">'
    for x in (92, 316): s += shaded(f"key{x}", round_box(x, 88, 104, 76, 30), "#8C86B8", "#6A6496", -4, -8)
    body = "M156 124 C104 124 78 146 64 194 L24 338 C8 398 30 436 70 436 C104 436 124 412 144 382 C158 360 174 352 198 352 H314 C338 352 354 360 368 382 C388 412 408 436 442 436 C482 436 504 398 488 338 L448 194 C434 146 408 124 356 124 Z"
    s += shaded("pad", body, "#FFFDFB", "#DCDDF2", -10, -18)
    s += shaded("touch", "M186 124 H326 L314 196 Q310 214 292 214 H220 Q202 214 198 196 Z", "#BDE3FA", "#8CC4EC", -5, -8, 12)
    s += path("M126 176 V228 M100 202 H152", width=34) + path("M126 176 V228 M100 202 H152", width=13, line="#8C86B8")
    for x, y, c in ((386, 170, "#7FD3A0"), (418, 202, "#FB8490"), (386, 234, "#7DB0F0"), (354, 202, "#FFD466")):
        s += f'<circle cx="{x}" cy="{y}" r="15" fill="{c}" stroke="{LINE}" stroke-width="9"/>'
    for x in (190, 322):
        s += shaded(f"stick{x}", f"M{x-42} 290 A42 42 0 1 1 {x+42} 290 A42 42 0 1 1 {x-42} 290 Z", "#5E567F", "#453E63", -5, -8)
        s += f'<circle cx="{x-12}" cy="275" r="13" fill="#fff"/><circle cx="{x+13}" cy="306" r="6.5" fill="#fff"/>'
    s += cheek(116, 318, 6) + cheek(396, 318, -6) + path("M232 292 Q256 326 280 292 Z", "#F9777F", 10) + shine(70, 330, .7, 16)
    return s + "</g>" + star(450, 66, .78) + heart(66, 84, .62, turn=-12)

def kiss():
    """A bear that winks and blows a kiss."""
    s = bear("k", 214, 290, WHITE, "open", size=1.06)
    # The right eye winks, and the mouth is small and round.
    s += f'<g transform="translate(214 290) scale(1.06)"><ellipse cx="66" cy="8" rx="24" ry="26" fill="{WHITE["fill"]}"/>' + path("M44 14 Q66 -10 88 14", width=12)
    s += f'<rect x="-34" y="38" width="68" height="36" fill="{WHITE["fill"]}"/>' + path("M-4 46 C14 42 14 58 -2 58 C14 58 14 76 -4 72", width=10) + "</g>"
    return s + heart(424, 176, 1.1, turn=10) + heart(452, 66, .66, "#FFB9C4", turn=-12) + heart(352, 92, .46, "#FFB9C4", turn=6) + paw("p9", 330, 424, WHITE, 24)

def misstoo():
    """Two hearts that lean on each other."""
    def one(name, x, y, size, turn, fill, shade, face):
        d = "M0 150 C-52 104 -150 40 -150 -44 C-150 -108 -102 -138 -64 -138 C-32 -138 -10 -120 0 -94 C10 -120 32 -138 64 -138 C102 -138 150 -108 150 -44 C150 40 52 104 0 150 Z"
        return (f'<g transform="translate({x} {y}) rotate({turn}) scale({size})">' + shaded(name, d, fill, shade, -10, -14, 13 / size) + shine(-104, -62, .9)
                + f'<g transform="translate({face} 0)">' + eye(-50, -26, "glad", -1) + eye(50, -26, "glad", 1) + cheek(-88, 10, 6) + cheek(88, 10, -6) + path("M-22 6 Q0 32 22 6", width=11) + "</g></g>")
    return one("h1", 172, 256, 1.04, -9, "#FB8795", "#E9667C", -14) + one("h2", 384, 334, .78, 11, "#FFB9C6", "#F595A8", 0) + heart(350, 92, .6, "#FB8490", turn=8)

GESTURES = dict(kiss=kiss, misstoo=misstoo)
ALL = dict(thinking=thinking, love=love, eating=eating, gym=gym, watching=watching, unwell=unwell, travelling=travelling, gaming=gaming, busy=busy, meeting=meeting, studying=studying, focusing=focusing, onway=onway, awake=awake) | {"break": rest}
if __name__ == "__main__":
    source = pathlib.Path(__file__).parents[2] / "assets/source"
    for name, draw in [(f"moment-{n}", d) for n, d in ALL.items()] + [(f"icon-{n}", d) for n, d in GESTURES.items()]:
        (source / f"{name}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{draw()}</svg>\n')
