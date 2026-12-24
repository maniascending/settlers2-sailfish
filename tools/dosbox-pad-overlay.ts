// Builds the gamepad cheat sheets shown in the black side bars of DOSBox
// (Settlers 2 layout, see docs/build.md): left and right panel, for
// the normal layer and for the layer while View is held. SVG -> PNG
// (rsvg-convert) -> BMP (sips), because SDL loads BMP without extra libraries.
// Usage: bun tools/dosbox-pad-overlay.ts [out-dir] [--touch-only]
import { mkdirSync, writeFileSync } from "node:fs";

const out = process.argv.slice(2).find(arg => arg !== "--touch-only") ?? "build/overlay";
mkdirSync(out, { recursive: true });
const W = 512, H = 1032;

type Row = [string, string] | null; // [button, meaning], null = spacer
const panels: Record<string, Row[]> = {
  "left-base": [["LT", "langsam (halten)"], ["LB", "Häusernamen  C"], null,
    ["Stick", "Zeiger"], ["L3", "Zoom  Z"], null, ["View", "tippen: Tasten  F8"],
    ["View", "halten: 2. Ebene"], null, ["Kreuz", "Zeiger fein"]],
  "right-base": [["RT", "schnell (halten)"], ["RB", "Status  S"], null,
    ["Menü", "Fenster zu  Esc"], ["Y", "Landkarte  L"], ["X", "Bauhilfe  Leertaste"],
    ["B", "Rechtsklick"], ["A", "Linksklick"], null, ["Stick", "Karte scrollen"],
    ["R3", "Nachrichten  N"]],
  "left-view": [["", ""], ["LB", "Hauptquartier  H"], null, ["", ""],
    ["", ""], null, ["View", "2. Ebene aktiv"]],
  "right-view": [["", ""], ["RB", "Infofenster  I"], null,
    ["Menü", "Optionen  F12"], ["Y", "Hauptauswahl  M"], ["X", "Beschleunigung  V"],
    ["B", "Laden  F1"], ["A", "Speichern  F2"], null, ["", ""],
    ["R3", "Pause  P"]],
};

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;");
// "Fenster zu  Esc" -> "Fenster zu (ESC)": the game's own key in brackets.
const label = (s: string) => {
  const [meaning, key] = s.split("  ");
  if (!key) return meaning;
  return `${meaning} (${key.length <= 3 ? key.toUpperCase() : key})`;
};
function render(name: string, svg: string) {
  const file = out + "/" + name;
  writeFileSync(file + ".svg", svg);
  for (const args of [
    ["rsvg-convert", "-o", file + ".png", file + ".svg"],
    ["sips", "-s", "format", "bmp", file + ".png", "--out", file + ".bmp"],
  ]) {
    const result = Bun.spawnSync(args);
    if (!result.success) throw Error(args[0] + ": " + result.stderr.toString());
  }
  console.log(name + ".bmp");
}

for (const [name, rows] of Object.entries(panels)) {
  if (process.argv.includes("--touch-only")) break;
  const second = name.endsWith("view");
  let y = 90;
  let body = "";
  for (const row of rows) {
    if (row === null) { y += 34; continue; }
    const [button, meaning] = row;
    if (button) {
      const bw = Math.max(64, 20 + button.length * 22);
      body += `<rect x="24" y="${y - 38}" width="${bw}" height="52" rx="14" fill="${second ? "#7a5b12" : "#2c3e50"}"/>`;
      body += `<text x="${24 + bw / 2}" y="${y}" font-size="30" font-weight="700" fill="#f2f2f2" text-anchor="middle">${esc(button)}</text>`;
      body += `<text x="${24 + bw + 18}" y="${y}" font-size="30" fill="${second ? "#ffd479" : "#c8d3dc"}">${esc(label(meaning))}</text>`;
    }
    y += 74;
  }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}">
