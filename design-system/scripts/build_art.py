"""Turns the finished pictures in assets/source into app assets: characters, scenes, icons and launcher icons.

For every character pose it writes the picture itself plus three grey "tint" layers (skin, hair, outfit) cut from the same
pixels, so any recolouring lines up exactly. The app multiplies a tint layer by the chosen colour.

    python design-system/scripts/build_art.py [--preview out.png]

Needs Pillow, numpy and scipy.
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[2]
SRC, OUT = ROOT / "assets/source", ROOT / "mobile/assets/characters"
SIZE = 640
POSES = {"neutral": "NEUTRAL", "awake": "AWAKE", "sleeping": "SLEEPING", "missing": "MISSING_YOU", "call": "FREE_FOR_CALL", "busy": "BUSY",
         "meeting": "IN_MEETING", "studying": "STUDYING", "focusing": "FOCUSING", "onway": "ON_MY_WAY", "break": "TAKING_BREAK",
         "needhug": "NEED_HUG", "hearthug": "HEART_HUG", "phone": "PHONE"}
FIRST = ("neutral", "awake", "sleeping", "missing", "call", "busy")
MANIFEST = json.loads((ROOT / "contracts/character-manifest.json").read_text(encoding="utf8"))


def hsv(rgb):
    c = rgb.astype(float) / 255
    mx, mn = c.max(2), c.min(2)
    d = np.where(mx == mn, 1, mx - mn)
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    h = np.where(mx == r, (g - b) / d % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    return np.where(mx == mn, 0, h), np.where(mx == 0, 0, (mx - mn) / np.maximum(mx, 1e-6)), mx


def regions(mask, keep):
    """Connected areas of mask for which keep(area, cx, cy) holds. Coordinates are fractions of the canvas."""
    labels, n = nd.label(mask, np.ones((3, 3)))
    if n == 0:
        return mask
    area = nd.sum_labels(mask, labels, range(1, n + 1))
    centre = nd.center_of_mass(mask, labels, range(1, n + 1))
    s = mask.shape[0]
    good = [i + 1 for i in range(n) if keep(area[i], centre[i][1] / s, centre[i][0] / s)]
    return np.isin(labels, good)


def cut(name, base, pose):
    short = name.split("-")[1]
    im = Image.open(SRC / f"{name}.png").convert("RGBA")
    px = np.asarray(im)
    solid = px[..., 3] > 128
    h, s, v = hsv(px[..., :3])
    red = np.minimum(h, 360 - h)  # distance from pure red

    yy, xx = np.mgrid[0:px.shape[0], 0:px.shape[1]] / px.shape[0]

    # Props share colours with clothes and hair, so they are found first and kept out of everything.
    prop = np.zeros_like(solid)
    if pose in ("MISSING_YOU", "HEART_HUG"):
        heart = solid & (red <= 25) & (h > 300) & (s > 0.5) & (v > 0.42)
        if pose == "HEART_HUG":  # cut the cushion loose from the shaded sleeve that touches it
            heart = nd.binary_opening(heart, iterations=14)
        heart = regions(heart, lambda a, x, y: a > 12000)
        prop = nd.binary_dilation(nd.binary_fill_holes(nd.binary_closing(heart, iterations=12)), iterations=3)
    if pose == "SLEEPING":
        pink = solid & ((h >= 325) | (h < 4)) & (s > 0.15) & (v > 0.6)
        prop = regions(pink, lambda a, x, y: a > 20000 or y > 0.6)  # quilt
        ear = (h > 4) & (h < 17) & (s > 0.21) & (yy > 0.4) & (yy < 0.53) & (np.abs(xx - 0.5) < 0.2)
        prop |= solid & (v > 0.6) & (np.abs(xx - 0.5) > 0.165) & ~ear  # pillow and moon
    if pose == "PHONE":
        phone = regions(solid & (h > 318) & (h < 345) & (s > 0.4) & (v > 0.2) & (v < 0.5), lambda a, x, y: a > 1500 and 0.4 < x < 0.6 and y > 0.5)
        prop = nd.binary_dilation(nd.binary_fill_holes(phone), iterations=2)
    free = solid & ~prop

    # The later poses hold cream things (hue 20 and up) right next to skin (hue 8 to 17).
    skin = free & (h >= 4) & (h <= (30 if short in FIRST else 18.5)) & (s > 0.17) & (s < 0.62) & (v > 0.62)
    # Rim light on the hair has the colours of skin (at the top and outside) and jumper (at the sides).
    rim = regions(skin, lambda a, x, y: y < 0.27 or (a < 1000 and abs(x - 0.5) > 0.21))
    if pose == "FOCUSING":  # shaded parts of the headphones, which cover the ears
        rim, phones = rim & (np.abs(xx - 0.5) > 0.21), regions(skin, lambda a, x, y: y < 0.27 or (a < 1300 and abs(x - 0.5) > 0.12))
        skin &= ~phones
    skin = regions(skin & ~rim, lambda a, x, y: a > 250)
    hair = free & (red <= 16) & (s > 0.27) & (v > 0.19) & (v < 0.72) & ~skin
    hair = regions(hair, lambda a, x, y: a > 500)
    hair |= nd.binary_closing(hair, iterations=4) & free & ~skin & (red <= 40)  # highlights inside the hair
    if base == "bun":
        outfit = free & (((h >= 330) & (h <= 356)) | (h < 4)) & (s > 0.18) & (v > 0.6) & ~skin
        rim |= regions(outfit, lambda a, x, y: abs(x - 0.5) > 0.25 and y > 0.3)
        hair |= nd.binary_dilation(rim, iterations=1) & free & ~skin
        outfit &= ~hair
        # The heart on the mug keeps its colour.
        outfit = regions(outfit, lambda a, x, y: a > 300 and y > 0.5 and not (pose == "TAKING_BREAK" and a < 5000 and abs(x - 0.5) < 0.04 and y < 0.7))
    else:
        outfit = free & (h >= 255) & (h <= 335) & (s > 0.12) & (v > 0.18) & (v < 0.37)
        # The outline of the trousers has the colour of the hoodie. It is thin, so it goes when thin things go.
        thick = nd.binary_opening(outfit, iterations=5)
        outfit &= nd.binary_dilation(thick, iterations=7)
        outfit = regions(nd.binary_opening(outfit, iterations=1), lambda a, x, y: a > 400 and y > 0.5)
    return im, px, {"skin": skin, "hairColor": hair, "outfitColor": outfit}, prop


def tint_layer(px, mask, prop, blush=False):
    """Grey shading of one area, scaled so its main fill multiplies to exactly the chosen colour.
    With `blush` it isn't quite grey: where the painting is redder than its main fill, every other colour gets as much redder."""
    lum = (px[..., :3] @ np.array([0.299, 0.587, 0.114])) / 255
    ref = np.percentile(lum[mask], 90)
    # Grow into the outline a little: the soft edge pixels there belong to both. Never into a brighter neighbour.
    grown = mask | (nd.binary_dilation(mask, iterations=2) & (px[..., 3] > 0) & (lum <= ref) & ~prop)
    if blush:  # tiny bright rims around lashes and hair would shine out of dark skin
        rims = regions((px[..., 3] > 0) & ~grown & ~prop & (lum > ref * 0.8), lambda a, x, y: a < 500)
        grown |= rims & nd.binary_dilation(mask, iterations=6)
    grey = np.clip(lum / ref, 0, 1)
    alpha = np.clip(nd.gaussian_filter(grown.astype(float), 0.7), 0, 1) * (px[..., 3] / 255)
    g = (grey * 255).astype(np.uint8)
    shade = np.dstack([g, g, g])
    if blush:
        main = np.median(px[mask & (np.abs(lum - ref) < 0.02)][:, :3], axis=0)
        shade = (np.clip(px[..., :3] / main, 0, 1) * 255).astype(np.uint8)
    return Image.fromarray(np.dstack([shade, (alpha * 255).astype(np.uint8)]), "RGBA")


