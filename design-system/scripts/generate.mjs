// Turns theme.json (the single source of visual values) and contracts/catalog.json (what exists and which plan
// includes it) into typed Dart, Kotlin and Swift, and copies the shared lists to the apps that need them.
//   node design-system/scripts/generate.mjs           write files
//   node design-system/scripts/generate.mjs --check   fail when a generated file is stale (CI)
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const read = p => readFileSync(join(root, p), 'utf8');
const theme = JSON.parse(read('theme.json'));
const catalog = JSON.parse(read('contracts/catalog.json'));
const fail = m => { console.error('theme: ' + m); process.exit(1); };

// --- validation -----------------------------------------------------------
const roles = ['surface', 'onSurface', 'primary', 'onPrimary', 'secondary', 'onSecondary', 'postcard', 'onPostcard'];
const styles = ['heading', 'body', 'button', 'metadata', 'signature'];
for (const r of roles) if (!/^#[0-9A-F]{6}$/i.test(theme.colors[r] ?? '')) fail(`colour role "${r}" is missing or not #RRGGBB`);
for (const s of styles) for (const k of ['size', 'lineHeight', 'weight'])
  if (typeof theme.typography.styles[s]?.[k] !== 'number') fail(`text style "${s}.${k}" is missing`);

const luminance = hex => {
  const [r, g, b] = [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255)
    .map(c => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};
const contrast = (a, b) => {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
};
// The owner saw the app on a display that made its colours stronger, and wanted exactly those (D27, D60). `seen` gives the
// numbers that display got: in P3, the range of an iPhone's screen. `plain` is the nearest to them in the ordinary range,
// for words and for Android. The same conversions as in build_art.py.
const light = v => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
const clip = v => Math.min(1, Math.max(0, v));
const times = (rows, hex) => rows.map(row => clip(row.reduce((sum, n, i) => sum + n * light(parseInt(hex.slice(2 * i + 1, 2 * i + 3), 16) / 255), 0)));
const digits = numbers => '#' + numbers.map(v => Math.round(v * 255).toString(16).padStart(2, '0')).join('').toUpperCase();
const seen = hex => digits(times([[1.1929, -0.1908, -0.0023], [-0.0682, 1.1058, -0.0375], [-0.0176, -0.0771, 1.0944]], hex).map(v => v ** (1 / 1.8)));
const plain = hex => digits(times([[1.2249, -0.2251, 0], [-0.042, 1.0422, 0], [-0.0196, -0.0786, 1.098]], hex)
  .map(v => (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055)));
const strong = hex => plain(seen(hex));
const c = theme.colors;
// Blush is the approved Soft Paws theme. The others start from four or five colours and share its rules.
const palettes = {
  blush: { ...c, error: c.primary, widget: c.secondary, onWidget: c.onSecondary, dark: false },
  ...Object.fromEntries(Object.entries(theme.palettes).map(([id, p]) => [id, {
    surface: p.surface, onSurface: p.ink, primary: p.accent, onPrimary: p.onAccent ?? '#FFFFFF',
    secondary: p.widget, onSecondary: p.ink, postcard: c.postcard, onPostcard: c.onPostcard,
    error: p.dark ? '#FFB3B8' : '#9B2335', widget: p.widget, onWidget: p.ink, dark: p.dark ?? false,
  }])),
};
for (const p of Object.values(palettes)) {
  for (const r of [...roles, 'error', 'onWidget']) p[r] = strong(p[r]);
  p.vivid = seen(strong(p.widget)); // as strong as the paintings of the other widgets
  p.widget = plain(p.vivid);
}
for (const [id, p] of Object.entries(palettes)) {
  const pairs = [['onSurface', 'surface', 4.5], ['onPrimary', 'primary', 4.5], ['onSecondary', 'secondary', 4.5], ['onPostcard', 'postcard', 4.5],
    ['primary', 'surface', 4.5], ['primary', 'secondary', 4.5], ['error', 'surface', 4.5], ['onWidget', 'widget', 4.5]];
  for (const [fg, bg, least] of pairs) {
    const ratio = contrast(p[fg], p[bg]);
    if (ratio < least) fail(`${id}: ${fg} on ${bg} is ${ratio.toFixed(2)}:1, WCAG AA needs ${least}:1`);
  }
}

// The catalog must keep the promises of the plan comparison (docs/widgets/MOLY_WIDGETS_AND_PLANS.md).
const levels = catalog.levels;
const reach = (list, level) => Object.values(list).filter(l => levels.indexOf(l) <= levels.indexOf(level)).length;
const promised = { themes: [4, 8, 12], rooms: [4, 8, 12], frames: [2, 6, 12], outfits: [0, 4, 8] };
for (const [kind, counts] of Object.entries(promised)) levels.forEach((l, i) => {
  if (reach(catalog[kind], l) !== counts[i]) fail(`${kind}: ${l} includes ${reach(catalog[kind], l)}, the plans promise ${counts[i]}`);
});
levels.forEach((l, i) => {
  const n = reach(Object.fromEntries(catalog.widgets.map(w => [w.id, w.level])), l);
  if (n !== [5, 7, 10][i]) fail(`widgets: ${l} includes ${n}, the plans promise ${[5, 7, 10][i]}`);
});
for (const id of [...Object.keys(catalog.themes), ...Object.values(catalog.momentPalettes)]) if (!palettes[id]) fail(`theme "${id}" has no palette`);
const art = [
  ...Object.keys(catalog.rooms).map(id => `mobile/assets/images/room_${id}.webp`),
  ...Object.keys(catalog.frames).filter(id => id !== 'paper').map(id => `mobile/assets/images/corner_${id}.webp`),
  ...Object.keys(catalog.outfits).map(id => `mobile/assets/images/pattern_${id}.webp`),
  ...catalog.widgets.filter(w => !w.flat).map(w => `mobile/assets/widgets/${w.id}_back.webp`),
].filter(p => !existsSync(join(root, p)));
if (art.length) (process.argv.includes('--check') ? fail : m => console.warn('theme: ' + m))(`artwork is missing: ${art.join(', ')}`);
const front = w => existsSync(join(root, `mobile/assets/widgets/${w.id}_front.webp`));

const fontFile = `mobile/assets/fonts/${theme.typography.family.replaceAll(' ', '')}.ttf`;
if (!existsSync(join(root, fontFile))) fail(`font file ${fontFile} is missing for "${theme.typography.family}"`);

// --- output ---------------------------------------------------------------
const note = 'GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.';
const argb = hex => (hex.length === 9 ? hex.slice(7) + hex.slice(1, 7) : 'FF' + hex.slice(1)).toUpperCase();
const cap = s => s[0].toUpperCase() + s.slice(1);
const ts = theme.typography.styles, pc = theme.postcard;

const paint = [...roles, 'error', 'widget', 'onWidget'];
const dart = `// ${note}
// dart format off
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'vivid.dart';

abstract final class MolyTokens {
  static const fontFamily = '${theme.typography.family}';
${styles.map(s => `  static const ${s} = TextStyle(
    fontFamily: fontFamily,
    fontSize: ${ts[s].size},
    height: ${ts[s].lineHeight} / ${ts[s].size},
    fontWeight: FontWeight.w${ts[s].weight},
  );`).join('\n')}

${Object.entries(theme.spacing).map(([k, v]) => `  static const double space${cap(k)} = ${v};`).join('\n')}

${Object.entries(theme.radius).map(([k, v]) => `  static const double radius${cap(k)} = ${v};`).join('\n')}
  static const double minTapSize = ${theme.minimumTapSize};

  static const double postcardTiltDegrees = ${pc.rotationDegrees};
  static const postcardShadow = BoxShadow(
    offset: Offset(${pc.shadow.x}, ${pc.shadow.y}),
    blurRadius: ${pc.shadow.blur},
    color: Color(0x${argb(pc.shadow.color)}),
  );

  static const feedback = Duration(milliseconds: ${theme.motion.feedbackMs});
}

/// Every colour a screen may use. Screens read the active one from the context, never from here.
@immutable
class MolyPalette {
  const MolyPalette({
    required this.id,
    required this.dark,
${paint.map(r => `    required this.${r},`).join('\n')}
  });

  final String id;
  final bool dark;
${paint.map(r => `  final Color ${r};`).join('\n')}
}

const molyPalettes = {
${Object.entries(palettes).map(([id, p]) => `  '${id}': MolyPalette(id: '${id}', dark: ${p.dark}, ${paint.map(r => (r === 'widget' ? `widget: Vivid(0x${argb(p.vivid)})` : `${r}: Color(0x${argb(p[r])})`)).join(', ')}),`).join('\n')}
};
`;

const level = l => `PlanLevel.${l}`;
const dartMap = m => Object.entries(m).map(([k, v]) => `'${k}': ${level(v)}`).join(', ');
const dartCatalog = `// ${note.replace('theme.json', 'contracts/catalog.json')}
// dart format off
import 'dart:ui';

/// What a plan unlocks. A higher level includes everything below it.
enum PlanLevel { ${levels.join(', ')} }

class Offer {
  const Offer(this.id, this.plan, this.level, this.period);

  final String id;
  final String plan;
  final PlanLevel level;

  /// month, year or lifetime.
  final String period;
}

/// Where things go on a widget, in pixels of a 1600 x 800 picture. Android and iPhone draw from the same numbers.
class WidgetDesign {
  const WidgetDesign(this.id, this.level, {required this.figure, required this.text, required this.smallX, this.ink, this.clip = 800, this.resting = 'neutral', this.centered = false, this.flat = false, this.front = false, this.fallback});

  final String id;
  final PlanLevel level;

  /// The free design a home screen shows instead once the plan has ended.
  final String? fallback;

  /// Centre x, feet y and size of the character.
  final (double, double, double) figure;
  final Rect text;
  final double smallX;

  /// Null when the text uses the colours of the chosen palette.
  final Color? ink;
  final double clip;

  /// The pose while nothing particular is shared.
  final String resting;
  final bool centered;
  final bool flat;
  final bool front;
}

abstract final class Catalog {
  static const themes = {${dartMap(catalog.themes)}};
  static const rooms = {${dartMap(catalog.rooms)}};
  static const frames = {${dartMap(catalog.frames)}};
  static const outfits = {${dartMap(catalog.outfits)}};
  static const presets = {${Object.entries(catalog.presets).map(([k, v]) => `${level(k)}: ${v}`).join(', ')}};
  static const customAccent = ${level(catalog.customAccent)};
  static const schedule = ${level(catalog.schedule.level)};
  static const scheduledLooks = ${catalog.schedule.looks};
  static const momentPalettes = {${Object.entries(catalog.momentPalettes).map(([k, v]) => `'${k}': '${v}'`).join(', ')}};
  static const offers = [
${Object.entries(catalog.offers).map(([id, o]) => `    Offer('${id}', '${o.plan}', ${level(o.level)}, '${o.period}'),`).join('\n')}
  ];
  static const widgets = [
${catalog.widgets.map(w => `    WidgetDesign('${w.id}', ${level(w.level)}, figure: (${w.figure.join(', ')}), text: Rect.fromLTWH(${w.text.join(', ')}), smallX: ${w.smallX}${w.ink ? `, ink: Color(0x${argb(w.ink)})` : ''}${w.clip ? `, clip: ${w.clip}` : ''}${w.resting ? `, resting: '${w.resting}'` : ''}${['centered', 'flat'].filter(k => w[k]).map(k => `, ${k}: true`).join('')}${front(w) ? ', front: true' : ''}${w.fallback ? `, fallback: '${w.fallback}'` : ''}),`).join('\n')}
  ];
}
`;

const kotlin = `// ${note}
package app.moly.moly.widget

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

class Palette(val level: Int, val widget: Color, val onWidget: Color)

/** Where things go on a widget, in pixels of a 1600 x 800 picture. [ink] is null when the palette decides. */
class Design(
    val id: String, val level: Int, val fallback: String,
    val centreX: Float, val feetY: Float, val size: Float, val clip: Float,
    val textX: Float, val textY: Float, val textWidth: Float, val textHeight: Float, val smallX: Float,
    val ink: Color?, val resting: String, val centered: Boolean, val flat: Boolean, val front: Boolean,
)

object MolyTokens {
    val palettes = mapOf(
${Object.entries(palettes).map(([id, p]) => `        "${id}" to Palette(${levels.indexOf(catalog.themes[id])}, Color(0x${argb(p.widget)}), Color(0x${argb(p.onWidget)})),`).join('\n')}
    )
    val momentPalettes = mapOf(${Object.entries(catalog.momentPalettes).map(([k, v]) => `"${k}" to "${v}"`).join(', ')})
    val designs = listOf(
${catalog.widgets.map(w => `        Design("${w.id}", ${levels.indexOf(w.level)}, "${w.fallback ?? w.id}", ${[...w.figure, w.clip ?? 800, ...w.text, w.smallX].map(n => `${n}f`).join(', ')}, ${w.ink ? `Color(0x${argb(w.ink)})` : 'null'}, "${w.resting ?? 'neutral'}", ${['centered', 'flat'].map(k => `${k} = ${!!w[k]}`).join(', ')}, front = ${front(w)}),`).join('\n')}
    ).associateBy(Design::id)

    val radiusPanel = ${theme.radius.panel}.dp
}
`;

const swiftColor = hex => [1, 3, 5].map(i => (parseInt(hex.slice(i, i + 2), 16) / 255).toFixed(4));
const vividSwift = hex => { const [R, G, B] = swiftColor(hex); return `Color(.displayP3, red: ${R}, green: ${G}, blue: ${B})`; };
const sw = hex => { const [R, G, B] = swiftColor(hex); return `Color(red: ${R}, green: ${G}, blue: ${B})`; };
const swift = `// ${note}
import SwiftUI

struct Palette {
    let level: Int
    let widget, onWidget: Color
}

/// Where things go on a widget, in pixels of a 1600 x 800 picture. \`ink\` is nil when the palette decides.
struct Design {
    let id: String
    let level: Int
    let fallback: String
    let figure: (centreX: CGFloat, feetY: CGFloat, size: CGFloat)
    let text: CGRect
    let smallX: CGFloat
    let ink: Color?
    let clip: CGFloat
    let resting: String
    let centered, flat, front: Bool
}

enum MolyTokens {
    static let palettes: [String: Palette] = [
${Object.entries(palettes).map(([id, p]) => `        "${id}": Palette(level: ${levels.indexOf(catalog.themes[id])}, widget: ${vividSwift(p.vivid)}, onWidget: ${sw(p.onWidget)}),`).join('\n')}
    ]
    static let momentPalettes = [${Object.entries(catalog.momentPalettes).map(([k, v]) => `"${k}": "${v}"`).join(', ')}]
    static let designs: [Design] = [
${catalog.widgets.map(w => `        Design(id: "${w.id}", level: ${levels.indexOf(w.level)}, fallback: "${w.fallback ?? w.id}", figure: (${w.figure.join(', ')}), text: CGRect(x: ${w.text[0]}, y: ${w.text[1]}, width: ${w.text[2]}, height: ${w.text[3]}), smallX: ${w.smallX}, ink: ${w.ink ? sw(w.ink) : 'nil'}, clip: ${w.clip ?? 800}, resting: "${w.resting ?? 'neutral'}", centered: ${!!w.centered}, flat: ${!!w.flat}, front: ${front(w)}),`).join('\n')}
    ]

    static let fontFamily = "${theme.typography.family}"
}
`;

// What iOS offers under "Edit Widget". Its names have to stand in the code, so they come from the app's texts.
const words = JSON.parse(read('mobile/lib/core/localization/app_en.arb'));
const word = (kind, id) => words[kind + id.split('_').map(part => part[0].toUpperCase() + part.slice(1)).join('')] ?? fail(`no name for ${kind} "${id}"`);
const choices = (name, title, first, kind, items) => `enum ${name}: String, AppEnum {
    case ${[...first.map(([id]) => id), ...items.map(([id]) => id)].join(', ')}

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "${title}"
    static let caseDisplayRepresentations: [${name}: DisplayRepresentation] = [
${[...first.map(([id, text]) => `        .${id}: "${text}",`), ...items.map(([id, level]) => `        .${id}: ${level === 'free' ? `"${word(kind, id)}"` : `DisplayRepresentation(title: "${word(kind, id)}", subtitle: "${word('planName', level)}")`},`)].join('\n')}
    ]
}
`;
const swiftChoices = `// ${note}
import AppIntents

${choices('DesignChoice', 'Design', [['chosen', 'As chosen in Moly']], 'design', catalog.widgets.map(w => [w.id, w.level]))}
${choices('ColorChoice', words.widgetColor, [['signature', words.widgetSignature], ['app', words.widgetMatchApp], ['moment', words.widgetMatchMoment]], 'theme', Object.entries(catalog.themes))}`;

const outputs = {
  'mobile/lib/core/theme/tokens.g.dart': dart,
  'mobile/lib/core/catalog.g.dart': dartCatalog,
  'backend/src/main/resources/catalog.json': read('contracts/catalog.json'),
  'mobile/android/app/src/main/kotlin/app/moly/moly/widget/MolyTokens.kt': kotlin,
  'mobile/ios/MolyWidget/MolyTokens.swift': swift,
  'mobile/ios/MolyWidget/MolyChoices.swift': swiftChoices,
  'mobile/android/app/src/main/res/values/colors.xml': `<?xml version="1.0" encoding="utf-8"?>
<!-- ${note} -->
<resources>
    <color name="moly_surface">${palettes.blush.surface}</color>
</resources>
`,
};
const manifest = 'contracts/character-manifest.json';
if (existsSync(join(root, manifest))) {
  outputs['mobile/assets/characters/manifest.json'] = read(manifest);
  outputs['backend/src/main/resources/character-manifest.json'] = read(manifest);
}

const lf = s => s.replaceAll('\r\n', '\n');
const stale = Object.entries(outputs).filter(([p, text]) => !existsSync(join(root, p)) || lf(read(p)) !== lf(text));
if (process.argv.includes('--check')) {
  if (stale.length) fail(`stale: ${stale.map(([p]) => p).join(', ')}. Run node design-system/scripts/generate.mjs`);
  console.log('theme: generated files are current');
} else {
  for (const [p, text] of stale) { mkdirSync(dirname(join(root, p)), { recursive: true }); writeFileSync(join(root, p), lf(text)); }
  console.log(`theme: ${stale.length} file(s) updated`);
}
