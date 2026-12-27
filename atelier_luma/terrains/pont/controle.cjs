// En plus du contrôle Godot, vérifier les surfaces illustrées avant la
// cuisson de l'atlas. Les marges couvrent les filets et le revers du sentier.
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {sommet}=require('./banquise.cjs')
const {ruisseau}=require('./torrent.cjs')

function verifier(plan,motifs,atlas){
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
  for (const [x,y] of Object.values(plan.socles)){
    c.beginPath()
    c.ellipse(x,y+3,28,18,0,0,Math.PI*2)
    c.fill()
  }
  const reserve=c.getImageData(0,0,1920,1080).data
  c.clearRect(0,0,1920,1080)
  const erreurs=[]
  function verifierZone(nom){
    const calque=c.getImageData(0,0,1920,1080).data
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
  verifierZone('Hors de la banquise')
  for(const lit of plan.cours){
    const s=ruisseau(lit,k)
    c.fill(s)
    c.lineWidth=9
    c.stroke(s)
    for(const p of lit.ponts){
      c.save()
      c.transform(...p.pose)
      c.clearRect(-p.longueur,-p.largeur-15,2*p.longueur,2*p.largeur+30)
      c.restore()
    }
    verifierZone('Rive du torrent')
  }
  for(const {nom,rect:[x,y,w,b],uv:[u,t],parent} of atlas){
    if(parent)continue
    c.drawImage(motifs,u*2,t*2,w*2,b*2,x,y,w,b)
    verifierZone(nom)
  }
  // Volumes extrêmes du phoque et du glaçon articulés, queue relevée.
  c.fillRect(1514,687,269,170)
  verifierZone('Phoque')
  if(erreurs.length)throw Error('Conflits de décor • '+erreurs.join(' / '))
  console.log(`Pont de givre • ${plan.voies.length} voies et ${Object.keys(plan.socles).length} socles dégagés`)
}
module.exports={verifier}
