// node couronne.cjs <dossier LUMA_1JF> [sortie] • pngjs 7
const fs = require('node:fs')
const path = require('node:path')
const { PNG } = require('pngjs')
const preparer = require('./composer.cjs')
const prolonger = require('./nacre.cjs')
const { etendre } = require('./bords.cjs')
const sortie = process.argv[3] || path.join(__dirname, '../../../assets/atlas/nacre/couronne')
const lire = fichier => fs.readFileSync(path.join(process.argv[2], fichier))
const ecrire = (nom, png) => fs.writeFileSync(path.join(sortie, nom + '.png'), PNG.sync.write(png))
const { layers, pads, paths, dimensions_px: [w, h] } = JSON.parse(lire('05-donnees/calques.json'))
const couleurs = new Uint8ClampedArray(w * h * 3)
const composer = preparer(lire, w, h, couleurs)
fs.mkdirSync(sortie, { recursive: true })

// Le décor continue sous les voies amovibles. Leurs ombres passent sous les
// arches et les stèles. Résoudre ces contacts dans chacun des deux états.
const fond = layers.filter(c => c.z < 20)
const ornements = layers.filter(c => c.z > 20 && c.z < 40)
composer(fond, 0, 0, w, h)
const sol = couleurs.slice()
const terrain = composer([...fond, ...ornements], 0, 0, w, h)
ecrire('terrain', prolonger(terrain, PNG.sync.read(lire(fond[0].file)), 'J'))
ecrire('eau', etendre(PNG.sync.read(lire('04-masques/eau.png'))))

function planche(groupe, largeur, hauteur, px, py) {
  const image = new PNG({ width: 4 * largeur, height: pads.length / 4 * hauteur })
  pads.forEach(({ id, x, y }, i) => {
    const socle = composer(groupe.filter(c => c.id.endsWith('-' + id)), x - px, y - py, largeur, hauteur)
    PNG.bitblt(socle, image, 0, 0, largeur, hauteur, (i % 4) * largeur, Math.floor(i / 4) * hauteur)
  })
  return image
}

const { x, y, w: largeur, h: hauteur } = layers.find(c => c.id === 'routes-vagues')
for (const etat of ['vagues', 'boss']) {
  const pieces = layers.filter(c => c.states.includes(etat))
  couleurs.set(sol)
  const piste = composer(pieces.filter(c => c.z === 20), x, y, largeur, hauteur)
  composer(ornements, 0, 0, w, h)
  for (let j = 0; j < hauteur; j++) {
    for (let i = 0; i < largeur; i++) {
      const p = 4 * (j * largeur + i)
      if (!piste.data[p + 3]) continue
      for (let k = 0; k < 3; k++) piste.data[p + k] = couleurs[3 * ((j + y) * w + i + x) + k]
    }
  }
  ecrire('piste_' + etat, piste)
  const socles = planche(pieces.filter(c => c.z === 41 || c.z === 45), 160, 96, 68, 32)
  const croix = planche(pieces.filter(c => c.z === 50), 40, 32, 20, 16)
  for (const [id, gauche, haut, l, h] of [['A', 200, 386, 160, 128], ['B', 1312, 386, 160, 128], ['Boss', 656, 0, 360, 280]]) {
    const groupe = pieces.filter(c => c.z >= 60 && (c.id.startsWith('portail-' + id + '-') ||
      (id === 'Boss' && (c.z === 61 || c.z === 62))))
    ecrire('portail_' + id + '_' + etat, composer(groupe, gauche, haut, l, h))
  }
  const serre = composer(pieces.filter(c => c.z >= 83), 718, 622, 233, 158)
  // Les ombres des socles et le seuil du dôme touchent les embranchements.
  ecrire('socles_' + etat, socles)
  ecrire('serre_' + etat, serre)
  ecrire('croix', croix)
  const modele = PNG.sync.read(lire('06-variantes/' + etat + '.png'))
  for (let i = 0; i < couleurs.length; i++) {
    if (couleurs[i] !== modele.data[i + Math.floor(i / 3)]) throw Error(etat + ' • écart au pixel ' + Math.floor(i / 3))
  }
}

// Abscisse curviligne par pixel, normalisée sur chaque parcours dans le sens
// de la marche. R et A pour la progression et la distance à l'axe des
// affluents, V et B pour la voie royale. Import linéaire sans mipmaps.
const flux = new PNG({ width: largeur, height: hauteur })
flux.data.fill(255)
for (const canal of [0, 1]) {
  const distances = new Float32Array(largeur * hauteur).fill(Infinity)
  for (const voie of paths.filter(p => (p.id === 'Boss') === Boolean(canal))) {
    const points = voie.path_px
    let parcours = 0
    for (let n = 1; n < points.length; n++) {
      const a = points[n - 1][0] - x, b = points[n - 1][1] - y
      const u = points[n][0] - x, v = points[n][1] - y
      const dx = u - a, dy = v - b, d = Math.hypot(dx, dy)
      if (!d) continue
      const finX = Math.min(largeur, Math.max(a, u) + 60), finY = Math.min(hauteur, Math.max(b, v) + 60)
      for (let j = Math.max(0, Math.floor(Math.min(b, v) - 60)); j < finY; j++) {
        for (let i = Math.max(0, Math.floor(Math.min(a, u) - 60)); i < finX; i++) {
          const index = j * largeur + i
          const t = Math.max(0, Math.min(1, ((i - a) * dx + (j - b) * dy) / (d * d)))
          const r = (i - a - t * dx) ** 2 + (j - b - t * dy) ** 2
          if (r >= distances[index]) continue
          distances[index] = r
          flux.data[4 * index + canal] = Math.round(255 * (parcours + t * d) / voie.length_px)
          flux.data[4 * index + 3 - canal] = Math.min(255, Math.round(4 * Math.sqrt(r)))
        }
      }
      parcours += d
    }
  }
}
ecrire('flux', flux)
