// Toutes les formes sont décrites dans le repère du labo. Le précalcul
// n'utilise ni la planche de comparaison ni les textures du jeu.
const {resolve}=require('node:path')
const {cuire}=require('../../commun/pinceaux.cjs')
const {poirier,liane,lotus,touffe}=require('./vegetation.cjs')
const {dôme,banc,jardinier}=require('./habitat.cjs')
const {jardin,ombre,entree,sortie,halo,lueur}=require('./jardin.cjs')

const calques={
  ciel_nacre:[[0,0,1672,941],require('./horizon.cjs')],
  ile:[[0,179,1672,762],require('./ile.cjs').ile],
  relief:[[0,115,1592,620],require('./relief.cjs').haut],
  eau:[[504,145,603,697],require('./riviere.cjs')],
  piste:[[140,190,1310,469],require('./piste.cjs')],
  jardin:[[87,110,1485,686],jardin],
  entree:[[0,243,326,272],entree],
  halo:[[37,224,255,255],halo],
  lueur:[[1375,313,157,184],lueur],
  sortie:[[1314,393,327,111],sortie],
  ombre:[[-57,-19,125,69],ombre],
  // Les petits sujets ont leur propre pivot au lieu d'un emplacement fixe.
  verger:[[-118,-172,212,186],()=>poirier(0,0,1,0)],
  poirier:[[-79,-142,173,153],()=>poirier(0,0,.745,1)],
  fruitier:[[-102,-183,192,198],()=>poirier(0,0,.957,2)],
  maison:[[-90,-124,208,141],dôme],
  banc:[[-41,-49,91,56],banc],
  haie:[[-42,-34,91,44],()=>touffe(0,0,.93,false,-1)],
  liane:[[-46,-10,101,142],()=>liane(0,0)],
  nenuphar:[[-37,-31,75,47],()=>lotus(0,0)],
  jardinier:[[-206,-90,260,131],jardinier]
}
cuire(resolve(__dirname,'../calques'),calques)
