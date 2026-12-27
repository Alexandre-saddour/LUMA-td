// Le redessin est autonome. Seule la visionneuse connaît le modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser,groupe}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {ombre}=require('../piste.cjs')
const {portail,serre}=require('./acces.cjs')
const {horizon,nuages}=require('./paysage.cjs')
const {parois,blocs}=require('./falaises.cjs')
const {plateau,marches}=require('./pelouse.cjs')
const {baie}=require('./baie.cjs')
const {pins,branche,petale}=require('./arbres.cjs')
const {arbustes,fleurs,premier}=require('./jardins.cjs')
const {pierre,pierreDuFond,halo}=require('./lanterne.cjs')
const {trace,piste}=require('./piste.cjs')
const plan=require('./plan.json')

const c=createCanvas(1670,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+35.5*Math.cos(t),y+3+21*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}

const calques={
  soie:[[0,0,1670,941],horizon],
  astre:[[-88,-58,176,116],planete],
  parois:[[0,372,1670,569],parois],
  plateau:[[0,181,1670,681],plateau],
  terrasses:[[0,164,1670,777],()=>{marches();blocs()}],
  nuages:[[0,768,1670,173],nuages],
  baie:[[638,25,864,306],baie],
  pins:[[115,37,1555,352],pins],
  cerisier:[[1232,0,438,216],branche],
  jardins:[[0,99,1670,842],()=>{arbustes();fleurs()}],
  parterre:[[0,485,1670,391],premier],
  pierre:[[-72,-163,145,192],pierre],
  pierre_fond:[[-72,-163,145,192],pierreDuFond],
  halo:[[-72,-121,144,99],()=>poser(0,-71,1,halo)],
  petale:[[-20,-11,40,22],petale],
  piste:[[67,229,1529,577],piste],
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
cuire(resolve(__dirname,'../../calques/fenetre'),calques)
console.log('La Fenêtre du soir • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
