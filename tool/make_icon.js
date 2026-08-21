// Generates mininotes launcher icon PNGs without external deps.
// Usage: node tool/make_icon.js
const zlib = require('zlib');
const fs = require('fs');
const path = require('path');

const S = 1024;
const BG = [10, 14, 18];
const ACCENT = [61, 240, 138];
const ACCENT_DIM = [35, 160, 92];

function makeCanvas() {
  return { px: Buffer.alloc(S * S * 4) };
}

function blend(c, x, y, rgb, a = 255) {
  if (x < 0 || y < 0 || x >= S || y >= S) return;
  const i = (y * S + x) * 4;
  const na = a / 255;
  c.px[i] = Math.round(rgb[0] * na + c.px[i] * (1 - na));
  c.px[i + 1] = Math.round(rgb[1] * na + c.px[i + 1] * (1 - na));
  c.px[i + 2] = Math.round(rgb[2] * na + c.px[i + 2] * (1 - na));
  c.px[i + 3] = 255;
}

function fillRect(c, x0, y0, x1, y1, rgb, a = 255) {
  for (let y = Math.round(y0); y <= Math.round(y1); y++)
    for (let x = Math.round(x0); x <= Math.round(x1); x++) blend(c, x, y, rgb, a);
}

function thickLine(c, x0, y0, x1, y1, t, rgb) {
  const steps = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) * 2;
  const r = t / 2;
  for (let i = 0; i <= steps; i++) {
    const x = x0 + ((x1 - x0) * i) / steps;
    const y = y0 + ((y1 - y0) * i) / steps;
    fillRect(c, x - r, y - r, x + r, y + r, rgb);
  }
}

function drawGlyph(c, scale = 1, cx = S / 2, cy = S / 2) {
  // ">_" drawn relative to a 1024 design grid, scaled about the center.
  const rel = (v, base) => cx + (v - base) * scale;
  const x0 = rel(340, 512), yTop = rel(330, 512), yBot = rel(694, 512);
  const xMid = rel(545, 512), yMid = rel(512, 512);
  const t = 58 * scale;
  thickLine(c, x0, yTop, xMid, yMid, t, ACCENT);
  thickLine(c, xMid, yMid, x0, yBot, t, ACCENT);
  fillRect(c, rel(615, 512), rel(636, 512), rel(806, 512), rel(694, 512), ACCENT);
}

function scanlines(c) {
  for (let y = 0; y < S; y += 6) fillRect(c, 0, y, S - 1, y, [255, 255, 255], 7);
}

function border(c, inset, t, rgb) {
  fillRect(c, inset, inset, S - 1 - inset, inset + t - 1, rgb);
  fillRect(c, inset, S - 1 - inset - t + 1, S - 1 - inset, S - 1 - inset, rgb);
  fillRect(c, inset, inset, inset + t - 1, S - 1 - inset, rgb);
  fillRect(c, S - 1 - inset - t + 1, inset, S - 1 - inset, S - 1 - inset, rgb);
}

// --- PNG encoding -----------------------------------------------------
function crc32(buf) {
  let table = crc32.table;
  if (!table) {
    table = crc32.table = new Int32Array(256);
    for (let n = 0; n < 256; n++) {
      let v = n;
      for (let k = 0; k < 8; k++) v = v & 1 ? 0xedb88320 ^ (v >>> 1) : v >>> 1;
      table[n] = v;
    }
  }
  let c = -1;
  for (let i = 0; i < buf.length; i++) c = table[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ -1) >>> 0;
}

function chunk(type, data) {
  const out = Buffer.alloc(8 + data.length + 4);
  out.writeUInt32BE(data.length, 0);
  out.write(type, 4, 'ascii');
  data.copy(out, 8);
  out.writeUInt32BE(crc32(out.subarray(4, 8 + data.length)), 8 + data.length);
  return out;
}

function writePng(c, file) {
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(S, 0);
  ihdr.writeUInt32BE(S, 4);
  ihdr[8] = 8; // bit depth
  ihdr[9] = 6; // RGBA
  const raw = Buffer.alloc(S * (S * 4 + 1));
  for (let y = 0; y < S; y++) {
    raw[y * (S * 4 + 1)] = 0; // filter: none
    c.px.copy(raw, y * (S * 4 + 1) + 1, y * S * 4, (y + 1) * S * 4);
  }
  const png = Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
  fs.writeFileSync(file, png);
  console.log('wrote', file, png.length, 'bytes');
}

const outDir = path.join(__dirname, '..', 'assets', 'icon');
fs.mkdirSync(outDir, { recursive: true });

// Full-bleed icon: bg + border + glyph + scanlines.
const full = makeCanvas();
fillRect(full, 0, 0, S - 1, S - 1, BG);
border(full, 56, 10, ACCENT_DIM);
drawGlyph(full, 1);
scanlines(full);
writePng(full, path.join(outDir, 'icon.png'));

// Adaptive foreground: transparent bg, glyph scaled into the safe zone.
const fg = makeCanvas();
drawGlyph(fg, 0.62);
writePng(fg, path.join(outDir, 'icon_fg.png'));
