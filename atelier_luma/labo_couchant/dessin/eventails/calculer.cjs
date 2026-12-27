// Le dessin autonome et ses contrôles ne chargent aucune image.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser,groupe}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {ombre}=require('../piste.cjs')
const {portail,serre}=require('./acces.cjs')
const {horizon,nuages}=require('./paysage.cjs')
const {parois,orgues}=require('./falaises.cjs')
const {plateau,corniches,rochers}=require('./pelouse.cjs')
const {grand,petit,tombees}=require('./arbres.cjs')
const {lointains,massifs}=require('./jardin.cjs')
const {parterre,surplomb}=require('./floraison.cjs')
const {profil,revers,envol}=require('./feuilles.cjs')
const {trace,piste}=require('./piste.cjs')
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
  astre:[[-86,-54,172,108],()=>poser(0,0,.94,planete,.94,-.048)],
  parois:[[0,179,1672,762],parois],
  plateau:[[0,160,1672,676],plateau],
  terrasses:[[0,242,1672,699],()=>{corniches();orgues();rochers()}],
  nuages:[[0,774,1672,167],nuages],
  fond:[[0,109,1672,633],lointains],
  ginkgo:[[0,0,1010,378],grand],
  bosquet:[[1341,399,331,303],petit],
  fleurs:[[0,158,1672,783],()=>{massifs();surplomb();tombees()}],
  parterre:[[0,621,332,170],parterre],
  revers:[[-39,-25,78,50],revers],
  profil:[[-34,-22,68,44],profil],
  envol:[[-52,-43,104,75],envol],
  piste:[[67,265,1516,483],piste],
  portail:[[-154,-191,291,253],portail],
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
      if(x+w!==1672)verifier('droite',X-1,0,1,Y)
      if(y+b!==941)verifier('bas',0,Y-1,X,1)
    })
  }]
}
cuire(resolve(__dirname,'../../calques/eventails'),calques)
console.log('Les Éventails d’or • '+plan.socles.length+' socles dégagés • '+Object.keys(calques).length+' calques contrôlés')
