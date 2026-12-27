const outils = require('../../../commun/pinceaux.cjs')
function poser(x,y,k,dessin,ky=k,angle=0) {
  outils.groupe(c=>{
    c.translate(x,y)
    c.rotate(angle)
    c.scale(k,ky)
    dessin()
  })
}
module.exports={...outils,poser}
