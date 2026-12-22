// Le précalcul lit la géométrie Godot, jamais le comparatif de la campagne.
const fs=require('node:fs'),path=require('node:path')
const {cuire,lumiere,ovale}=require('../../commun/pinceaux.cjs')
const {satellite}=require('../../commun/basalte_suspendu.cjs')
const aile=require('./ailes.cjs')
const centre=require('./citadelle.cjs')
const {relever,soubassement,parapets}=require('./ouvrages.cjs')
const {horizon,attaches,sceau}=require('./accents.cjs')
const plan=require('../../../build/labo-29/plan.json')
const dossier=path.resolve(__dirname,'../calques')
const ponts=relever(plan)
// Les anciens pics font désormais partie des rives.
const mobiles=[]
for(const id of mobiles) if(!plan.socles[id]) throw Error('Socle absent • '+id)
const calques={
  reflet:[[-90,-44,180,88],()=>{
    lumiere(0,-6,84,38,'fb633d',.29)
    lumiere(2,-3,58,18,'ff9455',.25)
  }],
  contact:[[-21,-9,45,21],()=>{
    lumiere(1,2.4,19,9.3,'0a1039',.61,.39)
    ovale(.64,2,14.4,7.3,'0e113d',.43)
  }],
  nuit29:[[0,146,1920,934],horizon],
  aile_ouest:[[0,158,663,922],()=>aile(false)],
  aile_est:[[1257,158,663,922],()=>aile(true)],
  forteresse29:[[499,224,922,856],centre],
  attaches:[[0,769,1920,311],attaches],
  sceau:[[861,888,198,192],sceau],
  // Les deux plans sont séparés par la piste réelle dessinée par Chemin.
  arches:[[0,288,1920,575],()=>soubassement(ponts,plan)],
  parapets:[[473,405,974,308],()=>parapets(ponts)],
  pic:[[-48,-21,96,79],()=>satellite(0)],
  aiguille:[[-48,-21,96,89],()=>satellite(1)],
}
// Une étude qui échoue au contrôle des assises laisse le dernier rendu intact.
const essai=fs.mkdtempSync(path.resolve(__dirname,'../../../build/labo-29/essai-'))
try {
  cuire(essai,calques)
  require('./appuis.cjs').verifier(plan,mobiles,ponts)
  fs.writeFileSync(path.join(essai,'ancrages.json'),JSON.stringify({
    mobiles,ponts:ponts.ponts,plan
  })+'\n')
  fs.mkdirSync(dossier,{recursive:true})
  for(const nom of fs.readdirSync(essai)){
    const cible=path.join(dossier,nom), nouvelle=path.join(essai,nom)
    if(!fs.existsSync(cible)||!fs.readFileSync(cible).equals(fs.readFileSync(nouvelle))) {
      fs.copyFileSync(nouvelle,cible)
    }
  }
} finally {
  fs.rmSync(essai,{recursive:true,force:true})
}
console.log('Sceau • '+ponts.ponts.length+' viaducs, '+mobiles.length+' pics indépendants')
