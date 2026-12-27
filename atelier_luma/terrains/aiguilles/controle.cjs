const {createCanvas,Path2D}=require('@napi-rs/canvas')

// Les trois trajectoires fournissent un masque commun, y compris le
// filet sous la piste. Le relief et les sprites sont testés séparément.
function controle(plan,sommet){
  const c=createCanvas(1920,1080).getContext('2d')
  const k=plan.projection
  c.scale(1,k)
  c.lineCap=c.lineJoin='round'
  c.lineWidth=plan.largeur+10
  for(const voie of plan.voies){
    const p=new Path2D()
    p.moveTo(voie[0][0],voie[0][1]/k)
    for(let i=1;i<voie.length;i++){
      const [x,y,a,b]=voie[i],[,,,,u,t]=voie[i-1]
      p.bezierCurveTo(u,t/k,a,b/k,x,y/k)
    }
    c.stroke(p)
    c.translate(0,6)
    c.stroke(p)
    c.translate(0,-6)
  }
  c.resetTransform()
  for(const [x,y] of Object.values(plan.socles)){
    c.beginPath()
    c.ellipse(x,y+3,26,17,0,0,Math.PI*2)
    c.fill()
  }
  const pixels=()=>c.getImageData(0,0,1920,1080).data
  const reserve=pixels()
  const erreurs=new Set()
  c.clearRect(0,0,1920,1080)
  function verifier(nom,forme){
    if(forme)c.fill(new Path2D(forme))
    const calque=pixels()
    for(let i=3;i<reserve.length;i+=4){
      if(reserve[i]>100 && calque[i]>80){
        const p=i>>2
        erreurs.add(nom+' en '+p%1920+', '+Math.floor(p/1920))
        break
      }
    }
    c.clearRect(0,0,1920,1080)
  }
  const dehors=new Path2D(sommet)
  dehors.rect(0,0,1920,1080)
  c.fill(dehors,'evenodd')
  verifier('Hors du plateau')
  function motifs(texture,pieces){
    for(const {nom,cadre:[a,b,w,d],position:[x,y],atlas:[u,t],amplitude=0} of pieces){
      const pix=texture.getContext('2d').getImageData(u*2,t*2,w*2,d*2).data
      for(let i=0;i<4*w*d;i++){
        if((i<2*w || i>=2*w*(2*d-1) || i%(2*w)===0 || i%(2*w)===2*w-1) && pix[i*4+3]>16){
          erreurs.add('Découpe de '+nom+' à '+(a+i%(2*w)/2)+', '+(b+Math.floor(i/(2*w))/2))
          break
        }
      }
      for(const dy of amplitude?[-amplitude,0,amplitude]:[0]){
        c.drawImage(texture,u*2,t*2,w*2,d*2,x+a,y+b+dy,w,d)
        verifier(nom)
      }
    }
    if(erreurs.size)throw Error([...erreurs].join(' / '))
    console.log("Aiguilles d’or • "+plan.voies.length+" voies, "+Object.keys(plan.socles).length+" socles dégagés • "+pieces.length+" motifs")
  }
  return {verifier,motifs}
}
module.exports={controle}
