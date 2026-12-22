// Plan de travail en pixels de la référence. Le précalcul n'ouvre aucune image.
// Les calques transparents sont dessinés en double définition pour le zoom.
const { createCanvas, Path2D } = require('@napi-rs/canvas')
const fs = require('node:fs')
const path = require('node:path')
const echelle = 2
let c
function debut(calques,nom, x, y, w, h) {
  calques[nom] = [x, y, w, h]
  c = createCanvas(w * echelle, h * echelle).getContext('2d')
  c.scale(echelle, echelle)
  c.translate(-x, -y)
  c.lineCap = c.lineJoin = 'round'
}
function fin(dossier,nom) {
  fs.writeFileSync(path.join(dossier, nom + '.png'), c.canvas.toBuffer('image/png'))
}
function tracer(s) {
  if (s instanceof Path2D) return s
  if (typeof s === 'string') return new Path2D(s)
  let p = new Path2D()
  p.moveTo(s[0][0], s[0][1])
  for (let i=1; i<s.length; ++i) p.lineTo(s[i][0], s[i][1])
  return p
}
function groupe(fn) { c.save(); fn(c); c.restore() }
function masque(s, fn) { groupe(() => { c.clip(tracer(s)); fn(c) }) }
function ton(t) { return typeof t === 'string' && !t.startsWith('#') ? '#'+t : t }
function voie(g, couleurs) {
  couleurs.forEach((v,i) => {
    if (Array.isArray(v)) g.addColorStop(v[0],ton(v[1]))
    else g.addColorStop(i / (couleurs.length-1),ton(v))
  })
  return g
}
function gradient(x,y,X,Y,...couleurs) {
  return voie(c.createLinearGradient(x,y,X,Y),couleurs)
}
function v(y,Y,...couleurs) { return gradient(0,y,0,Y,...couleurs) }
function h(x,X,...couleurs) { return gradient(x,0,X,0,...couleurs) }
function forme(s,t,op=1) {
  c.globalAlpha = op
  c.fillStyle = ton(t)
  c.fill(tracer(s))
  c.globalAlpha = 1
}
function ligne(s,t,ep=1,op=1) {
  c.globalAlpha = op
  c.strokeStyle = ton(t)
  c.lineWidth = ep
  c.stroke(tracer(s))
  c.globalAlpha = 1
}
function flou(px,fn) {
  groupe(() => { c.filter = 'blur('+px*echelle+'px)'; fn(c) })
}
function ovale(x,y,w,b,t,op=1) {
  let p = new Path2D()
  p.ellipse(x,y,w,b,0,0,2*Math.PI)
  forme(p,t,op)
}
function lumiere(x,y,w,b,t,op=1,plein=.05) {
  groupe(() => {
    c.translate(x,y)
    c.scale(w,b)
    let g=c.createRadialGradient(0,0,0,0,0,1)
    g.addColorStop(plein,ton(t))
    g.addColorStop(1,ton(t.slice(0,6)+'00'))
    ovale(0,0,1,1,g,op)
  })
}
function plans(liste) {
  for (const [t,s,op] of liste) forme(s,t,op)
}
function cuire(dossier,recettes) {
  const calques = {}
  fs.mkdirSync(dossier,{recursive:true})
  for (const [nom,[cadre,peindre]] of Object.entries(recettes)) {
    debut(calques,nom,...cadre)
    peindre()
    fin(dossier,nom)
  }
  fs.writeFileSync(path.join(dossier,'cadres.json'),JSON.stringify(calques,null,2)+'\n')
}
module.exports={cuire,tracer,groupe,masque,gradient,v,h,forme,ligne,flou,ovale,lumiere,plans,Path2D}

// Petites variations de teinte dans la roche, avec la même inclinaison
// que les grands pans. Leur disposition est reproductible.
function patine(x,y,X,Y,pas,op) {
  let n=137+x+y
  const r=()=>{n=(Math.imul(n,1664525)+1013904223)>>>0;return n/4294967296}
  for(let i=0;i<6*(X-x)*(Y-y)/(pas*pas);i++){
    const u=x+r()*(X-x),t=y+r()*(Y-y)
    const a=pas*(.18+r()*.84),b=a*(.13+r()*.28),teinte=r()<.45?'e19bcf':'0e104e'
    forme([[u-a*.9,t-b*.18],[u-a*.17,t-b*.51],[u,t-b*.46],[u+a*.71,t-b*.2],[u+a*.97,t+.05*b],[u+a*.26,t+b*.65],[u,t+b*.54]],gradient(u-.83*a,t-.5*b,u+.62*a,t+b*.12,teinte+'00',teinte,teinte+'00'),op*(.41+.6*r()))
  }
}
module.exports.patine=patine