def recolour(im, layers, choice):
    out = np.asarray(im).astype(float)
    for part, layer in layers.items():
        if choice.get(part) is None:
            continue
        target = np.array([int(choice[part][i:i + 2], 16) for i in (1, 3, 5)], float)
        l = np.asarray(layer).astype(float)
        a = l[..., 3:] / 255
        out[..., :3] = out[..., :3] * (1 - a) + (l[..., :3] / 255 * target) * a
    return Image.fromarray(out.astype(np.uint8), "RGBA")


def process(job):
    base, short, pose = job
    im, px, masks, prop = cut(f"{base}-{short}", base, pose)
    layers = {k: tint_layer(px, m, prop, blush=k == "skin") for k, m in masks.items() if m.any()}
    if len(layers) != 3:
        raise SystemExit(f"{base}-{short}: only found {list(layers)}")
    # Grey made strong, multiplied by a strong colour, is what was seen: the colours in the manifest are strong as well.
    im, layers = strong(im), {k: strong(layer) for k, layer in layers.items()}
    target = OUT / base
    target.mkdir(parents=True, exist_ok=True)
    for suffix, picture in {"": im, **{f"_{k}": l for k, l in layers.items()}}.items():
        picture.resize((SIZE, SIZE), Image.LANCZOS).save(target / f"{pose.lower()}{suffix}.webp", quality=88, method=4)
    return im, layers


