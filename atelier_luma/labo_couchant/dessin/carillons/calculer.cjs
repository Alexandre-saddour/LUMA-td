// Tous les calques sont peints en double définition sans ouvrir le modèle.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser,groupe}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {ombre}=require('../piste.cjs')
const {serre}=require('../eventails/acces.cjs')
const {trace,piste}=require('./piste.cjs')
const {horizon}=require('./paysage.cjs')
const {parois,plateau,terrasses,corniche}=require('./relief.cjs')
const {pins,erable,vol}=require('./arbres.cjs')
const {verre,pagode,halo,portail,fil,papier}=require('./lanternes.cjs')
const {lointains,jardins,avant,surplomb}=require('./jardins.cjs')
const plan=require('./plan.json')

const c=createCanvas(1672,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y,k] of plan.socles) {
  for(let i=0;i<128;i++){
    const t=i*Math.PI/64
    if(c.isPointInPath(voie,x+53*k*Math.cos(t),y+3+32*k*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}

const calques={
  soie:[[0,0,1672,941],horizon],
  astre:[[-81,-51,162,102],()=>poser(0,0,.898,planete,.897,-.049)],
  pins:[[0,110,340,371],pins],
  erable:[[547,0,1125,404],erable],
  lointains:[[0,129,1672,412],lointains],
  parois:[[0,268,1672,673],parois],
  plateau:[[0,268,1672,648],plateau],
  terrasses:[[0,281,1672,614],terrasses],
  jardins:[[0,248,1672,555],jardins],
  corniche:[[0,540,1672,401],corniche],
  avant:[[0,390,1672,551],avant],
  surplomb:[[486,412,230,161],surplomb],
  pagode:[[-74,-174,148,212],pagode],
  halo:[[-67,-76,134,152],halo],
  ambre:[[-55,-14,110,103],()=>verre(true)],
  fil:[[-6,-4,12,100],fil],
  papier:[[-81,-5,108,96],papier],
  menthe:[[-55,-14,110,103],()=>verre(false)],
  braise:[[-85,-60,170,120],()=>vol(0)],
  feu:[[-85,-60,170,120],()=>vol(1)],
  ambre_vol:[[-85,-60,170,120],()=>vol(2)],
  piste:[[206,272,1326,481],piste],
  portail:[[-154,-191,291,253],portail],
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
    if(!['soie','piste','ombre','astre','fil','papier','halo','braise','ambre_vol','feu'].includes(nom))groupe(fini)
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
cuire(resolve(__dirname,'../../calques/carillons'),calques)
console.log('Les Carillons d’automne • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
