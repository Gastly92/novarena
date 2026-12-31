// Bake a common skin palette into both expression cells. Preserve
// high-value accents, the dark ink and the gold of the eyes.
const fs = require('node:fs')
const data = fs.readFileSync(0)
if (data.length !== 768 * 384 * 4) throw Error('wrong paint size')
function smooth(a, b, x) {
  const t = Math.max(0, Math.min(1, (x - a) / (b - a)))
  return t * t * (3 - 2 * t)
}
for (let i = 0; i < data.length; i += 4) {
  const r = data[i], g = data[i+1], b = data[i+2]
  const v = Math.floor(i / 3072) / 384
  const cheek = smooth(.22, .54, v) * (1 - smooth(.79, .96, v))
  const mask = smooth(28, 62, r) * (1 - smooth(122, 180, r)) *
    (1 - smooth(12, 37, g - b))
  const light = mask * (.18 + .735 * cheek + .38 * smooth(.69, .805, v))
  data[i]   = Math.round(r + light * 16)
  data[i+1] = Math.round(g + light * 12)
  data[i+2] = Math.round(b + light * 13)
}
process.stdout.write(data)