# The owner saw the app's colours on a display that made them stronger, and wanted exactly those (D27). Read as P3, turned
# into Generic RGB, and those numbers read by the display once more: two matrices, and the brightness curves between them.
TO_GENERIC = np.array([[1.1929, -0.1908, -0.0023], [-0.0682, 1.1058, -0.0375], [-0.0176, -0.0771, 1.0944]])
TO_SRGB = np.array([[1.2249, -0.2251, 0], [-0.042, 1.0422, 0], [-0.0196, -0.0786, 1.098]])


def strong(picture):
    """The same picture in the strong colours. For the room of Blush, the small drawings, characters with their clothes, and widgets."""
    def light(c):
        return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    px = np.asarray(picture).astype(float) / 255
    numbers = np.clip(light(px[..., :3]) @ TO_GENERIC.T, 0, 1) ** (1 / 1.8)
    c = np.clip(light(numbers) @ TO_SRGB.T, 0, 1)
    px[..., :3] = np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)
    return Image.fromarray((px * 255).round().astype(np.uint8), picture.mode)


def full_range():
    """What a picture says to have its colours read in the full range of an iPhone's screen (Display P3). The app's icon has it."""
    return Image.open(SRC / "app-icon.png").info["icc_profile"]


def vivid(picture, way=0.5):
    """The same numbers in the full range, and from there half of the way to what the owner saw (D60). All of it would cost a room
    its details. People and their clothes go none of the way: skin would turn orange. Save with icc_profile=full_range()."""
    px = np.asarray(picture).astype(float) / 255
    c = px[..., :3]
    light = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    px[..., :3] = c + (np.clip(light @ TO_GENERIC.T, 0, 1) ** (1 / 1.8) - c) * way
    return Image.fromarray((px * 255).round().astype(np.uint8), picture.mode)


