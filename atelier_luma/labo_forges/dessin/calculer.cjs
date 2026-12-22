// Précalcul hors jeu. Le modèle de comparaison n'entre dans aucune recette.
const {resolve}=require('node:path')
const {cuire}=require('../../commun/pinceaux.cjs')
const {disque}=require('../../commun/engrenage.cjs')
const {sol,piste}=require('./basalte.cjs')
const {puits,eclairage}=require('./puits.cjs')
const mecanismes=require('./mecanismes.json')

const calques={
  sol:[[12,250,1648,489],sol],
  puits:[[311,318,1042,491],puits],
  rebords:[[280,418,1092,452],require('./avant.cjs')],
  piste:[[180,250,1302,388],piste],
  accents:[[251,296,1270,510],require('./accents.cjs')],
  ...require('../../commun/details.cjs').calques,
  ombre:[[0,0,114,52],require('./accents.cjs').ancrage]
}
for(const [nom,profil] of Object.entries(mecanismes.disques)){
  calques['roue_'+nom]=disque(profil)
}
for(const roue of mecanismes.roues){
  if(!mecanismes.disques[roue.disque])throw Error(roue.nom+' : disque manquant')
  calques['lueur_'+roue.nom]=[roue.cadre,()=>eclairage(roue)]
}
cuire(resolve(__dirname,'../calques'),calques)
