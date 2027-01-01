"""Turns the finished pictures of avatars in assets/source/avatars into app assets: every pose in the strong colours (D27),
and the two layers that the app multiplies by someone's own skin and hair colour. The suit keeps its colours.

    python3 design-system/scripts/cut_avatars.py                 writes mobile/assets/characters/<avatar>/
    python3 design-system/scripts/cut_avatars.py check.png       also draws all of them in other colours, to look at

Needs Google Chrome, and nothing else: the pictures are worked on in a page that only this computer can open. A new avatar
needs its 16 poses as assets/source/avatars/<name>/<pose>.webp, closed dark outlines around skin and hair, and an entry in
contracts/character-manifest.json.
"""
import http.server
import json
import shutil
import subprocess
import sys
import tempfile
import threading
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
SOURCE, OUT = ROOT / "assets/source/avatars", ROOT / "mobile/assets/characters"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

PAGE = r"""
const S = 1024, SIZE = 640;
// As large as the other characters' faces, with the feet on their line. Hoods and ears may stand out above.
const SCALE = 0.97, FEET = 0.937, OWN_FEET = 0.965;

const load = async p => { const i = new Image(); i.src = '/f?' + encodeURIComponent(p); await i.decode(); return i; };
const make = (w, h = w) => { const c = document.createElement('canvas'); c.width = w; c.height = h;
  const x = c.getContext('2d', { willReadFrequently: true }); x.imageSmoothingQuality = 'high'; return [c, x]; };
const send = async (to, c, type, q) => fetch('/d?' + encodeURIComponent(to), { method: 'POST', body: await new Promise(r => c.toBlob(r, type, q)) });

// The same two matrices and curves as strong() in build_art.py.
const A = [[1.1929, -0.1908, -0.0023], [-0.0682, 1.1058, -0.0375], [-0.0176, -0.0771, 1.0944]];
const B = [[1.2249, -0.2251, 0], [-0.042, 1.0422, 0], [-0.0196, -0.0786, 1.098]];
const clip = v => Math.min(1, Math.max(0, v));
const light = c => c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
const dark = c => c <= 0.0031308 ? c * 12.92 : 1.055 * c ** (1 / 2.4) - 0.055;
const LIGHT = Float64Array.from({ length: 256 }, (_, i) => light(i / 255));
const strong = (r, g, b) => { const v = [LIGHT[r], LIGHT[g], LIGHT[b]];
  const n = A.map(k => light(clip(k[0] * v[0] + k[1] * v[1] + k[2] * v[2]) ** (1 / 1.8)));
  return B.map(k => dark(clip(k[0] * n[0] + k[1] * n[1] + k[2] * n[2])) * 255); };

const grow = (mask, times, within) => { let now = mask;
  for (let t = 0; t < times; t++) { const next = now.slice();
    for (let p = S; p < S * S - S; p++) if (!now[p] && (!within || within[p]) && (now[p - 1] || now[p + 1] || now[p - S] || now[p + S])) next[p] = 1;
    now = next; } return now; };
const shrink = (mask, times) => { let now = mask;
  for (let t = 0; t < times; t++) { const next = now.slice();
    for (let p = S; p < S * S - S; p++) if (now[p] && !(now[p - 1] && now[p + 1] && now[p - S] && now[p + S])) next[p] = 0;
    now = next; } return now; };
/** Connected areas of a mask that `keep` says yes to. It gets their size, their middle, and how many also lie in `core` and `warm`. */
const areas = (mask, keep, core, warm) => { const seen = new Uint8Array(S * S), out = new Uint8Array(S * S), todo = new Int32Array(S * S);
  for (let p = 0; p < S * S; p++) { if (seen[p] || !mask[p]) continue; let k = 0, inside = 0, alike = 0, sx = 0, sy = 0; const all = [];
    todo[k++] = p; seen[p] = 1;
    while (k) { const q = todo[--k], x = q % S; all.push(q); sx += x; sy += (q - x) / S; if (core && core[q]) inside++; if (warm && warm[q]) alike++;
      for (const z of [x ? q - 1 : -1, x < S - 1 ? q + 1 : -1, q - S, q + S]) if (z >= 0 && z < S * S && mask[z] && !seen[z]) { seen[z] = 1; todo[k++] = z; } }
    if (keep(all.length, sx / all.length / S, sy / all.length / S, inside, alike)) for (const q of all) out[q] = 1; }
  return out; };

function cut(d, pose) {
  const skinCore = new Uint8Array(S * S), skinWarm = new Uint8Array(S * S), skinAny = new Uint8Array(S * S);
  const hairAny = new Uint8Array(S * S), hairEdge = new Uint8Array(S * S), hairShine = new Uint8Array(S * S);
  const lum = new Float32Array(S * S);
  // Phones and controllers are as dark as shaded hair, and a little more purple.
  const purple = ['free_for_call', 'phone', 'gaming'].includes(pose) ? -11 : -24;
  for (let p = 0; p < S * S; p++) { const q = p * 4, r = d[q] / 255, g = d[q + 1] / 255, b = d[q + 2] / 255;
    lum[p] = 0.299 * r + 0.587 * g + 0.114 * b;
    if (d[q + 3] < 128) continue;
    const M = Math.max(r, g, b), m = Math.min(r, g, b), c = M - m, s = M ? c / M : 0;
    let h = !c ? 0 : M === r ? 60 * (((g - b) / c) % 6) : M === g ? 60 * ((b - r) / c + 2) : 60 * ((r - g) / c + 4);
    if (h > 180) h -= 360;
    if (h >= 7 && h <= 18 && s > 0.16 && s < 0.34 && M > 0.94) skinCore[p] = 1;
    if (h >= -12 && h <= 19 && s > 0.14 && s < (h < 3.5 && Math.abs(p % S - S / 2) < S * 0.07 ? 0.36 : 0.6) && M > 0.72) skinAny[p] = 1; // a tongue is redder
    if (h >= 3.5 && h <= 15 && s > 0.24 && s < 0.54 && M > 0.84) skinWarm[p] = 1; // in the shade, and inside an ear
    if (h >= purple && h <= 14 && s > 0.2 && s < 0.63 && M > 0.11 && M < 0.64) hairAny[p] = 1;
    if (h >= purple - 3 && h <= 30 && s > 0.2 && s < 0.66 && M > 0.1 && M < 0.86) hairEdge[p] = 1;
    if (h >= -16 && h <= 13 && s > 0.2 && s < 0.64 && M > 0.5 && M < 0.88) hairShine[p] = 1; }
  // The inside of animal ears, paws and shaded fur have colours like skin in the shade, but hardly any like skin in the light.
  const skin = areas(skinAny, (size, x, y, core, warm) => {
    const aside = Math.abs(x - 0.5), small = size > 60 && size < 6000 && warm > size * 0.45;
    if (pose === 'sleeping' && aside > 0.21) return false; // the pillow
    if (small && y > 0.51 && y < 0.6 && aside < 0.05 && pose !== 'heart_hug') return true; // the neck, below the chin
    if (small && y > 0.37 && y < 0.5 && aside > 0.12 && aside < 0.2) return true; // the ears
    return size > 120 && core > size * 0.34 && y > 0.17;
  }, skinCore, skinWarm);
  for (let p = 0; p < S * S; p++) if (skin[p]) hairAny[p] = hairEdge[p] = hairShine[p] = 0;
  // Outlines have the colour of hair. They are thin, so they go when thin things go.
  const asleep = ['sleeping', 'missing_you', 'focusing', 'taking_break', 'eating', 'heart_hug'].includes(pose); // closed eyes are only lashes
  const thick = areas(shrink(hairAny, 5), (size, x, y) => size > 150 && y > 0.17 && !(asleep && size < 4000 && y > 0.36 && y < 0.48 && Math.abs(x - 0.5) < 0.125));
  // Light falls on it in small patches, and into the lower half of the eyes, which have its colour.
  const hair = grow(grow(grow(thick, 9, hairAny), 14, hairShine), 4, hairEdge);
  return { skin, hair, lum };
}

function blurred(mask) { // enough to soften the edge of a mask
  const out = new Float32Array(S * S);
  for (let y = 1; y < S - 1; y++) for (let x = 1; x < S - 1; x++) { const p = y * S + x;
    out[p] = (4 * mask[p] + 2 * (mask[p - 1] + mask[p + 1] + mask[p - S] + mask[p + S]) + mask[p - S - 1] + mask[p - S + 1] + mask[p + S - 1] + mask[p + S + 1]) / 16; }
  return out; }

/** As in build_art.py: the shading of one area, scaled so that its main fill multiplies to exactly the chosen colour. */
function layer(d, mask, lum, blush, never, full) {
  const found = []; for (let p = 0; p < S * S; p++) if (mask[p]) found.push(lum[p]); found.sort((a, b) => a - b);
  const ref = found[Math.floor(found.length * 0.9)], grown = grow(mask, 2);
  for (let p = 0; p < S * S; p++) if (grown[p] && !mask[p] && (!d[p * 4 + 3] || lum[p] > ref || never[p])) grown[p] = 0;
  if (blush) { // tiny bright rims around lashes and hair would shine out of dark skin
    const rims = new Uint8Array(S * S), near = grow(mask, 6);
    for (let p = 0; p < S * S; p++) if (d[p * 4 + 3] && !grown[p] && !never[p] && lum[p] > ref * 0.8) rims[p] = 1;
    const small = areas(rims, size => size < 500); for (let p = 0; p < S * S; p++) if (small[p] && near[p]) grown[p] = 1; }
  let main = [1, 1, 1];
  if (blush) { const c = [[], [], []]; for (let p = 0; p < S * S; p++) if (mask[p] && Math.abs(lum[p] - ref) < 0.02) for (let i = 0; i < 3; i++) c[i].push(d[p * 4 + i]);
    main = c.map(v => v.sort((a, b) => a - b)[v.length >> 1]); }
  const soft = blurred(grown); for (let p = 0; p < S * S; p++) full[p] = Math.max(full[p], clip(soft[p]));
  const [canvas, x] = make(S), out = x.createImageData(S, S);
  for (let p = 0; p < S * S; p++) { if (!soft[p]) continue; const q = p * 4, grey = Math.round(clip(lum[p] / ref) * 255);
    const shade = blush ? [0, 1, 2].map(i => Math.round(clip(d[q + i] / main[i]) * 255)) : [grey, grey, grey];
    const deep = strong(...shade); for (let i = 0; i < 3; i++) out.data[q + i] = deep[i];
    out.data[q + 3] = Math.round(clip(soft[p]) * d[q + 3]); }
  x.putImageData(out, 0, 0); return canvas;
}

const placed = canvas => { const [c, x] = make(SIZE), k = SIZE * SCALE;
  let from = canvas; if (canvas.width > SIZE * 1.9) { const [h, y] = make(canvas.width / 2); y.drawImage(canvas, 0, 0, h.width, h.width); from = h; }
  x.drawImage(from, (SIZE - k) / 2, SIZE * (FEET - OWN_FEET * SCALE), k, k); return c; };

async function work(jobs, tints, check) {
  const shown = []; const say = [];
  for (const [avatar, pose, from, to] of jobs) {
    const im = await load(from), [c, x] = make(S); x.drawImage(im, 0, 0, S, S);
    const g = x.getImageData(0, 0, S, S), d = g.data, { skin, hair, lum } = cut(d, pose);
    const full = new Float32Array(S * S);
    const parts = { skin: layer(d, skin, lum, true, hair, full), hairColor: layer(d, hair, lum, false, skin, full) };
    // Skin and hair are as strong as those of the other characters. Fur and things only half as much, or brown turns orange.
    for (let p = 0; p < S * S; p++) { const q = p * 4; if (!d[q + 3]) continue;
      const v = strong(d[q], d[q + 1], d[q + 2]), much = 0.5 + 0.5 * full[p]; for (let i = 0; i < 3; i++) d[q + i] += (v[i] - d[q + i]) * much; }
    x.putImageData(g, 0, 0);
    const picture = placed(c), layers = Object.fromEntries(Object.entries(parts).map(([k, v]) => [k, placed(v)]));
    await send(to + '.webp', picture, 'image/webp', 0.9);
    for (const k in layers) await send(`${to}_${k}.webp`, layers[k], 'image/webp', 0.9);
    const count = m => m.reduce((a, b) => a + b, 0); say.push(`${avatar}/${pose}: skin ${count(skin)}, hair ${count(hair)}`);
    if (check) shown.push([avatar + ' ' + pose, picture, layers]);
  }
  if (check) { const T = 400, [c, x] = make(T * 8, Math.ceil(shown.length / 8) * T); x.fillStyle = '#ffd3de'; x.fillRect(0, 0, c.width, c.height);
    shown.forEach(([name, picture, layers], i) => { const [o, y] = make(SIZE); y.drawImage(picture, 0, 0);
      const choice = tints[i % tints.length];
      for (const part in layers) { const [l, z] = make(SIZE); z.drawImage(layers[part], 0, 0); z.globalCompositeOperation = 'multiply'; z.fillStyle = choice[part]; z.fillRect(0, 0, SIZE, SIZE);
        z.globalCompositeOperation = 'destination-in'; z.drawImage(layers[part], 0, 0); y.drawImage(l, 0, 0); }
      x.drawImage(o, (i % 8) * T, Math.floor(i / 8) * T, T, T); });
    await send(check, c, 'image/png'); }
  await fetch('/say', { method: 'POST', body: say.join('\n') });
}
"""


