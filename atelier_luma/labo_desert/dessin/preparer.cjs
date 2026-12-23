// Recalcul hors jeu. Le dessin ne lit aucune des six illustrations.
const fs=require('node:fs')
const {resolve}=require('node:path')
const {cuire,poser,forme,ovale,lumiere,v,h,serie}=require('./gres.cjs')
const {ciel,nuages}=require('./horizon.cjs')
const {poussiere}=require('./eaux.cjs')
const {corolle}=require('./oasis.cjs')
const verifier=require('./controle.cjs')
const {piste}=require('./ruban.cjs')
const plan=require('./plan.json')
const sortie=resolve(__dirname,'../calques')
// Le feuillage accompagne la serre dans ses déplacements.
function buisson(x,y,k){
  poser(x,y,k,()=>{
    ovale(0,0,20,4,'5e4d14',.6)
    for(const [a,f] of [[-.31,'8ecc12'],[.99,'4fa12a'],[-.98,'75ba13'],[.42,'0b8837']]){
      poser(0,0,1,()=>ovale(0,-10,7,13,v(-23,0,f,'075935')),1,a)
    }
  })
}
const toiles={
  ombre:[[-49,-17,98,51],()=>{
    ovale(2,11,43,21,'79132a',.6)
    ovale(0,8,39,20,'560b25',.73)
  }],
  portail:[[-56,-108,202,156],()=>{
    ovale(-5,-8,42,12,'7e1432',.61)
    lumiere(50,-34,79,71,'ff5ca7',.47)
    lumiere(59,-27,96,23,'ffe082',.9)
  }],
  serre:[[-101,-57,194,81],()=>{
    ovale(-3,-7,81,13,'96301d',.56)
    ovale(2,-10,74,14,'124524',.74)
    buisson(-70,-12,1);buisson(60,-5,1.21);buisson(70,-21,1)
    buisson(-55,-26,1);buisson(-51,-1,1);buisson(-6,2,.81)
    buisson(13,3,.75);buisson(52,0,.7)
  }],
  corolle:[[-82,-57,164,119],corolle],
  eclat:[[-40,-6,80,12],()=>ovale(0,0,39,5,'ffffff')],
  poussiere:[[-33,-33,66,66],()=>lumiere(0,0,32,32,'ffcd4c',.84)],
  pierre:[[-17,-16,34,37],()=>{
    forme('M-14 -6Q-3 -18 13 -7Q16 3 6 8Q1 20 -8 13Q-16 5 -14 -6',v(-9,16,'f65b42','af2f58','dd685e'))
    forme('M-8 -7Q-2 0 -3 13Q-12 8 -14 -6Z','bf3c56')
    forme('M-14 -5Q-11 -15 6 -12L13 -7Q9 -5 -3 -3Z',h(-14,12,'fff07b','ffac42'))
  }]
}
for(const [id,p] of Object.entries(plan)){
  verifier(p)
  const carte=require('./'+id+'.cjs')
  const cielHaut=['dunes','vallee','salines'].includes(id)
  const calques={
    ciel:[[0,0,1672,941],()=>ciel(id,carte.horizon)],
    sol:[[0,id==='arche'||id==='aiguilles'?0:164,1672,id==='arche'||id==='aiguilles'?941:777],carte.sol],
    relief:[[0,cielHaut?65:100,1672,cielHaut?876:841],carte.relief],
    avant:[[0,642,1672,299],()=>{
      if(p.sable)serie(poussiere,p.sable.map(([x,y,b,l])=>[x,b,l]))
      nuages(id)
    }],
    decor:[[0,82,1672,851],carte.decor],
    piste:[[0,167,1672,630],()=>piste(p)]
  }
  if(carte.arriere)calques.arriere=[id==='arche'?[325,731,213,109]:[1065,735,281,85],carte.arriere]
  for(const [nom,donnees] of Object.entries(calques))toiles[nom+'_'+id]=donnees
}
cuire(sortie,toiles)
verifier.accessoires(sortie,Object.keys(plan)).catch(erreur=>{
  console.error(erreur)
  process.exitCode=1
})
// Conserver les couleurs et les anneaux du profil. Dans ces modèles la
// planète dort. Une variante locale remplace seulement les deux yeux.
const modele=fs.readFileSync(resolve(__dirname,'../../../assets/atlas/desert/planete.svg'),'utf8')
const yeux=/<circle cx="59\.3"[^>]+\/><circle cx="108"[^>]+\/><circle cx="57\.6"[^>]+\/><circle cx="106\.5"[^>]+\/>/
if(!yeux.test(modele))throw Error('Revoir la position des paupières sur la planète solaire')
fs.writeFileSync(resolve(sortie,'sieste.svg'),modele.replace(yeux,'<path d="M51 61Q60 73 66 58M100 48Q109 60 115 45" stroke="#15102c" stroke-width="4.3" stroke-linecap="round" fill="none"/>'))