<rect width="100%" height="100%" fill="#000"/>
<g font-family="Helvetica Neue, Helvetica, sans-serif">${body}</g></svg>`;
  render(name, svg);
}

// Touch buttons for the side bars without a pad (patch 0005): the keys come
// from DOSBOX_TOUCH_BUTTONS in dosbox.env ("left keys|right
// keys", top to bottom), each bar split into equal rows, as DOSBox does when
// it hit-tests. Left bar: notch and rounded corners on the outer side, so the
// buttons keep away from it. "pad" rows form the scroll stick.
// The same 24-unit drawings as the S3/S4 controls. The name tag, folded
// map, close, speed and save symbols are specific to this layout.
const icons: Record<string, string> = {
  s: '<path stroke-width="3.5" d="M5 13V20 M12 4V20 M19 9V20"/>',
  c: '<path d="M3 3H12L22 13 13 22 3 12Z"/><circle cx="8" cy="8" r="1.5"/>',
  z: '<circle cx="10" cy="10" r="7.6"/><path stroke-width="2.7" d="M16 16L21 21"/>',
  l: '<path d="M2 5L9 2 15 5 22 2V19L15 22 9 19 2 22Z M9 2V19 M15 5V22"/>',
  n: '<path d="M2 5H22V19H2Z M2 5L12 13 22 5"/>',
  h: '<path d="M2 11L12 2 22 11 M5 9V21H10V14H14V21H19V9"/>',
  esc: '<path stroke-width="2.8" d="M5 5L19 19 M5 19L19 5"/>',
  p: '<path stroke-width="3.7" d="M8 5V19 M16 5V19"/>',
  play: '<path stroke="none" fill="currentColor" d="M6 2L22 12 6 22Z"/>',
  space: '<path d="M11 10L2 19 5 22 14 13 M6 6L10 2H15L21 8 16 6 14 8 18 12 15 15Z"/>',
  v: '<path stroke-width="2.8" d="M4 5L11 12 4 19 M13 5L20 12 13 19"/>',
  f2: '<path d="M3 3H16L21 8V21H3Z M7 3V9H15V3 M7 21V14H17V21"/>',
  f12: '<circle cx="12" cy="12" r="7.4" stroke-width="2.3"/><circle cx="12" cy="12" r="2.7"/>' +
    '<path stroke-width="3" d="M12 2V4 M12 20V22 M2 12H4 M20 12H22 M5 5L7 7 M17 17L19 19 M5 19L7 17 M17 7L19 5"/>',
};

// The 405 x 1032 side bars are scaled uniformly by DOSBox. Match hit rows
// exactly even where the number of rows does not divide the texture height.
const HT = Math.round(1032 * W / 405);
const env = await Bun.file(new URL("../dosbox.env", import.meta.url)).text();
const spec = env.match(/^DOSBOX_TOUCH_BUTTONS=(.*)$/m)?.[1]?.trim();
if (!spec || spec.split("|").length !== 2) throw Error("DOSBOX_TOUCH_BUTTONS fehlt oder ist ungültig");
const tones = {
  "": ["#1f1f1f", "#323232", "#cfcfcf"],
  "-pressed": ["#6f6f6f", "#949494", "#ffffff"],
  "-active": ["#c2c2c2", "#ededed", "#151515"],
};
for (const [side, list] of spec.split("|").entries()) {
  const keys = list.split(",").map(k => k.trim());
  // Keep the notch clear on the left and leave room for the rounded corners.
  const x = side === 0 ? 120 : 30, end = side === 0 ? W - 30 : W - 80;
  const cx = (x + end) / 2;
  for (const [suffix, [bg, border, ink]] of Object.entries(tones)) {
    const shapes = ['<rect width="100%" height="100%" fill="black"/>'];
    for (let i = 0; i < keys.length; i++) {
      const key = keys[i];
      const y = Math.floor(i * HT / keys.length);
      if (key === "pad") {
        while (keys[i + 1] === "pad") ++i;
        const h = Math.floor((i + 1) * HT / keys.length) - y;
        // A square centred in the three rows, aligned with the key edges.
        // SDL draws the moving thumb over the pad.
        const size = Math.min(end - x, h - 16);
        shapes.push(`<rect x="${cx-size/2}" y="${y+(h-size)/2}" width="${size}" height="${size}" rx="12" fill="#1f1f1f" stroke="#323232" stroke-width="2"/>`);
        continue;
      }
      const h = Math.floor((i + 1) * HT / keys.length) - y;
      const symbol = key === "p" && suffix === "-active" ? "play" : key;
      if (!Object.hasOwn(icons, symbol)) throw Error(`Kein Symbol für ${key}`);
      const scale = Math.min(3.2, (h - 30) / 32);
      shapes.push(`<rect x="${x}" y="${y + 8}" width="${end - x}" height="${h - 16}" rx="12" fill="${bg}" stroke="${border}" stroke-width="2"/>`,
        `<g transform="translate(${cx} ${y + h/2}) scale(${scale}) translate(-12 -12)" color="${ink}" stroke="${ink}" fill="none" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${icons[symbol]}</g>`);
    }
    const name = `${side === 0 ? "left" : "right"}-touch${suffix}`;
    render(name, `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${HT}">\n${shapes.join("\n")}\n</svg>\n`);
  }
}
