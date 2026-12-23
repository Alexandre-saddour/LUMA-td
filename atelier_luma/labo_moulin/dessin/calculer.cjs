// Dessins en double définition. L’illustration de comparaison reste hors du calcul.
const {resolve}=require('node:path')
const {cuire}=require('../../commun/pinceaux.cjs')
const ciel=require('./ciel.cjs')
const {roche}=require('./ile.cjs')
const relief=require('./relief.cjs')
const {prairie,bassin}=require('./prairie.cjs')
const {hameau,tour,ailes,moyeu,maison}=require('./village.cjs')
const {cerisier,fleurs}=require('./fleurs.cjs')
const {lapin,etendoir,arrosoir,ponton}=require('./prairie_objets.cjs')
const {piste,entree,sortie,ombre}=require('./piste.cjs')
const {halo,lueur}=require('../../labo_nacre/dessin/jardin.cjs')

const calques={
  ciel_moulin:[[0,0,1672,941],ciel.horizon],
  ile:[[0,144,1672,797],()=>{roche();ciel.avant()}],
  prairie:[[0,104,1610,769],()=>{relief();prairie()}],
  bassin:[[972,504,664,312],bassin],
  piste:[[140,190,1330,466],piste],
  entree:[[0,234,327,269],entree],
  sortie:[[1295,307,348,197],sortie],
  halo:[[37,224,255,255],halo],
  lueur:[[1375,313,157,184],lueur],
  ombre:[[-57,-19,131,73],ombre],
  hameau:[[71,551,365,197],hameau],
  fleurs:[[24,96,1594,748],fleurs],
  moulin:[[-51,-132,109,142],tour],
  ailes:[[-70,-70,140,140],ailes],
  moyeu:[[-14,-14,28,31],moyeu],
  cerisier:[[-93,-145,184,153],cerisier],
  maison:[[-83,-96,175,104],maison],
  etendoir:[[-89,-94,209,111],etendoir],
  arrosoir:[[-50,-67,103,84],arrosoir],
  lapin:[[-68,-87,147,104],lapin],
  ponton:[[-95,-119,208,130],ponton]
}
if(require.main===module)cuire(resolve(__dirname,'../calques'),calques)
module.exports=calques
