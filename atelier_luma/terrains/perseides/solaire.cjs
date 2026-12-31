// node solaire.cjs <dossier contenant LUMA_DS01 et LUMA_DS02> [sortie]
// pngjs 7. Les scènes utilisent les images compilées, sans le pack de travail.
const fs = require('node:fs')
const path = require('node:path')
const { PNG } = require('pngjs')
const preparer = require('./composer.cjs')
const prolonger = require('./nacre.cjs')
const { etendre } = require('./bords.cjs')

function compiler(code, nom) {
  const dossier = path.join(process.argv[2], 'LUMA_' + code)
  const sortie = path.join(process.argv[3] || path.join(__dirname, '../../../assets/atlas/desert'), nom)
  fs.mkdirSync(sortie, { recursive: true })
  const lire = fichier => fs.readFileSync(path.join(dossier, fichier))
  const ecrire = (id, png) => fs.writeFileSync(path.join(sortie, id + '.png'), PNG.sync.write(png))
  const { layers, pads, dimensions_px: [w, h] } = JSON.parse(lire('05-donnees/calques.json'))
  const pieces = layers.filter(c => c.visible_game)
  const couleurs = new Uint8ClampedArray(w * h * 3)
  const composer = preparer(lire, w, h, couleurs)

  function sprite(id, groupe) {
    const x = Math.min(...groupe.map(c => c.x)), y = Math.min(...groupe.map(c => c.y))
    const largeur = Math.max(...groupe.map(c => c.x + c.w)) - x
    const hauteur = Math.max(...groupe.map(c => c.y + c.h)) - y
    ecrire(id, composer(groupe, x, y, largeur, hauteur))
  }

  // Les pivots du pack tombent parfois sur un demi-pixel. Découper à l'entier
  // inférieur et conserver la fraction dans l'offset de chaque sprite Godot.
  function planche(id, groupe, largeur, hauteur, px, py) {
    const image = new PNG({ width: 4 * largeur, height: pads.length / 4 * hauteur })
    pads.forEach(({ id, x, y }, i) => {
      const calques = groupe.filter(c => c.id.endsWith('-' + id))
      const socle = composer(calques, Math.floor(x) - px, Math.floor(y) - py, largeur, hauteur)
      PNG.bitblt(socle, image, 0, 0, largeur, hauteur, (i % 4) * largeur, Math.floor(i / 4) * hauteur)
    })
    ecrire(id, image)
  }

  const rotors = pieces.filter(c => c.id.startsWith('rotor-'))
  // Prolonger seulement le paysage, pour ne pas répéter les ombres des
  // portails et de la serre dans les marges des écrans larges.
  const fond = pieces.filter(c => c.z < 28 && !rotors.includes(c))
  const terrain = composer(fond, 0, 0, w, h)
  ecrire('terrain', prolonger(terrain, PNG.sync.read(lire(fond[0].file)), code))
  for (const rotor of rotors) ecrire(rotor.id, PNG.sync.read(lire(rotor.file)))
  // Au repos, résoudre les contours translucides sur le ciel à la précision du pack.
  if (rotors.length) sprite('pales', rotors)

  // Le masque de la lagune inclut les plaques de sel. Elles doivent rester fixes.
  const eau = PNG.sync.read(lire('04-masques/surface-eau.png'))
  const sel = pieces.find(c => c.id === 'croutes-sel')
  if (sel) {
    const plaque = PNG.sync.read(lire(sel.file))
    for (let y = 0; y < sel.h; y++) {
      for (let x = 0; x < sel.w; x++) {
        if (plaque.data[(y * sel.w + x) * 4 + 3]) eau.data[((sel.y + y) * w + sel.x + x) * 4 + 3] = 0
      }
    }
  }
  ecrire('eau', etendre(eau))
  sprite('piste', pieces.filter(c => c.z >= 28 && c.z <= 35))
  planche('socles', pieces.filter(c => c.z === 41 || c.z === 45), 176, 96, 88, 32)
  planche('croix', pieces.filter(c => c.z === 50), 40, 32, 20, 16)
  for (const id of ['A', 'B']) {
    sprite('portail_' + id, pieces.filter(c => c.group === 'depart' && c.z >= 83 && c.id.endsWith('-' + id)))
  }
  sprite('serre', pieces.filter(c => c.z >= 85))

  const modele = PNG.sync.read(lire('01-reference/LUMA-' + code + '.png'))
  for (let i = 0; i < couleurs.length; i++) {
    if (couleurs[i] !== modele.data[i + Math.floor(i / 3)]) throw Error(nom + ' • écart au pixel ' + Math.floor(i / 3))
  }
}

compiler('DS01', 'salines')
compiler('DS02', 'passe')
