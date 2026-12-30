// node tracer.cjs source.json [indices à conserver, séparés par des virgules]
// Un axe échantillonné dans le sens du jeu. Aucune modification de la scène.
const fs = require('node:fs')
const sub = (a, b) => [a[0] - b[0], a[1] - b[1]]
const mul = (a, k) => [a[0] * k, a[1] * k]
const dot = (a, b) => a[0] * b[0] + a[1] * b[1]
const norm = v => Math.hypot(...v)
const add = (...terms) => terms.reduce(([x, y], [u, v]) => [x + u, y + v])
const pair = v => Array.isArray(v) && v.length === 2 && v.every(Number.isFinite)
const tolerance = 0.15 // pixels de la source, aux points relevés

function tracer({ dimensions_px: size, path_px: path, pads_px: pads = [] }, anchors) {
  if (!pair(size) || size.some(v => v <= 0) || !Array.isArray(path) || path.length < 2 ||
      !path.every(pair) || !Array.isArray(pads) || !pads.every(pair)) {
    throw Error('Vérifier dimensions_px, path_px et pads_px. Chaque point doit être une paire [x, y].')
  }
  const last = path.length - 1
  const indices = [0, ...anchors, last]
  if (indices.some((v, i) => !Number.isInteger(v) || (i && v <= indices[i - 1]))) {
    throw Error('Indiquer des indices intérieurs strictement croissants.')
  }
  const tangent = path.map((p, i) => {
    const d = sub(path[Math.min(last, i + 1)], path[Math.max(0, i - 1)])
    if (norm(d) === 0 || (i && !norm(sub(p, path[i - 1])))) throw Error('Axe dégénéré au point ' + i)
    return mul(d, 1 / norm(d))
  })
  const knots = []
  let maxError = 0

  // Les tangentes communes gardent les raccords lisses. Ajuster les deux
  // longueurs de poignée par moindres carrés, puis reprojeter les relevés.
  function fit(a, b) {
    const A = path[a], B = path[b], u = tangent[a], v = mul(tangent[b], -1)
    const t = Array.from({ length: b - a + 1 }, (_, i) => i / (b - a))
    let out, incoming, error, pivot
    for (let pass = 0; pass < 10; pass++) {
      let xx = 0, xy = 0, yy = 0, xw = 0, yw = 0
      for (let i = 1; i < b - a; i++) {
        const m = t[i], n = 1 - m
        const x = mul(u, 3 * n * n * m), y = mul(v, 3 * n * m * m)
        const w = sub(path[a + i], add(mul(A, n * n * (1 + 2 * m)), mul(B, m * m * (1 + 2 * n))))
        xx += dot(x, x)
        xy += dot(x, y)
        yy += dot(y, y)
        xw += dot(x, w)
        yw += dot(y, w)
      }
      const det = xx * yy - xy * xy
      const fallback = norm(sub(A, B)) / 3
      out = mul(u, det > 1e-10 ? (yy * xw - xy * yw) / det : fallback)
      incoming = mul(v, det > 1e-10 ? (xx * yw - xy * xw) / det : fallback)
      const C = add(A, out), D = add(B, incoming)
      error = 0
      for (let i = 1; i < b - a; i++) {
        const m = t[i], n = 1 - m
        const w = sub(path[a + i], add(mul(A, n ** 3), mul(C, 3 * n * n * m), mul(D, 3 * n * m * m), mul(B, m ** 3)))
        const g = add(mul(out, 3 * n * n), mul(sub(D, C), 6 * n * m), mul(incoming, -3 * m * m))
        if (dot(g, g) > 0) t[i] = Math.max(t[i - 1], Math.min(t[i + 1], m + dot(w, g) / dot(g, g)))
        const distance = norm(w)
        if (distance > error) {
          error = distance
          pivot = a + i
        }
      }
    }
    if (b - a > 1 && (error > tolerance || dot(out, u) <= 0 || dot(incoming, v) <= 0)) {
      const margin = b - a > 4 ? 2 : 1
      const split = Math.max(a + margin, Math.min(b - margin, pivot ?? Math.floor((a + b) / 2)))
      fit(a, split)
      fit(split, b)
      return
    }
    maxError = Math.max(maxError, error)
    knots.push({ index: a, out, incoming })
  }
  for (let i = 1; i < indices.length; i++) fit(indices[i - 1], indices[i])
  knots.push({ index: last, out: [0, 0] })
  const screen = v => v.map((x, i) => Number((x * (i ? 1080 : 1920) / size[i]).toFixed(5)))
  // Godot stocke entrée relative, sortie relative, puis position absolue.
  return {
    indices: knots.map(k => k.index),
    ecart_max_px: maxError,
    point_count: knots.length,
    points: knots.flatMap((k, i) => [
      ...screen(i ? knots[i - 1].incoming : [0, 0]), ...screen(k.out), ...screen(path[k.index])
    ]),
    socles_ecran: pads.map(screen)
  }
}

try {
  const anchors = process.argv[3] ? process.argv[3].split(',').map(Number) : []
  console.log(JSON.stringify(tracer(JSON.parse(fs.readFileSync(process.argv[2], 'utf8')), anchors)))
} catch (error) {
  console.error(error.message)
  process.exitCode = 1
}
