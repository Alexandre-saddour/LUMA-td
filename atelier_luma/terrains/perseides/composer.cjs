const { PNG } = require('pngjs')

function preparer(lire, largeur, hauteur, couleurs, objets = null) {
  // L'anticrénelage et les ombres translucides dépendent du sol à cet endroit.
  // Résoudre leur couleur au format natif, sans arrondis intermédiaires du GPU.
  // Chaque sprite ne conserve que son empreinte et un pixel de raccord.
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
        if (objets && pieces[0].z >= 27) objets[b / 3] = 1
        for (let k = 0; k < 3; k++) image.data[p * 4 + k] = Math.round(couleurs[b + k])
        image.data[p * 4 + 3] = 255
      }
    }
    return image
  }
  return composer
}

module.exports = preparer
