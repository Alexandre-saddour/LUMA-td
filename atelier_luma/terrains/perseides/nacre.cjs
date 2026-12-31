// node nacre.cjs <dossier contenant LUMA_1G, LUMA_1H et LUMA_1I> [sortie]
// pngjs 7. Le jeu ne lit ni les manifestes, ni les PNG de comparaison.
const fs = require('node:fs')
const path = require('node:path')
const { PNG } = require('pngjs')
const preparer = require('./composer.cjs')
const { etendre, couleur, meler, transition, dx, dy } = require('./bords.cjs')

// Continuer les strates au-delà du format de l'auteur. À l'horizon, limiter
// la profondeur de prélèvement pour ne pas répéter les astres et les bâtiments.
function prolonger(terrain, ciel, carte) {
  const cadre = etendre(terrain)
  const w = terrain.width, h = terrain.height
  for (let y = -dy; y < h + dy; y++) {
    for (let x = -dx; x < w + dx; x++) {
      if (x >= 0 && x < w && y >= 0 && y < h) continue
      const p = ((y + dy) * cadre.width + x + dx) * 4
      const d = Math.max(-x, x - w + 1, 0)
      const u = meler(18 * (1 - Math.exp(-d / 18)), .61 * d + 6 * Math.sin(d / 32), transition((y - 176) / 80))
      const sx = d === 0 ? x : x < 0 ? u : w - 1 - u
      const sy = y + Math.min(d, 104) * .28 * Math.sin(y / 65 + d / 170)
      const bas = Math.max(0, sy - h + 1)
      for (let c = 0; c < 3; c++) {
        let valeur
        if (y < 0) {
          const fond = couleur(ciel, (x + w + Math.floor(-y / 55) * 387) % w, -y % 55, c)
          if (carte === 'J') {
            // Le bord supérieur coupe l'astre en plein disque. Prolonger la
            // courbure de ses fragments derrière le compteur de vagues.
            const rayon = 1 + .0036 * y - .000017 * y * y
            const sommet = couleur(terrain, 836 + (x - 836) / rayon, -y * .22, c)
            valeur = meler(sommet, fond, transition((-y - 46) / 110))
          } else {
            const inclinaison = carte === 'I' ? 1.5 : 4.2
            valeur = meler(couleur(terrain, x + y * inclinaison, 0, c), fond, transition(-y / 45))
          }
          // La calotte de Saturne dépasse d'une dizaine de pixels au nord.
          if (carte === 'G' && x < 450) {
            const rayon = 66 * Math.sqrt(Math.max(0, 1 + y / 10))
            valeur = meler(fond, couleur(terrain, x + y * 1.7, 0, c), transition((rayon + 1 - Math.abs(x - 250)) / 2))
          }
        } else {
          valeur = couleur(terrain, sx + bas * .22, sy - 1.6 * bas, c)
        }
        cadre.data[p + c] = Math.round(valeur * (1 - .15 * transition(Math.max(d / dx, bas / dy))))
      }
      cadre.data[p + 3] = 255
    }
  }
  return cadre
}

function compiler(carte, nom) {
  const source = path.join(process.argv[2], 'LUMA_1' + carte)
  const sortie = path.join(process.argv[3] || path.join(__dirname, '../../../assets/atlas/nacre'), nom)
  const lire = fichier => fs.readFileSync(path.join(source, fichier))
  const ecrire = (id, png) => fs.writeFileSync(path.join(sortie, id + '.png'), PNG.sync.write(png))
  const { layers, pads, paths, crossings, dimensions_px: [w, h] } = JSON.parse(lire('05-donnees/calques.json'))
  const pieces = layers.filter(c => c.visible_game)
  // Les trois exports 1G–1I arrondissent après chaque superposition, y compris
  // au contact entre l'ombre du disque et l'appui rocheux. Garder l'ordre du manifeste.
  const couleurs = new Uint8ClampedArray(w * h * 3)
  const composer = preparer(lire, w, h, couleurs)
  fs.mkdirSync(sortie, { recursive: true })
  function sprite(id, groupe) {
    const x = Math.min(...groupe.map(c => c.x)), y = Math.min(...groupe.map(c => c.y))
    const largeur = Math.max(...groupe.map(c => c.x + c.w)) - x
    const hauteur = Math.max(...groupe.map(c => c.y + c.h)) - y
    ecrire(id, composer(groupe, x, y, largeur, hauteur))
  }
  function planche(id, groupe, largeur, hauteur, px, py) {
    const image = new PNG({ width: 4 * largeur, height: pads.length / 4 * hauteur })
    pads.forEach(({ id, x, y }, i) => {
      const socle = composer(groupe.filter(c => c.id.endsWith('-' + id)), x - px, y - py, largeur, hauteur)
      PNG.bitblt(socle, image, 0, 0, largeur, hauteur, (i % 4) * largeur, Math.floor(i / 4) * hauteur)
    })
    ecrire(id, image)
  }

  const supports = pieces.filter(c => /^(ombre-socle|appui|contact|socle)-/.test(c.id))
  const piste = pieces.filter(c => c.z >= 31 && c.z <= 35)
  const fond = pieces.filter(c => c.z < 45 && !supports.includes(c) && !piste.includes(c))
  const terrain = composer(fond, 0, 0, w, h)
  ecrire('terrain', prolonger(terrain, PNG.sync.read(lire(fond[0].file)), carte))
  ecrire('eau', etendre(PNG.sync.read(lire('04-masques/eau.png'))))
  sprite('piste', piste)
  planche('socles', supports, 160, 96, 68, 32)
  planche('croix', pieces.filter(c => c.z === 50), 40, 32, 20, 16)

  // Le tablier répète la couleur de la piste haute, avec sa propre découpe
  // alpha pour occulter seulement les créatures en contrebas.
  for (const { overlay, top, under } of crossings) {
    if (top !== 'B' || under !== 'A') throw Error('Vérifier la profondeur des deux voies')
    const pont = pieces.find(c => c.id === overlay)
    const tablier = PNG.sync.read(lire(pont.file))
    // Au zoom, le filtre bilinéaire échantillonne aussi les pixels transparents.
    // Continuer la couleur de la piste derrière le masque évite un liseré sombre.
    for (let j = 0; j < pont.h; j++) {
      for (let i = 0; i < pont.w; i++) {
        const p = 4 * (j * pont.w + i)
        const q = 3 * ((pont.y + j) * w + pont.x + i)
        for (let c = 0; c < 3; c++) tablier.data[p + c] = couleurs[q + c]
      }
    }
    ecrire(overlay, tablier)
  }
  for (const { id } of paths) {
    sprite('portail_' + id, pieces.filter(c => c.z >= 81 && c.id.startsWith('portail-' + id + '-')))
  }
  sprite('serre', pieces.filter(c => c.z >= 83))

  const modele = PNG.sync.read(lire('06-variantes/carte-modifiable.png'))
  for (let i = 0; i < couleurs.length; i++) {
    if (couleurs[i] !== modele.data[i + Math.floor(i / 3)]) throw Error(nom + ' • écart au pixel ' + Math.floor(i / 3))
  }
}

module.exports = prolonger
if (require.main === module) {
  compiler('G', 'spirale')
  compiler('H', 'orbites')
  compiler('I', 'detroit')
}
