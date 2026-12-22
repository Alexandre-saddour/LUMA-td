// Coordonnées et dessins uniquement. La planche n’est jamais lue.
const fs=require('node:fs'),path=require('node:path')
const {cuire,ovale,lumiere}=require('../../commun/pinceaux.cjs')
const {traversee,arche,parapets}=require('../../commun/pont.cjs')
const {sol,strates,raccords}=require('./sol.cjs')
const {fond,falaises}=require('./ravin.cjs')
const {faille}=require('./faille.cjs')
const {front,accents}=require('./front.cjs')
const {piste}=require('./piste.cjs')
const verifier=require('./controle.cjs')
const {original,variante,faille:coupe}=require('./plan.json')

const dossier=path.resolve(__dirname,'../calques')
const acces=require('../../commun/details.cjs').calques
const calques={
  sol:[[12,248,1648,476],sol],
  strates:[[88,266,1472,295],strates],
  ravin:[[266,246,1128,500],()=>{fond();falaises();faille();raccords()}],
  front:[[278,633,1116,146],front],
  accents:[[750,383,197,380],accents],
  ...acces,
  ombre:[[0,0,114,52],()=>{
    ovale(55,28,49,23,'142059',.58)
    lumiere(56,24,44,21,'111341',.9,.61)
    ovale(56,24,40,19,'131349',.51)
  }],
}
const plans={}
for(const [nom,trajet] of Object.entries({original,variante})){
  const pont=traversee(trajet,coupe)
  const socles=original.socles.map((p,i)=>trajet.deplacements?.[i+1]??p)
  verifier(nom,trajet,socles,pont)
  plans[nom]={socles,pont}
  const {x,y,hauteur}=pont
  calques['arche_'+nom]=[[x-192,y-54,384,hauteur+90],()=>arche(pont)]
  calques['piste_'+nom]=[[190,251,1280,y+54-251],()=>piste(trajet)]
  calques['parapets_'+nom]=[[x-180,y-62,360,107],()=>parapets(pont)]
}
cuire(dossier,calques)
fs.writeFileSync(path.join(dossier,'plans.json'),JSON.stringify(plans,null,2)+'\n')