def main():
    manifest = json.loads((ROOT / "contracts/character-manifest.json").read_text("utf-8"))
    jobs = []
    for avatar in manifest["options"]["avatar"]:
        (OUT / avatar).mkdir(parents=True, exist_ok=True)
        poses = sorted((SOURCE / avatar).glob("*.webp"))
        if len(poses) != 16:
            raise SystemExit(f"{avatar}: {len(poses)} poses instead of 16")
        jobs += [[avatar, pose.stem, str(pose), str(OUT / avatar / pose.stem)] for pose in poses]
    tints = [{"skin": s, "hairColor": h} for s, h in (("#AA5C34", "#F05D89"), ("#FFE1CF", "#E88722"), ("#783E27", "#282330"), ("#F8B68A", "#8D2E18"))]
    check = str(Path(sys.argv[1]).resolve()) if len(sys.argv) > 1 else None
    call = f"work({json.dumps(jobs)}, {json.dumps(tints)}, {json.dumps(check)})"
    page = f"<meta charset=utf-8><script>{PAGE}\n{call}.catch(e => fetch('/failed', {{method: 'POST', body: String(e && e.stack || e)}})).then(() => fetch('/end', {{method: 'POST', body: ''}}))</script>"
    may_read, may_write = {job[2] for job in jobs}, {job[3] + end for job in jobs for end in (".webp", "_skin.webp", "_hairColor.webp")} | {check}
    done, failed = threading.Event(), []

    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            name = unquote(self.path.partition("?")[2])
            data = Path(name).read_bytes() if name in may_read else page.encode()
            self.send_response(200)
            self.send_header("Content-Type", "image/webp" if name in may_read else "text/html")
            self.end_headers()
            self.wfile.write(data)

        def do_POST(self):
            data, name = self.rfile.read(int(self.headers["Content-Length"])), unquote(self.path.partition("?")[2])
            if self.path.startswith("/d?") and name in may_write:
                Path(name).write_bytes(data)
            elif self.path == "/failed":
                failed.append(data.decode())
            elif self.path == "/say":
                print(data.decode())
            self.send_response(204)
            self.end_headers()
            if self.path == "/end":
                done.set()

        def log_message(self, *_):
            pass

    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    profile = tempfile.mkdtemp()
    chrome = subprocess.Popen([CHROME, "--headless=new", "--disable-gpu", "--no-first-run", "--force-color-profile=srgb", "--disable-background-networking",
                               f"--user-data-dir={profile}", f"http://127.0.0.1:{server.server_port}/"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    finished = done.wait(300)
    chrome.terminate()
    chrome.wait(10)
    shutil.rmtree(profile, ignore_errors=True)
    if failed or not finished:
        raise SystemExit(failed[0] if failed else "took too long")


if __name__ == "__main__":
    main()
