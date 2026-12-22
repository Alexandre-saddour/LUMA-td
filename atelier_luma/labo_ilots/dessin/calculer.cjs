// Seuls le plan et les pinceaux sont lus. La référence est réservée à la visionneuse.
const fs=require('node:fs'),path=require('node:path')
const {cuire,ovale,lumiere,forme,ligne,h,v}=require('../../commun/pinceaux.cjs')
const {voute,balustre}=require('../../commun/viaduc.cjs')
const {satellite}=require('../../commun/basalte_suspendu.cjs')
const {nuit,debris}=require('./ciel.cjs')
const aile=require('./ailes.cjs'),centre=require('./centre.cjs')
const {accents,chute}=require('./accents.cjs')
const {chaine}=require('../../commun/chaine.cjs')
const {piste}=require('./voie.cjs')
const verifier=require('./controle.cjs')
const {original,variante,satellites,appui,ouest,est}=require('./plan.json')
const dossier=path.resolve(__dirname,'../calques')
const calques={
  nuit:[[0,100,1670,841],nuit],
  debris:[[91,690,1486,228],debris],
  ouest:[[13,185,544,612],()=>aile(false)],
  est:[[1145,185,512,612],()=>aile(true)],
  centre:[[559,229,552,707],centre],
  pic:[[-48,-21,96,79],()=>satellite(0)],
  aiguille:[[-48,-21,96,89],()=>satellite(1)],
  accents:[[19,196,1622,501],accents],
  chute:[[136,530,195,311],chute],
  ...require('../../commun/details.cjs').calques,
  ombre:[[0,0,114,52],()=>{
    ovale(55,28,47,22,'101342',.54)
    lumiere(56,24,44,21,'11102f',.94,.61)
    // Les éclats au pied du socle disparaissent avec lui.
    forme('M18 37L21 31 32 30 39 36 42 39 38 44 29 44 17 42Z',v(31,44,'524988','1c1b50'))
    forme('M18 36L24 31 35 33 42 39 31 40Z',h(18,42,'454789','514582','3a3272'))
    ligne('M19 36L29 40 38 40','9880b8',1.03,.86)
    forme('M68 39L78 32 90 30 94 36 86 43 75 44Z',v(30,44,'46418b','141646'))
    forme('M68 38L76 32 91 32 87 36 78 39Z',h(69,91,'2b2c72','554c99','39347f'))
    ligne('M70 38L77 39 88 36','9078b4',.98)
  }]
}
for(const [cote,corde] of Object.entries({ouest,est})){
  const [[x,y],[X,Y],bas]=corde
  const haut=Math.min(y,Y)-52
  calques['chaine_'+cote]=[[x-46,haut,X-x+92,bas-haut+22],()=>chaine(corde)]
}
const plans={satellites}
for(const [nom,plan] of Object.entries({original,variante})){
  const ponts=plan.ponts.map(x=>({x,y:plan.haut,appui}))
  const socles=original.socles.map((p,i)=>plan.deplacements?.[i+1]??p)
  const tailles=verifier(nom,plan,socles,satellites)
  plans[nom]={socles,tailles,ponts}
  const gauche=plan.ponts[0],portee=plan.ponts[1]-gauche
  calques['voutes_'+nom]=[[gauche-117,plan.haut,portee+234,appui-plan.haut+16],()=>ponts.forEach(voute)]
  calques['piste_'+nom]=[[170,plan.haut-66,1324,plan.bas-plan.haut+133],()=>piste(plan)]
  calques['remparts_'+nom]=[[gauche-176,plan.haut-66,portee+352,137],()=>ponts.forEach(balustre)]
}
cuire(dossier,calques)
fs.writeFileSync(path.join(dossier,'plans.json'),JSON.stringify(plans,null,2)+'\n')
