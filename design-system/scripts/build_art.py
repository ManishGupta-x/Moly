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
from PIL import Image
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[2]
SRC, OUT = ROOT / "assets/source", ROOT / "mobile/assets/characters"
SIZE = 640
POSES = {"neutral": "NEUTRAL", "awake": "AWAKE", "sleeping": "SLEEPING", "missing": "MISSING_YOU", "call": "FREE_FOR_CALL", "busy": "BUSY"}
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
    im = Image.open(SRC / f"{name}.png").convert("RGBA")
    px = np.asarray(im)
    solid = px[..., 3] > 128
    h, s, v = hsv(px[..., :3])
    red = np.minimum(h, 360 - h)  # distance from pure red

    yy, xx = np.mgrid[0:px.shape[0], 0:px.shape[1]] / px.shape[0]

    # Props share colours with clothes and hair, so they are found first and kept out of everything.
    prop = np.zeros_like(solid)
    if pose == "MISSING_YOU":
        heart = regions(solid & (red <= 25) & (h > 300) & (s > 0.5) & (v > 0.42), lambda a, x, y: a > 12000)
        prop = nd.binary_dilation(nd.binary_fill_holes(nd.binary_closing(heart, iterations=12)), iterations=3)
    if pose == "SLEEPING":
        pink = solid & ((h >= 325) | (h < 4)) & (s > 0.15) & (v > 0.6)
        prop = regions(pink, lambda a, x, y: a > 20000 or y > 0.6)  # quilt
        prop |= solid & (v > 0.6) & (np.abs(xx - 0.5) > 0.165)  # pillow and moon
    free = solid & ~prop

    skin = free & (h >= 4) & (h <= 30) & (s > 0.17) & (s < 0.62) & (v > 0.62)
    skin = regions(skin, lambda a, x, y: a > 250)
    hair = free & (red <= 16) & (s > 0.27) & (v > 0.19) & (v < 0.72) & ~skin
    hair = regions(hair, lambda a, x, y: a > 500)
    hair |= nd.binary_closing(hair, iterations=4) & free & ~skin & (red <= 40)  # highlights inside the hair
    if base == "bun":
        outfit = free & (((h >= 330) & (h <= 356)) | (h < 4)) & (s > 0.18) & (v > 0.6) & ~skin
        outfit = regions(outfit, lambda a, x, y: a > 300 and y > 0.5)
    else:
        outfit = free & (h >= 255) & (h <= 335) & (s > 0.12) & (v > 0.18) & (v < 0.37)
        outfit = regions(nd.binary_opening(outfit, iterations=1), lambda a, x, y: a > 400 and y > 0.5)
    return im, px, {"skin": skin, "hairColor": hair, "outfitColor": outfit}, prop


def tint_layer(px, mask, prop):
    """Grey shading of one area, scaled so its main fill multiplies to exactly the chosen colour."""
    lum = (px[..., :3] @ np.array([0.299, 0.587, 0.114])) / 255
    ref = np.percentile(lum[mask], 90)
    # Grow into the outline a little: the soft edge pixels there belong to both. Never into a brighter neighbour.
    grown = mask | (nd.binary_dilation(mask, iterations=2) & (px[..., 3] > 0) & (lum <= ref) & ~prop)
    grey = np.clip(lum / ref, 0, 1)
    alpha = np.clip(nd.gaussian_filter(grown.astype(float), 0.7), 0, 1) * (px[..., 3] / 255)
    g = (grey * 255).astype(np.uint8)
    return Image.fromarray(np.dstack([g, g, g, (alpha * 255).astype(np.uint8)]), "RGBA")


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
    layers = {k: tint_layer(px, m, prop) for k, m in masks.items() if m.any()}
    if len(layers) != 3:
        raise SystemExit(f"{base}-{short}: only found {list(layers)}")
    target = OUT / base
    target.mkdir(parents=True, exist_ok=True)
    for suffix, picture in {"": im, **{f"_{k}": l for k, l in layers.items()}}.items():
        picture.resize((SIZE, SIZE), Image.LANCZOS).save(target / f"{pose.lower()}{suffix}.webp", quality=88, method=4)
    return im, layers


def shared_art():
    """Everything that isn't a character pose."""
    images = ROOT / "mobile/assets/images"
    images.mkdir(parents=True, exist_ok=True)
    for name in ("room", "welcome"):
        Image.open(SRC / f"{name}.png").convert("RGB").resize((1080, 1256), Image.LANCZOS).save(images / f"{name}.webp", quality=86)
    for path in SRC.glob("icon-*.png"):
        Image.open(path).convert("RGBA").resize((160, 160), Image.LANCZOS).save(images / f"{path.stem.replace('-', '_')}.webp", quality=90)

    icon = Image.open(SRC / "app-icon.png").convert("RGB")
    res = ROOT / "mobile/android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        folder = res / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        icon.crop((112, 112, 912, 912)).resize((px, px), Image.LANCZOS).save(folder / "ic_launcher.png")
        # Adaptive icons show the middle 72 of 108 units, so the full picture is the foreground.
        icon.resize((px * 9 // 4, px * 9 // 4), Image.LANCZOS).save(folder / "ic_launcher_foreground.png")
    (res / "drawable-nodpi").mkdir(exist_ok=True)
    # What a widget shows before the app has drawn the partner: neutral, and nobody in particular.
    Image.open(SRC / "icon-misstoo.png").convert("RGBA").resize((200, 200), Image.LANCZOS).save(res / "drawable-nodpi/widget_neutral.png")

    icons = ROOT / "mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for entry in json.loads((icons / "Contents.json").read_text())["images"]:
        if "filename" in entry:
            px = round(float(entry["size"].split("x")[0]) * float(entry.get("scale", "1x")[:-1]))
            icon.resize((px, px), Image.LANCZOS).save(icons / entry["filename"])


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
