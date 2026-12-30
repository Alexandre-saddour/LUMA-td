// node atelier_luma/terrains/perseides/calculer.cjs <dossier LUMA_1D> [sortie]
// Le pack de l'auteur et pngjs 7 ne servent qu'à la compilation des textures.
const fs = require('node:fs')
const path = require('node:path')
const { PNG } = require('pngjs')

const source = process.argv[2]
const sortie = process.argv[3] || path.join(__dirname, '../../../assets/atlas/nacre/perseides')
const lire = nom => fs.readFileSync(path.join(source, nom))
const { layers, pads, dimensions_px } = JSON.parse(lire('05-donnees/calques.json'))
const [largeur, hauteur] = dimensions_px
const calques = layers.filter(c => c.file.startsWith('03-sprites/')).sort((a, b) => a.z - b.z)
if (calques.length !== 67 || pads.length !== 8 || largeur !== 1672 || hauteur !== 941) {
  throw Error('Pack 1D incomplet ou de dimensions différentes')
}
fs.mkdirSync(sortie, { recursive: true })
const ecrire = (nom, image) => fs.writeFileSync(path.join(sortie, nom + '.png'), PNG.sync.write(image))
const groupe = (debut, fin) => calques.filter(c => c.z >= debut && c.z <= fin)

// L'anticrénelage et les ombres translucides dépendent du sol à cet endroit.
// Résoudre leur couleur au format natif, sans arrondis intermédiaires du GPU.
// Chaque sprite ne conserve que son empreinte et un pixel de raccord.
const couleurs = new Float64Array(largeur * hauteur * 3)
const objets = new Uint8Array(largeur * hauteur)
function composer(pieces, x, y, w, h) {
  const masque = new Uint8Array(w * h)
  for (const piece of pieces) {
    const { data, width, height } = PNG.sync.read(lire(piece.file))
    const dx = piece.x - x, dy = piece.y - y
    if (dx < 0 || dy < 0 || dx + width > w || dy + height > h) throw Error(piece.id)
    for (let j = 0; j < height; j++) {
      for (let i = 0; i < width; i++) {
        const a = (j * width + i) * 4
        const alpha = data[a + 3] / 255
        if (!alpha) continue
        const b = ((piece.y + j) * largeur + piece.x + i) * 3
        for (let k = 0; k < 3; k++) couleurs[b + k] += (data[a + k] - couleurs[b + k]) * alpha
        masque[(dy + j) * w + dx + i] = 1
      }
    }
  }
  const image = new PNG({ width: w, height: h })
  for (let j = 0; j < h; j++) {
    for (let i = 0; i < w; i++) {
      const p = j * w + i
      if (!masque[p] && !masque[p - w] && !masque[p + w] &&
          !(i && masque[p - 1]) && !(i + 1 < w && masque[p + 1])) continue
      const b = ((y + j) * largeur + x + i) * 3
      if (pieces[0].z >= 27) objets[b / 3] = 1
      for (let k = 0; k < 3; k++) image.data[p * 4 + k] = Math.round(couleurs[b + k])
      image.data[p * 4 + 3] = 255
    }
  }
  return image
}

function sprite(nom, pieces) {
  const x = Math.min(...pieces.map(c => c.x)), y = Math.min(...pieces.map(c => c.y))
  const w = Math.max(...pieces.map(c => c.x + c.w)) - x
  const h = Math.max(...pieces.map(c => c.y + c.h)) - y
  ecrire(nom, composer(pieces, x, y, w, h))
}

// Le raccord du pack (26) passe après les eaux, mais sous la lune et les météores.
const terrain = composer([...groupe(1, 3), ...groupe(12, 26), ...groupe(5, 11)], 0, 0, largeur, hauteur)
sprite('expedition', groupe(27, 31))
sprite('piste', groupe(35, 35))

// La tour conserve le support et son ombre. Seule la croix disparaît à l'achat.
function planche(nom, pieces, w, h, px, py) {
  const image = new PNG({ width: 4 * w, height: 2 * h })
  pads.forEach(({ id, x, y }, i) => {
    const caseSocle = composer(pieces.filter(c => c.id.endsWith('-' + id)), x - px, y - py, w, h)
    PNG.bitblt(caseSocle, image, 0, 0, w, h, (i % 4) * w, Math.floor(i / 4) * h)
  })
  ecrire(nom, image)
}
planche('socles', groupe(40, 57), 256, 144, 128, 24)
planche('croix', groupe(60, 67), 40, 32, 20, 16)
sprite('ombre_portail', groupe(69, 70))
sprite('ombre_serre', groupe(71, 71))
sprite('serre', groupe(72, 74))
sprite('portail', groupe(75, 76))
sprite('roches', groupe(85, 90))

// Les marges prolongent les plans de la carte, sans changer l'aire jouable.
const { panorama, etendre } = require('./bords.cjs')
const scene = new PNG({ width: largeur, height: hauteur })
for (let p = 0; p < largeur * hauteur; p++) {
  for (let k = 0; k < 3; k++) scene.data[p * 4 + k] = Math.round(couleurs[p * 3 + k])
}
const sol = PNG.sync.read(lire('06-variantes/terrain-sans-objets.png'))
const ciel = PNG.sync.read(lire('03-sprites/ciel/champ-etoile.png'))

// Le calque 26 garde des traces des objets. Sous leur empreinte opaque,
// reprendre le terrain nu en prolongeant la teinte des environs immédiats.
// Les sommes cumulées donnent la correction moyenne sans lisser la roche.
const pas = largeur + 1
const somme = new Int32Array(pas * (hauteur + 1))
const poids = new Int32Array(somme.length)
for (let k = 0; k < 3; k++) {
  for (let p = 0; p < objets.length; p++) {
    const i = p + Math.floor(p / largeur)
    const j = p * 4 + k
    const teinte = Math.min(20, Math.max(-20, terrain.data[j] - sol.data[j]))
    somme[i + pas + 1] = somme[i + pas] + somme[i + 1] - somme[i] + (objets[p] ? 0 : teinte)
    poids[i + pas + 1] = poids[i + pas] + poids[i + 1] - poids[i] + (objets[p] ? 0 : 1)
  }
  for (let p = 0; p < objets.length; p++) {
    if (!objets[p]) continue
    const x = p % largeur, y = Math.floor(p / largeur)
    const g = Math.max(0, x - 40), d = Math.min(largeur, x + 41)
    const h = Math.max(0, y - 40) * pas, b = Math.min(hauteur, y + 41) * pas
    const total = t => t[b + d] - t[b + g] - t[h + d] + t[h + g]
    const i = p * 4 + k
    const valeur = sol.data[i] + total(somme) / Math.max(64, total(poids))
    terrain.data[i] = Math.min(255, Math.max(0, Math.round(valeur)))
  }
}
ecrire('terrain', panorama(terrain, sol, ciel, scene))
ecrire('eau', etendre(PNG.sync.read(lire('04-masques/eau.png'))))
