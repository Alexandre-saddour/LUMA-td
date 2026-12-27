const outils = require('../../../commun/pinceaux.cjs')
function poser(x,y,k,dessin,ky=k,angle=0) {
  outils.groupe(c=>{
    c.translate(x,y)
    c.rotate(angle)
    c.scale(k,ky)
    dessin()
  })
}
function halo(x,y,rx,ry,couleurs) {
  poser(x,y,1,()=>{
    outils.groupe(c=>{
      c.scale(rx,ry)
      const g=c.createRadialGradient(0,0,0,0,0,1)
      for(const [t,col] of couleurs)g.addColorStop(t,'#'+col)
      outils.ovale(0,0,1,1,g)
    })
  })
}
module.exports={...outils,poser,halo}
