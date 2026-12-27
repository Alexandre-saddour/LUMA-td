// Le calcul part uniquement des tracés et du plan en pixels.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser,groupe}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {petale}=require('../lanternes/horizon.cjs')
const {piste,pont,trace}=require('./piste.cjs')
const plan=require('./plan.json')
const c=createCanvas(1671,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+35*Math.cos(t),y+3+21*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}
console.log('La Roue des carpes • '+plan.socles.length+' socles dégagés')

const {horizon,montagne,parois}=require('./paysage.cjs')
const {marches,rivages,premier}=require('./rives.cjs')
const {riviere,soleil,mare,nenuphars,carpe,onde}=require('./riviere.cjs')
const {escalier,jet}=require('./cascades.cjs')
const {planche,axe}=require('./moulin.cjs')
const {amont,pin}=require('./arbres.cjs')
const {pelouse}=require('./pelouse.cjs')
const {jardins}=require('./jardins.cjs')
const {serre}=require('../bambous/acces.cjs')
const {cadre:[,,w,b],colonnes,lignes}=plan.roue
const calques={
  soie:[[0,0,1671,941],horizon],
  astre:[[-69,-45,138,90],()=>poser(0,0,.75,planete)],
  gorges:[[0,0,1671,941],()=>{montagne();marches();riviere()}],
  or:[[370,355,572,575],soleil],
  chutes:[[131,19,413,420],escalier],
  moulin:[[0,0,w*colonnes,b*lignes],planche],
  jet:[[319,89,345,288],jet],
  axe:[[482,202,166,185],axe],
  amont:[[0,0,1671,470],amont],
  petale:[[-19,-10,38,20],petale],
  terrasses:[[0,148,1671,793],()=>{parois();pelouse();mare()}],
  rivages:[[0,176,1671,765],rivages],
  premier:[[0,680,1671,261],premier],
  serre:[[-111,-170,219,207],()=>poser(-1393,-659,1,()=>serre(false))],
  feuilles:[[241,350,1415,591],nenuphars],
  rides:[[502,722,300,165],onde],
  carpe:[[-46,-31,83,79],()=>carpe(false)],
  koi:[[-46,-31,83,79],()=>carpe(true)],
  pin:[[742,232,534,312],pin],
  jardins:[[0,112,1671,829],jardins],
  piste:[[109,197,1462,544],piste],
  pont:[[334,508,320,202],pont]
}

// Le cadrage serré ne doit pas tronquer une forme à l'intérieur du dessin.
// Dans la planche du moulin, vérifier aussi les bords entre deux poses.
function verifierBords(c,nom,[x,y,largeur,hauteur]){
  const planche=nom==='moulin'
  const nx=planche?colonnes:1,ny=planche?lignes:1
  const a=c.canvas.width/nx,b=c.canvas.height/ny
  function bord(u,v,w,h,cote){
    const pixels=c.getImageData(u,v,w,h).data
    for(let i=3;i<pixels.length;i+=4){
      if(pixels[i]>35)throw Error('Calque tronqué • '+nom+' • '+cote+' en '+[u,v])
    }
  }
  for(let i=0;i<nx;i++)for(let j=0;j<ny;j++){
    const u=i*a,v=j*b
    if(planche||x!==0)bord(u,v,1,b,'gauche')
    if(planche||x+largeur!==1671)bord(u+a-1,v,1,b,'droite')
    if(planche||y!==0)bord(u,v,a,1,'haut')
    if(planche||y+hauteur!==941)bord(u,v+b-1,a,1,'bas')
  }
}
for(const [nom,[cadre,peindre]] of Object.entries(calques)){
  calques[nom]=[cadre,()=>{
    peindre()
    groupe(c=>verifierBords(c,nom,cadre))
  }]
}
cuire(resolve(__dirname,'../../calques/roue'),calques)
