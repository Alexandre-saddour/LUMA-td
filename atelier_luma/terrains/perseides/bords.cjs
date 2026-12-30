// Hors du cadre 16:9 seulement. Continuer les strates sans répéter la route,
// les socles, la serre ou le rover. Les coordonnées sont celles du pack 1D.
const { PNG } = require('pngjs')
const dx = 320, dy = 160
const borne = (x, max) => Math.min(max, Math.max(0, x))
function transition(t) {
  t = borne(t, 1)
  return t * t * (3 - 2 * t)
}
const meler = (a, b, t) => a + (b - a) * t

function etendre(image) {
  const cadre = new PNG({ width: image.width + 2 * dx, height: image.height + 2 * dy })
  PNG.bitblt(image, cadre, 0, 0, image.width, image.height, dx, dy)
  return cadre
}

function couleur(image, x, y, canal) {
  x = borne(x, image.width - 1)
  y = borne(y, image.height - 1)
  const i = Math.floor(x), j = Math.floor(y)
  const p = (j * image.width + i) * 4 + canal
  const pas = j < image.height - 1 ? image.width * 4 : 0
  const q = i < image.width - 1 ? 4 : 0
  const pixels = image.data
  return meler(meler(pixels[p], pixels[p + q], x - i),
    meler(pixels[p + pas], pixels[p + pas + q], x - i), y - j)
}

function panorama(terrain, sol, ciel, scene) {
  const cadre = etendre(terrain)
  const w = terrain.width, h = terrain.height
  for (let y = -dy; y < h + dy; y++) {
    for (let x = -dx; x < w + dx; x++) {
      if (x >= 0 && x < w && y >= 0 && y < h) continue
      const p = ((y + dy) * cadre.width + x + dx) * 4
      const d = Math.max(-x, x - w + 1, 0)
      const gauche = x < 0
      // Les plans se décalent davantage au premier plan qu'à l'horizon.
      const relief = Math.min(d, 90) * (gauche ? -.32 : .19)
      const u = d * (gauche ? .73 : .55) + 10 * Math.sin(d / 32)
      // Garder le cratère rayonnant unique sur la droite du plateau.
      const est = meler(47 * (1 - Math.exp(-u / 47)), u, transition((y - 128) / 140))
      const sx = d === 0 ? x : gauche ? u : w - 1 - est
      const sy = y + relief * Math.sin(y / 58) + d * Math.sin(d / 58) * .06
      const bas = Math.max(0, sy - h + 1)
      const v = sy - 1.65 * bas
      for (let c = 0; c < 3; c++) {
        let valeur
        if (y < 0) {
          // Poursuivre les traînées en diagonale puis les fondre dans le ciel.
          const etoiles = couleur(ciel, (x + w + 337 + Math.floor(-y / 40) * 343) % w, -y % 40, c)
          const origine = x + y * (x < 1050 ? 3.2 : 4.12)
          valeur = meler(couleur(terrain, origine, 0, c), etoiles, transition(-y / 55))
        } else {
          valeur = meler(couleur(terrain, sx, v, c), couleur(sol, sx, v, c), transition(d / 52))
          // Deux ombres et le rocher de gauche sont coupés par le cadre.
          if (d && y > 620 && y < 746) {
            const tranche = y - Math.min(42, d) * .45
            const bord = couleur(scene, gauche ? 0 : w - 1, tranche, c)
            valeur = meler(bord, valeur, transition(d / 40))
          }
          if (gauche && y > 735) {
            const pente = .32 * Math.min(d, 90) - .16 * Math.max(0, d - 90)
            const bord = couleur(scene, 0, y - pente, c)
            valeur = meler(valeur, bord, transition((y - pente - 735) / 28))
          } else if (y >= h && x < 535) {
            // Prolonger la face sombre de la roche, sans retourner les galets.
            const bord = couleur(scene, x + .62 * (y - h), h - 1, c)
            valeur = meler(bord, valeur, transition((x - 340) / 195))
          }
        }
        cadre.data[p + c] = Math.round(valeur * (1 - .16 * transition(Math.max(d / dx, bas / dy))))
      }
      cadre.data[p + 3] = 255
    }
  }
  return cadre
}

module.exports = { panorama, etendre, couleur, meler, transition, dx, dy }
