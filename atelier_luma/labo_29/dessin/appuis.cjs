// Contrôle hors jeu de l'assise des tours. Pendant le dessin, tracer en blanc
// les sols horizontaux et en noir les flancs qui les occultent, dans le même ordre.
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {groupe}=require('../../commun/pinceaux.cjs')
const c=createCanvas(1920,1080).getContext('2d')
const segment=q=>({2:'L',4:'Q',6:'C'}[q.length])+q.join(' ')
const fin=p=>p.slice(-2)
function relief(d,haut,bas) {
  let paroi='M'+haut[0].join(' ')+haut.slice(1).map(segment).join('')+'L'+fin(bas.at(-1)).join(' ')
  for(let j=bas.length-1;j>0;j--){
    const controles=bas[j].slice(0,-2)
    if(controles.length===4) controles.push(...controles.splice(0,2))
    paroi+=segment([...controles,...fin(bas[j-1])])
  }
  c.save()
  groupe(ctx=>{
    if(ctx.getTransform().a<0){ c.translate(1920,0); c.scale(-1,1) }
  })
  c.fillStyle='#000'
  c.fill(new Path2D(paroi+'Z'))
  c.fillStyle='#fff'
  c.fill(typeof d==='string'?new Path2D(d):d)
  c.restore()
}
function falaise(d,profil) {
  relief(d,profil.map(q=>q.slice(0,2)),profil.map(q=>q.slice(2,4)))
}
// Surface projetée des tables principales, avant les décors, les voies et
// les socles. On exclut les bandes de l'interface et ses boutons à droite.
function superficie(){
  const {data}=c.getImageData(0,0,1920,1080)
  let pixels=0
  for(let y=90;y<910;y++){
    for(let x=0;x<(y>=660?1800:1920);x++){
      const i=4*(y*1920+x)
      if(data[i]>=125 && data[i+3]>=125)pixels++
    }
  }
  return pixels
}
// La chaussée reste sur le dessus du basalte, sauf à l'aplomb du tablier.
// Rasteriser les Bézier avec leur largeur et leur projection réelles.
function verifierPistes(plan,{traces,ponts}){
  const route=createCanvas(c.canvas.width,c.canvas.height).getContext('2d')
  const {width:w,height:h}=c.canvas
  const sol=c.getImageData(0,0,w,h).data
  route.scale(1,plan.projection)
  route.lineWidth=plan.diametre
  route.lineJoin=route.lineCap='round'
  for(const [i,d] of traces.entries()){
    route.clearRect(0,0,w,h/plan.projection)
    route.stroke(new Path2D(d))
    const pixels=route.getImageData(0,0,w,h).data
    const pont=ponts[i]
    for(let k=0;k<pixels.length;k+=4){
      if(pixels[k+3]<128 || (sol[k]>=128 && sol[k+3]>=128))continue
      const x=(k/4)%w+.5,y=Math.floor(k/4/w)+.5
      const dx=x-pont.x
      if(Math.abs(dx)<=pont.largeur/2 && Math.abs(y-pont.y-dx*pont.pente)<=pont.rayon+1)continue
      throw Error(plan.voies[i].id+' • chaussée hors du sol en '+[x,y])
    }
  }
}

function verifier(plan,mobiles,passages){
  verifierPistes(plan,passages)
  const {socles}=plan
  console.log(superficie()+' px² de dessus de terrain dans le cadre utile')
  const erreurs=[]
  for(const [id,[x,y]] of Object.entries(socles)){
    if(mobiles.includes(id))continue // Ancrage au pic contrôlé dans Godot.
    const impact=[[0,1],[0,6],[0,-4],[-11,1],[11,1],[-8,4],[8,4],[-8,-2],[8,-2]]
    for(const [dx,dy] of impact){
      const couleur=c.getImageData(Math.round(x+dx),Math.round(y+dy),1,1).data
      if(couleur[0]<125||couleur[3]<125){
        erreurs.push(id+' • pied au-dessus d’une paroi ou du vide en '+[Math.round(x+dx),Math.round(y+dy)])
        break
      }
    }
  }
  if(erreurs.length)throw Error(erreurs.join('\n'))
  console.log(Object.keys(socles).length-mobiles.length+' emplacements sur les rives • assises vérifiées')
}
module.exports={relief,falaise,verifier}
