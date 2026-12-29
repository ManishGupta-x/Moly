// Turns theme.json (the single source of visual values) into typed Dart, Kotlin and Swift,
// and copies the shared character manifest to the apps that need it.
//   node design-system/scripts/generate.mjs           write files
//   node design-system/scripts/generate.mjs --check   fail when a generated file is stale (CI)
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const read = p => readFileSync(join(root, p), 'utf8');
const theme = JSON.parse(read('theme.json'));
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
const c = theme.colors;
for (const [fg, bg] of [['onSurface', 'surface'], ['onPrimary', 'primary'], ['onSecondary', 'secondary'], ['onPostcard', 'postcard'], ['primary', 'surface']]) {
  const ratio = contrast(c[fg], c[bg]);
  if (ratio < 4.5) fail(`${fg} on ${bg} is ${ratio.toFixed(2)}:1, WCAG AA needs 4.5:1`);
}
const fontFile = `mobile/assets/fonts/${theme.typography.family.replaceAll(' ', '')}.ttf`;
if (!existsSync(join(root, fontFile))) fail(`font file ${fontFile} is missing for "${theme.typography.family}"`);

// --- output ---------------------------------------------------------------
const note = 'GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.';
const argb = hex => (hex.length === 9 ? hex.slice(7) + hex.slice(1, 7) : 'FF' + hex.slice(1)).toUpperCase();
const cap = s => s[0].toUpperCase() + s.slice(1);
const ts = theme.typography.styles, pc = theme.postcard;

const dart = `// ${note}
// dart format off
import 'package:flutter/painting.dart';

abstract final class MolyTokens {
${roles.map(r => `  static const ${r} = Color(0x${argb(c[r])});`).join('\n')}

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
`;

const kotlin = `// ${note}
package app.moly.moly.widget

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

object MolyTokens {
${roles.map(r => `    val ${r} = Color(0x${argb(c[r])})`).join('\n')}

${Object.entries(theme.spacing).map(([k, v]) => `    val space${cap(k)} = ${v}.dp`).join('\n')}
    val radiusPanel = ${theme.radius.panel}.dp
    val signatureSize = ${ts.signature.size}.sp
    val bodySize = ${ts.body.size}.sp
    val metadataSize = ${ts.metadata.size}.sp
}
`;

const swiftColor = hex => [1, 3, 5].map(i => (parseInt(hex.slice(i, i + 2), 16) / 255).toFixed(4));
const swift = `// ${note}
import SwiftUI

enum MolyTokens {
${roles.map(r => { const [R, G, B] = swiftColor(c[r]); return `    static let ${r} = Color(red: ${R}, green: ${G}, blue: ${B})`; }).join('\n')}

    static let fontFamily = "${theme.typography.family}"
${Object.entries(theme.spacing).map(([k, v]) => `    static let space${cap(k)}: CGFloat = ${v}`).join('\n')}
    static let radiusPanel: CGFloat = ${theme.radius.panel}
    static let signatureSize: CGFloat = ${ts.signature.size}
    static let bodySize: CGFloat = ${ts.body.size}
    static let metadataSize: CGFloat = ${ts.metadata.size}
}
`;

const outputs = {
  'mobile/lib/core/theme/tokens.g.dart': dart,
  'mobile/android/app/src/main/kotlin/app/moly/moly/widget/MolyTokens.kt': kotlin,
  'mobile/ios/MolyWidget/MolyTokens.swift': swift,
  'mobile/android/app/src/main/res/values/colors.xml': `<?xml version="1.0" encoding="utf-8"?>
<!-- ${note} -->
<resources>
    <color name="moly_surface">${c.surface}</color>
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
