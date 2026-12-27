const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {neige}=require('./coquilles.cjs')
const {crique,lac,flaque,oeil}=require('./bassins.cjs')

// Reporter les Bézier en projetant le trait seul, comme la piste du jeu.
// L'ombre devant la voie et le rebord des socles font partie de la réserve.
function verifier(plan,texture,atlas,decor){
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
    c.translate(0,4)
    c.stroke(p)
    c.translate(0,-4)
  }
  c.resetTransform()
  for(const [x,y] of Object.values(plan.socles)){
    c.beginPath()
    c.ellipse(x,y+3,23,14,0,0,Math.PI*2)
    c.fill()
  }
  const pixels=()=>c.getImageData(0,0,1920,1080).data
  const reserve=pixels()
  c.clearRect(0,0,1920,1080)
  const erreurs=[]
  function degager(nom){
    const calque=pixels()
    let x=1920,y=1080,u=0,t=0
    for(let i=3;i<reserve.length;i+=4){
      if(reserve[i]>84 && calque[i]>72){
        const a=(i>>2)%1920,b=Math.floor((i>>2)/1920)
        x=Math.min(a,x);u=Math.max(a,u);y=Math.min(b,y);t=Math.max(b,t)
      }
    }
    if(x<=u)erreurs.push(nom+' de '+[x,y]+' à '+[u,t])
    c.clearRect(0,0,1920,1080)
  }
  const dehors=new Path2D(neige)
  dehors.rect(0,0,1920,1080)
  c.fill(dehors,'evenodd')
  degager('Rive')
  for(const [nom,s] of Object.entries({lac,ouest:crique,est:crique,flaque,oeil})){
    if(nom==='est')c.setTransform(-1,0,0,1,1920,0)
    const p=new Path2D(s)
    c.fill(p)
    c.lineWidth=7
    c.stroke(p)
    c.resetTransform()
    degager(nom)
  }
  for(const {nom,motif=nom,x=0,y=0,k=1,enfants} of decor){
    if(nom==='Renard'){
      c.fillRect(x-180*k,y-179*k,285*k,191*k)
    }else if(nom==='Lampions'){
      for(const {x,y,k} of enfants){
        c.fillRect(x-50*k-14,y-58*k-20,100*k+28,132*k+40)
      }
    }else{
      const [[a,b,w,d],,[u,t]]=atlas[motif]
      c.drawImage(texture,u*2,t*2,w*2,d*2,x+a*k,y+b*k,w*k,d*k)
    }
    degager(nom)
  }
  if(erreurs.length)throw Error('Conflits • '+erreurs.join(' / '))
  console.log('Volutes • '+plan.voies.length+' voies et '+Object.keys(plan.socles).length+' socles dégagés')
}
module.exports={verifier}
