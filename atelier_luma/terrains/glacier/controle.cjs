const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {sommet}=require('./calotte.cjs')
const {ouest,est,source,nappe}=require('./vasques.cjs')

// Masque projeté incluant les filets, l'ombre de la chaussée et les appuis.
// On compare les pixels opaques des pièces, pas leurs rectangles de découpe.
function verifier(plan,texture,atlas,decor){
  const c=createCanvas(1920,1080).getContext('2d')
  const k=plan.projection
  c.scale(1,k)
  c.lineCap=c.lineJoin='round'
  c.lineWidth=plan.largeur+12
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
    c.ellipse(x,y+3,28,18,0,0,Math.PI*2)
    c.fill()
  }
  const pixels=()=>c.getImageData(0,0,1920,1080).data
  const reserve=pixels()
  c.clearRect(0,0,1920,1080)
  const erreurs=[]
  function degager(nom){
    const calque=pixels()
    for(let i=3;i<reserve.length;i+=4){
      if(reserve[i]>100 && calque[i]>88){
        const index=i>>2
        erreurs.push(nom+' en '+index%1920+', '+Math.floor(index/1920))
        break
      }
    }
    c.clearRect(0,0,1920,1080)
  }
  const dehors=new Path2D(sommet)
  dehors.rect(0,0,1920,1080)
  c.fill(dehors,'evenodd')
  degager('Hors de la banquise')
  for(const bord of [ouest,est,source,nappe]){
    const p=new Path2D(bord)
    c.fill(p)
    c.lineWidth=6
    c.stroke(p)
    degager('Berge')
  }
  for(const {nom,x,y,k} of decor){
    if(nom==='Observatoire'){
      // Enveloppe de l'anneau, même lorsque le satellite passe en avant.
      c.fillRect(x-113,y-88,226,176)
      c.fillRect(x-151,y,302,112)
    }else if(k){
      // Débattement maximal des queues et des cornes, dérive comprise.
      c.fillRect(x-223*k,y-130*k,401*k,253*k)
    }else{
      const [[a,b,w,d],,[u,t]]=atlas[nom]
      c.drawImage(texture,u*2,t*2,w*2,d*2,a,b,w,d)
    }
    degager(nom)
  }
  if(erreurs.length)throw Error('Conflits de décor • '+erreurs.join(' / '))
  console.log('Glacier orbital • '+plan.voies.length+' voies et '+Object.keys(plan.socles).length+' socles dégagés')
}
module.exports={verifier}
