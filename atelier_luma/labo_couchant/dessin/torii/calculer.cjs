// Le dessin autonome et la vérification des socles ne lisent aucun modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser,groupe}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {ombre}=require('../piste.cjs')
const {pierre,halo}=require('../fenetre/lanterne.cjs')
const {petale}=require('../fenetre/arbres.cjs')
const {portail,serre}=require('./acces.cjs')
const {horizon}=require('./paysage.cjs')
const {lac,reflets,flottants}=require('./lac.cjs')
const {ilot}=require('./rochers.cjs')
const ouvrage=require('./torii.cjs')
const {cerisier,insulaire}=require('./arbres.cjs')
const {grue,rides}=require('./grue.cjs')
const {berges,plateau}=require('./rives.cjs')
const {parois,corniche,nuages}=require('./falaises.cjs')
const {fond,jardins,riveBasse,lianes}=require('./jardin.cjs')
const {chute}=require('./chute.cjs')
const {trace,piste,pont}=require('./piste.cjs')
const plan=require('./plan.json')

const c=createCanvas(1672,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+35.5*Math.cos(t),y+3+21*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}

const calques={
  soie:[[0,0,1672,941],horizon],
  astre:[[-68,-46,136,92],()=>poser(0,0,.754,planete,.754,-.058)],
  lac:[[0,239,1672,702],lac],
  or:[[912,239,502,547],reflets],
  ilot:[[798,277,333,158],ilot],
  pin:[[804,133,310,199],insulaire],
  torii:[[-177,-262,358,287],ouvrage.torii],
  reflet:[[-145,-6,286,161],ouvrage.reflets],
  flottants:[[889,366,383,423],flottants],
  grue:[[-127,-128,202,191],grue],
  rides:[[-191,-38,244,76],rides],
  berges:[[0,153,1672,744],berges],
  cerisier:[[0,0,755,302],cerisier],
  fond:[[0,146,1672,384],fond],
  plateau:[[0,225,1672,504],plateau],
  jardins:[[0,163,1672,487],jardins],
  parois:[[0,623,1672,318],parois],
  iris:[[0,524,1672,343],riveBasse],
  corniche:[[0,669,1672,272],corniche],
  lianes:[[127,656,1346,285],lianes],
  chute:[[965,741,462,200],chute],
  nuages:[[0,718,1672,223],nuages],
  pierre:[[-72,-163,145,192],pierre],
  halo:[[-72,-121,144,99],()=>poser(0,-71,1,halo)],
  petale:[[-20,-11,40,22],petale],
  piste:[[75,276,1454,418],piste],
  pont:[[899,462,272,216],pont],
  portail:[[-96,-141,190,185],portail],
  serre:[[-124,-185,251,238],serre],
  ombre:[[-43,-12,86,42],ombre]
}
// Adoucir légèrement les arêtes internes une fois la peinture assemblée.
// Un filtre dans un repère de pétale ou de reflet étirerait le halo.
function fini(ctx){
  const {width:X,height:Y}=ctx.canvas
  const support=createCanvas(X,Y)
  support.getContext('2d').drawImage(ctx.canvas,0,0)
  ctx.resetTransform()
  ctx.filter='blur(0.82px)'
  ctx.clearRect(0,0,X,Y)
  ctx.drawImage(support,0,0)
}

// Les seuls bords opaques autorisés sont ceux du cadre de la scène.
for(const [nom,[cadre,peindre]] of Object.entries(calques)){
  const [x,y,w,b]=cadre
  calques[nom]=[cadre,()=>{
    peindre()
    if(!['soie','piste','lac','ombre','astre','halo','petale'].includes(nom))groupe(fini)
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
      if(x+w!==1672)verifier('droite',X-1,0,1,Y)
      if(y+b!==941)verifier('bas',0,Y-1,X,1)
    })
  }]
}
cuire(resolve(__dirname,'../../calques/torii'),calques)
console.log('Le Torii des marées • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
