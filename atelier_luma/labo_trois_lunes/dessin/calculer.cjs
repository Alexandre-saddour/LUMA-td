// Les modèles sont réservés au comparateur. Les planches sont peintes
// en double définition à partir des tracés locaux et des pinceaux de Nacre.
const {resolve}=require('node:path')
const {cuire,piste,ombre,pommier,lotier,buisson}=require('./nacre.cjs')
const ciel=require('./ciels.cjs')
const phares=require('./phares.cjs')
const coquilles=require('./coquilles.cjs')
const the=require('./the.cjs')
const {entree,sortie}=require('../../labo_moulin/dessin/piste.cjs')
const {halo,lueur}=require('../../labo_nacre/dessin/jardin.cjs')

const calques={
  entree:[[0,234,327,269],entree],
  sortie:[[1295,307,348,197],sortie],
  halo:[[37,224,255,255],halo],
  lueur:[[1375,313,157,184],lueur],
  ombre:[[-57,-19,125,69],()=>ombre('voilier')],
  ombre_claire:[[-57,-19,125,69],()=>ombre('lotus')],
  cerisier:[[-129,-168,272,178],pommier],
  bosquet:[[-65,-49,130,60],()=>buisson(false)],
  nenuphar:[[-47,-42,94,64],lotier],
  voile:[[-45,-82,103,112],phares.voilier],
  phare:[[-87,-137,194,150],phares.phare],
  entresol:[[-48,-80,96,94],phares.entree],
  potager:[[-140,-68,273,78],phares.potager],
  arrosoir:[[-43,-52,92,65],phares.arrosoir],
  jardinier:[[-54,-92,119,107],phares.jardinier],
  pelle:[[-36,-10,45,43],phares.pelle],
  coquille:[[-108,-108,201,118],coquilles.maison],
  balustrade:[[611,67,182,63],coquilles.belvedere],
  parasol:[[-55,-104,116,117],coquilles.parasol],
  ponton:[[-103,-46,198,120],coquilles.ponton],
  barque:[[-39,-43,82,69],coquilles.barque],
  assis:[[-43,-87,116,114],coquilles.assis],
  fleur:[[-63,-83,126,108],coquilles.coquillage],
  feuilles:[[23,473,1565,456],coquilles.verdure],
  arbre:[[-174,-197,323,210],the.ramure],
  arbre_fleuri:[[-147,-199,286,252],the.arbreFleuri],
  lanterne:[[-29,-7,58,70],the.lanterne],
  lanternon:[[-140,-164,205,170],the.lampadaire],
  buveur:[[-52,-75,117,99],the.buveur],
  porche:[[-110,-159,267,191],the.porche],
  accessoires:[[0,133,1093,716],the.accessoires],
  salon:[[-113,-131,209,141],the.salon]
}
const cadres={
  voilier:[[0,145,1672,796],[0,119,1296,643],[0,616,1672,325],[15,93,1578,691]],
  lotus:[[0,82,1672,859],[0,43,1491,889],[0,657,1672,284],[26,84,1646,604]],
  arches:[[0,133,1672,808],[0,688,647,253],[922,663,750,278],[0,107,1672,737]]
}
for(const [id,[sol,palier,front,fleurs]] of Object.entries(cadres)){
  const d=require('./'+id+'.cjs')
  calques['ciel_'+id]=[[0,0,1672,941],ciel[id]]
  calques['ile_'+id]=[sol,d.plateau]
  calques['paliers_'+id]=[palier,d.paliers]
  calques['avant_'+id]=[front,{voilier:ciel.avantRose,lotus:ciel.avantLotus,arches:d.avant}[id]]
  calques['massifs_'+id]=[fleurs,d.verdure]
  calques['piste_'+id]=[[140,189,1340,470],()=>piste(id)]
}
if(require.main===module)cuire(resolve(__dirname,'../calques'),calques)
module.exports=calques
