// Le redessin est autonome. Seule la visionneuse connaît le modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,groupe}=require('../bambous/pinceaux.cjs')
const {ombre}=require('../piste.cjs')
const {portail,serre}=require('./acces.cjs')
const {horizon,astre,nuages}=require('./paysage.cjs')
const {parois,plateau}=require('./relief.cjs')
const {marches}=require('./pierres.cjs')
const {bassin,reflets,cascades}=require('./source.cjs')
const {jardins}=require('./jardin.cjs')
const {branche}=require('./branche.cjs')
const {pierre,lampion,halo}=require('./lumieres.cjs')
const {cadre}=require('./devant.cjs')
const {trace,piste}=require('./piste.cjs')
const plan=require('./plan.json')

const c=createCanvas(1670,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+31*Math.cos(t),y+3+18*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}

const calques={
  soie:[[0,0,1670,941],horizon],
  astre:[[-81,-52,162,104],astre],
  parois:[[0,157,1670,784],parois],
  plateau:[[0,196,1515,695],plateau],
  marches:[[0,154,1470,754],marches],
  bassin:[[1182,210,488,355],bassin],
  reflets:[[1290,262,337,154],reflets],
  cascades:[[1461,343,186,356],cascades],
  nuages:[[0,303,1670,638],nuages],
  jardins:[[0,110,1670,790],jardins],
  branche:[[0,0,842,347],branche],
  lampion:[[-82,-78,164,156],lampion],
  pierre:[[-84,-69,168,132],pierre],
  halo:[[-72,-66,144,132],halo],
  cadre:[[0,449,1670,492],cadre],
  piste:[[126,241,1256,581],piste],
  portail:[[-96,-141,190,185],portail],
  serre:[[-124,-185,251,238],serre],
  ombre:[[-43,-12,86,42],ombre]
}
// Les seuls bords opaques autorisés sont ceux du cadre de la scène.
for(const [nom,[cadre,peindre]] of Object.entries(calques)){
  const [x,y,w,b]=cadre
  calques[nom]=[cadre,()=>{
    peindre()
    groupe(ctx=>{
      const {width:X,height:Y}=ctx.canvas
      function verifier(cote,u,t,a,h){
        const pixels=ctx.getImageData(u,t,a,h).data
        for(let i=3;i<pixels.length;i+=4){
          if(pixels[i]>35)throw Error('Calque tronqué • '+nom+' • '+cote+' en '+Math.floor(i/4))
        }
      }
      if(x!==0)verifier('gauche',0,0,1,Y)
      if(y!==0)verifier('haut',0,0,X,1)
      if(x+w!==1670)verifier('droite',X-1,0,1,Y)
      if(y+b!==941)verifier('bas',0,Y-1,X,1)
    })
  }]
}
cuire(resolve(__dirname,'../../calques/brume'),calques)
console.log('La Brume des hortensias • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
