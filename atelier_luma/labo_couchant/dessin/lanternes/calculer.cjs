// Géométrie illustrée de la vallée. Le modèle appartient au comparateur.
const {resolve}=require('node:path')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,poser}=require('../bambous/pinceaux.cjs')
const {planete}=require('../horizon.cjs')
const {horizon,nuages,lanterne,petale}=require('./horizon.cjs')
const {parois,pelouse,talus}=require('./relief.cjs')
const {cerisiers,bouquets}=require('./jardins.cjs')
const {trace,piste,pont}=require('./piste.cjs')
const plan=require('./plan.json')

const c=createCanvas(1672,941).getContext('2d')
const voie=new Path2D(trace)
for(const [x,y] of plan.socles) {
  for(let i=0;i<96;i++){
    const t=i*Math.PI/48
    if(c.isPointInPath(voie,x+35*Math.cos(t),y+3+21*Math.sin(t)))throw Error('Socle sur la piste en '+[x,y])
  }
}
console.log('La Vallée des lanternes • '+plan.socles.length+' socles dégagés')
cuire(resolve(__dirname,'../../calques/lanternes'),{
  soie:[[0,0,1672,941],horizon],
  astre:[[-90,-58,180,116],()=>poser(0,0,1.02,planete)],
  lanterne:[[-68,-106,136,156],lanterne],
  petale:[[-19,-10,38,20],petale],
  cerisiers:[[0,0,1672,386],cerisiers],
  parois:[[10,266,1650,675],parois],
  pelouse:[[10,201,1652,641],pelouse],
  talus:[[10,201,1652,641],talus],
  nuages:[[0,756,1672,185],nuages],
  bouquets:[[0,154,1672,740],bouquets],
  piste:[[126,273,1354,502],piste],
  pont:[[648,204,372,194],pont]
})
