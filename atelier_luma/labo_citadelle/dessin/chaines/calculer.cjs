// Dessins à double définition. Seule la visionneuse connaît le modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe,poser}=require('./pinceaux.cjs')
const {piste,socle,ombre,ouest,est}=require('./piste.cjs')
const {paysage}=require('./ciel.cjs')
const {fort,souris}=require('./chateau.cjs')
const {pont}=require('./pont.cjs')
const relief=require('./relief.cjs')
const {jardin,halo}=require('./jardin.cjs')
const {serre,portail}=require('./acces.cjs')
const plan=require('./plan.json')

const c=createCanvas(1672,941).getContext('2d')
for(const s of [ouest,est]){
  const chemin=new Path2D(s)
  for(const [x,y,k] of plan.socles)for(let i=0;i<180;i++){
    const t=i*Math.PI/90
    if(c.isPointInPath(chemin,x+53*k*Math.cos(t),y+5+32*k*Math.sin(t)))throw Error('Socle sur la voie en '+[x,y])
  }
}
const calques={
  ciel:[[0,0,1672,941],paysage],
  citadelle:[[65,16,523,341],fort],
  gouffre:[[0,270,1672,665],relief.falaise],
  ouest:[[0,220,631,721],relief.ouest],
  est:[[1074,218,598,723],relief.est],
  devant:[[0,447,1672,494],relief.devant],
  jardin:[[0,90,1672,851],jardin],
  vol:[[-27,-12,54,24],souris],
  lueur:[[-60,-56,120,112],halo],
  pont:[[-426,-80,856,213],()=>poser(-815,-373,1,pont)],
  piste:[[22,305,1559,490],piste],
  socle:[[-70,-35,148,88],socle],
  ombre:[[-52,-14,104,50],ombre],
  portail:[[-96,-147,206,194],portail],
  serre:[[-157,-177,281,213],serre]
}
function adoucir(ctx){
  const {width:X,height:Y}=ctx.canvas
  const support=createCanvas(X,Y)
  support.getContext('2d').drawImage(ctx.canvas,0,0)
  ctx.resetTransform()
  ctx.filter='blur(.8px)'
  ctx.clearRect(0,0,X,Y)
  ctx.drawImage(support,0,0)
}
for(const [nom,[cadre,dessiner]] of Object.entries(calques)){
  const [x,y,w,b]=cadre
  calques[nom]=[cadre,()=>{
    dessiner()
    if(!['lueur','ombre','vol','piste'].includes(nom))groupe(adoucir)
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
cuire(resolve(__dirname,'../../calques/chaines'),calques)
console.log('Le Pont des chaînes • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
