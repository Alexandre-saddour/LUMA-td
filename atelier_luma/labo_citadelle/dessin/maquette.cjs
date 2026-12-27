// Dessins en double définition. Seule la visionneuse connaît le modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe}=require('./chaines/pinceaux.cjs')

function adoucir(ctx){
  const {width:X,height:Y}=ctx.canvas
  const support=createCanvas(X,Y)
  support.getContext('2d').drawImage(ctx.canvas,0,0)
  ctx.resetTransform()
  ctx.filter='blur(.8px)'
  ctx.clearRect(0,0,X,Y)
  ctx.drawImage(support,0,0)
}

module.exports=function calculer(dossier,titre,trace,plan,calques,nets=['piste']){
  const c=createCanvas(1672,941).getContext('2d')
  const chemin=new Path2D(trace)
  for(const [x,y,k] of plan.socles)for(let i=0;i<180;i++){
    const t=i*Math.PI/90
    if(c.isPointInPath(chemin,x+53*k*Math.cos(t),y+5+32*k*Math.sin(t)))throw Error('Socle sur la voie en '+[x,y])
  }
  for(const [nom,[cadre,dessiner]] of Object.entries(calques)){
    const [x,y,w,b]=cadre
    calques[nom]=[cadre,()=>{
      dessiner()
      if(!nets.includes(nom))groupe(adoucir)
      groupe(ctx=>{
        const {width:X,height:Y}=ctx.canvas
        function verifier(cote,u,t,a,h){
          const pixels=ctx.getImageData(u,t,a,h).data
          for(let i=3;i<pixels.length;i+=4)if(pixels[i]>30)throw Error('Calque tronqué • '+nom+' • '+cote+' en '+Math.floor(i/4))
        }
        if(x!==0)verifier('gauche',0,0,1,Y)
        if(y!==0)verifier('haut',0,0,X,1)
        if(x+w!==1672)verifier('droite',X-1,0,1,Y)
        if(y+b!==941)verifier('bas',0,Y-1,X,1)
      })
    }]
  }
  cuire(resolve(__dirname,'../calques',dossier),calques)
  console.log(titre+' • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
}