def shared_art():
    """Everything that isn't a character pose."""
    images = ROOT / "mobile/assets/images"
    images.mkdir(parents=True, exist_ok=True)
    welcome_couple()
    # Rooms are named after the theme they belong to. The first two pictures came before that rule.
    names = {"room": "blush", "garden-room": "sage", "moonlit-room": "midnight", "star-room": "starglow"}
    for path in [SRC / "room.png", *SRC.glob("*-room.png")]:
        name = names.get(path.stem, path.stem.removesuffix("-room"))
        room = Image.open(path).convert("RGB").resize((1080, 1256), Image.LANCZOS)
        vivid(strong(room) if name == "blush" else room).save(images / f"room_{name}.webp", quality=90 if name == "blush" else 87, icc_profile=full_range())
    for kind, size in (("corner", 160), ("pattern", 512)):
        for path in SRC.glob(f"{kind}-*.png"):
            name = path.stem.split("-")[1].replace("star", "starglow")
            picture = Image.open(path).convert("RGBA" if kind == "corner" else "RGB").resize((size, size), Image.LANCZOS)
            if kind == "pattern":  # becomes part of a character
                strong(picture).save(images / f"{kind}_{name}.webp", quality=90)
            else:
                vivid(picture).save(images / f"{kind}_{name}.webp", quality=90, icc_profile=full_range())
    for path in SRC.glob("icon-*.png"):
        drawing = vivid(strong(Image.open(path).convert("RGBA").resize((160, 160), Image.LANCZOS)))
        drawing.save(images / f"{path.stem.replace('-', '_')}.webp", quality=90, icc_profile=full_range())

    moment_pictures()
    waving_bear()
    widget_scenes()
    launcher_icons()
    res = ROOT / "mobile/android/app/src/main/res"
    (res / "drawable-nodpi").mkdir(exist_ok=True)
    # The two pictures in Android's own list of widgets: nobody in particular, and no words that would need translating.
    designs = {w["id"]: w for w in json.loads((ROOT / "contracts/catalog.json").read_text(encoding="utf8"))["widgets"]}
    for name, design, figure, box in [("wide", "pink_heart", "bun-hearthug", (0, 1600)), ("small", "moonlight", "kit-phone", None)]:
        place = designs[design]
        left, right = box or (place["smallX"], place["smallX"] + 800)
        centre, feet, size = place["figure"]
        picture = Image.open(ROOT / f"mobile/assets/widgets/{design}_back.webp").convert("RGBA").resize((1600, 800), Image.LANCZOS)
        picture.alpha_composite(strong(Image.open(SRC / f"{figure}.png").convert("RGBA").resize((size, size), Image.LANCZOS)),
                                (centre - size // 2, feet - size * 960 // 1024))
        front = ROOT / f"mobile/assets/widgets/{design}_front.webp"
        if front.exists():
            picture.alpha_composite(Image.open(front).convert("RGBA").resize((1600, 800), Image.LANCZOS))
        picture = picture.crop((left, 0, right, 800))
        mask = Image.new("L", picture.size)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, picture.width - 1, 799), 110, fill=255)
        picture.putalpha(mask)
        picture.resize((picture.width * 9 // 20, 360), Image.LANCZOS).save(res / f"drawable-nodpi/widget_{name}.webp", quality=88)


def moment_pictures():
    """What people tap to share a moment, larger than the icons. A moment without a picture of its own shows its icon."""
    for name in ("awake", "sleeping", "busy", "missing", "call", "meeting", "studying", "focusing", "onway", "break", "needhug", "thinking", "love", "eating", "gym",
                 "watching", "unwell", "travelling", "gaming", "none"):
        own = SRC / f"moment-{name}.png"
        picture = Image.open(own if own.exists() else SRC / f"icon-{name}.png").convert("RGBA")
        for size, target in ((192, f"mobile/assets/images/moment_{name}.webp"), (132, f"mobile/ios/MolyWidget/Assets.xcassets/moment_{name}.imageset/moment_{name}.png")):
            vivid(strong(picture.resize((size, size), Image.LANCZOS))).save(ROOT / target, quality=90, icc_profile=full_range())


def waving_bear():
    """Says hi on the widget's button. Wider than high, so it is cut from the square icon."""
    icon = Image.open(SRC / "icon-hi.png").convert("RGBA")
    bear = vivid(strong(icon.crop((0, round(icon.height * 0.19), icon.width, round(icon.height * 0.81))).resize((200, 124), Image.LANCZOS)))
    bear.save(ROOT / "mobile/assets/images/gesture_hi.webp", quality=90, icc_profile=full_range())
    bear.save(ROOT / "mobile/ios/MolyWidget/Assets.xcassets/gesture_hi.imageset/gesture_hi.png", icc_profile=full_range())


def welcome_couple():
    """The first screen's couple on a soft shadow. couple.png is welcome.png without its background."""
    couple = Image.open(SRC / "couple.png").convert("RGBA")
    left = 36  # the long hair on the right would otherwise push the two faces off centre
    wide, high = couple.width + left, couple.height + 40
    shade = Image.new("L", (wide, high))
    ImageDraw.Draw(shade).ellipse((left + 40, high - 150, wide - 60, high - 40), fill=20)
    picture = Image.new("RGBA", (wide, high), "#C9809F")
    picture.putalpha(shade.filter(ImageFilter.GaussianBlur(22)))
    picture.alpha_composite(couple, (left, 0))
    vivid(strong(picture.resize((926, 926 * high // wide), Image.LANCZOS)), way=0).save(ROOT / "mobile/assets/images/couple.webp", quality=90, icc_profile=full_range())


def launcher_icons():
    """The app's own icon, from app-icon.png, and its heart alone, from moly-heart.png. Both are drawn as .svg next to them, with
    numbers for the full range. Android's icons take the same numbers for ordinary colours, which keeps the shine smooth."""
    icon = Image.open(SRC / "app-icon.png").convert("RGB")
    icon.info.clear()  # says that its colours are in the full range, which Android's icons should not
    # Adaptive icons show the middle 72 of 108 units. The border continues the edges, so that the whole picture is in the middle.
    wide = Image.fromarray(np.pad(np.asarray(icon), ((icon.height // 4,) * 2, (icon.width // 4,) * 2, (0, 0)), "edge"))
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        folder = ROOT / f"mobile/android/app/src/main/res/mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        icon.resize((px, px), Image.LANCZOS).save(folder / "ic_launcher.png")
        wide.resize((px * 9 // 4, px * 9 // 4), Image.LANCZOS).save(folder / "ic_launcher_foreground.png")

    icons = ROOT / "mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for entry in json.loads((icons / "Contents.json").read_text())["images"]:
        if "filename" in entry:
            px = round(float(entry["size"].split("x")[0]) * float(entry.get("scale", "1x")[:-1]))
            icon.resize((px, px), Image.LANCZOS).save(icons / entry["filename"], icc_profile=full_range())
    icon.resize((180, 180), Image.LANCZOS).save(ROOT / "mobile/assets/images/app_icon.png", icc_profile=full_range())

    heart = Image.open(SRC / "moly-heart.png").convert("RGBA")
    launch = "mobile/ios/Runner/Assets.xcassets/LaunchHeart.imageset/LaunchHeart"  # 96 points, like the heart on the splash screen
    for target, px in {"mobile/assets/images/icon_moly.webp": 360, "mobile/ios/MolyWidget/Assets.xcassets/widget_neutral.imageset/widget_neutral.png": 252,
                       f"{launch}.png": 96, f"{launch}@2x.png": 192, f"{launch}@3x.png": 288}.items():
        heart.resize((px, px), Image.LANCZOS).save(ROOT / target, quality=92, icc_profile=full_range())


def widget_scenes():
    """The pictures behind and in front of the character, for the app's preview and both home screens."""
    def scene(name):
        return Image.open(SRC / name).convert("RGBA")

    def put(back, name, size, x, bottom):  # a loose decoration, its lowest visible pixel on `bottom`
        decoration = scene(name).resize((size, size), Image.LANCZOS)
        back.alpha_composite(decoration, (x, bottom - decoration.getbbox()[3]))

    pictures = {}
    if (SRC / "pink-heart-scene.png").exists():
        pink, moon = scene("pink-heart-scene.png"), scene("moonlight-scene.png")
        put(pink, "heart-float.png", 110, 772, 210)
        cat = Image.new("RGBA", moon.size)  # in front of the hair, and clear of the words
        put(cat, "pet-sleeping.png", 228, 552, 738)
        pictures |= {"pink_heart_back": pink, "moonlight_back": moon, "moonlight_front": cat}
    for path in [*SRC.glob("*-back.png"), *SRC.glob("*-front.png")]:
        if not path.stem.startswith("layer"):
            pictures[path.stem.replace("-", "_")] = scene(path.name)
    if letter := pictures.get("love_letter_back"):  # its left edge came out smeared, so the clean strip beside it is stretched over it
        letter.paste(letter.crop((74, 0, 104, letter.height)).resize((74, letter.height)), (0, 0))
    app = ROOT / "mobile/assets/widgets"  # the Android widget reads these too
    ios = ROOT / "mobile/ios/MolyWidget/Assets.xcassets"
    app.mkdir(parents=True, exist_ok=True)
    for name, picture in pictures.items():
        small = vivid(strong(picture.resize((1000, 500), Image.LANCZOS)))
        if name.endswith("_back"):
            small = small.convert("RGB")
        small.save(app / f"{name}.webp", quality=90, icc_profile=full_range())
        folder = ios / f"widget_{name}.imageset"  # WidgetKit refuses large pictures, 1000 x 500 is well inside its limit
        folder.mkdir(parents=True, exist_ok=True)
        small.save(folder / "picture.png", optimize=True, icc_profile=full_range())
        info = {"images": [{"filename": "picture.png", "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}
        (folder / "Contents.json").write_text(json.dumps(info, indent=2) + "\n", encoding="utf8", newline="\n")


def main():
    shared_art()
    preview = sys.argv[sys.argv.index("--preview") + 1] if "--preview" in sys.argv else None
    jobs = [(base, short, pose) for base in MANIFEST["options"]["base"] for short, pose in POSES.items()]
    for base, short, _ in [j for j in jobs if not (SRC / f"{j[0]}-{j[1]}.png").exists()]:
        print(f"missing art: {base}-{short}")
    with ProcessPoolExecutor(4) as pool:
        rows = list(pool.map(process, [j for j in jobs if (SRC / f"{j[0]}-{j[1]}.png").exists()]))
    if preview:
        t = MANIFEST["tints"]
        looks = [{}, dict(skin="cocoa", hairColor="ink", outfitColor="sage"), dict(skin="honey", hairColor="honey", outfitColor="cream"),
                 dict(skin="chestnut", hairColor="rose", outfitColor="charcoal"), dict(skin="porcelain", hairColor="chestnut", outfitColor="berry"),
                 dict(skin="caramel", hairColor="ink", outfitColor="pink")]
        w = 230
        sheet = Image.new("RGB", (w * len(rows), w * len(looks)), "#FFFAF0")
        for x, (im, layers) in enumerate(rows):
            for y, look in enumerate(looks):
                tile = recolour(im, layers, {k: t[k][c] for k, c in look.items()}).resize((w, w), Image.LANCZOS)
                sheet.paste(tile, (x * w, y * w), tile)
        sheet.save(preview)
    total = sum(f.stat().st_size for f in OUT.rglob("*.webp"))
    print(f"{len(rows)} poses, {total / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
