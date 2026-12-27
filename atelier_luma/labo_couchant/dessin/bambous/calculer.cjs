// Seules les coordonnées du plan alimentent le dessin. Le PNG fourni est
// chargé par la visionneuse, jamais par ce calcul ni par la scène autonome.
const {resolve}=require('node:path')
const {cuire,poser}=require('./pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {ombre}=require('../piste.cjs')
const {horizon,nuages}=require('./horizon.cjs')
const {gauche,droite}=require('./cannes.cjs')
const {parois,terrasses}=require('./relief.cjs')
const {cerisier,jardins,details,petale,liane}=require('./jardins.cjs')
const {serre,portail}=require('./acces.cjs')
const {piste,trace}=require('./piste.cjs')
const plan=require('./plan.json')

// Les accès sont dessinés en place, puis enregistrés par rapport à leur
// pivot. Garder leur position modifiable indépendamment de la piste.
function acces(x,y,bord,dessiner){
  return [bord,()=>poser(-x,-y,1,dessiner)]
}
const calques={
  soie:[[0,0,1672,941],horizon],
  astre:[[-80,-50,160,100],()=>poser(0,0,.876,planete)],
  cannes:[[0,0,520,720],gauche],
  cerisier:[[180,6,1310,320],cerisier],
  parois:[[27,189,1610,752],parois],
  pelouse:[[25,161,1620,745],terrasses],
  sable:[[150,203,1290,666],jardins],
  nuages:[[0,595,1672,346],nuages],
  bouquets:[[55,178,1617,683],()=>{droite();details()}],
  petale:[[-19,-10,38,20],petale],
  liane:[[-32,-9,64,69],liane],
  piste:[[126,174,1304,545],piste],
  portail:acces(177,309,[-81,-141,190,170],portail),
  serre:acces(1393,659,[-111,-170,219,207],serre),
  ombre:[[-43,-12,86,42],ombre]
}
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const c=createCanvas(1672,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+35*Math.cos(t),y+3+21*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}
cuire(resolve(__dirname,'../../calques/bambous'),calques)
console.log('Le Vent des bambous • '+plan.socles.length+' socles dégagés')
