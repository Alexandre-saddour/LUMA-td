// Le précalcul n'ouvre aucune image. Les sujets mobiles utilisent des
// coordonnées locales, le relief suit le repère du plateau.
const {resolve}=require('node:path')
const {cuire,groupe}=require('../../commun/pinceaux.cjs')
const ciel=require('./ciel.cjs')
const {ile}=require('./ile.cjs')
const {miroir,pont,vasque,chute}=require('./eau.cjs')
const {piste,ombre}=require('./piste.cjs')
const {terrasse,lunette}=require('./terrasse.cjs')
const {haie,taillis,bibliotheque,lecteur}=require('./lisiere.cjs')
const {lotus,feuille,feuille_fendue}=require('./lotus.cjs')
const {cerisier}=require('../../labo_moulin/dessin/fleurs.cjs')
const {entree,sortie}=require('../../labo_moulin/dessin/piste.cjs')
const {halo,lueur}=require('../../labo_nacre/dessin/jardin.cjs')

function ancrer(x,y,peindre){
  return ()=>groupe(c=>{c.translate(-x,-y);peindre()})
}
const calques={
  ciel_observatoire:[[0,0,1672,941],()=>{ciel.horizon();ciel.avant()}],
  etoile:[[-30,-39,60,78],ciel.etoile],
  ile:[[0,114,1672,827],ile],
  lac:[[367,278,884,408],miroir],
  pont:[[803,362,332,211],pont],
  vasque:[[14,552,705,387],vasque],
  chute:[[667,599,328,267],chute],
  observatoire:[[-206,-151,473,236],ancrer(460,151,terrasse)],
  lunette:[[-11,-20,102,40],lunette],
  bibliotheque:[[-330,-190,524,294],ancrer(1202,763,bibliotheque)],
  lecteur:[[-46,-86,94,101],lecteur],
  lotus:[[-96,-92,192,132],lotus],
  feuille:[[-40,-18,80,40],feuille],
  feuille_fendue:[[-44,-20,88,44],feuille_fendue],
  cerisier:[[-93,-145,184,153],cerisier],
  taillis:[[-73,-56,213,81],taillis],
  haie:[[-84,-89,204,112],haie],
  piste:[[140,190,1330,466],piste],
  entree:[[0,234,327,269],entree],
  sortie:[[1295,307,348,197],sortie],
  halo:[[37,224,255,255],halo],
  lueur:[[1375,313,157,184],lueur],
  ombre:[[-57,-19,125,69],ombre]
}
if(require.main===module)cuire(resolve(__dirname,'../calques'),calques)
module.exports=calques
