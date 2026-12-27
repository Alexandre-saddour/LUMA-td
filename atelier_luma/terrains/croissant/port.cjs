const {couronne,cristal}=require('./couronne.cjs')
const {heraut}=require('./heraut.cjs')
const {salonDeThe,branche,pendants,feuillage,riveHaute,entree}=require('./galeries.cjs')
const {balcon,cadreOuest,cadreEst}=require('./quais.cjs')
const {jardins}=require('./jardins.cjs')

// Les calques du bord s'étendent jusqu'aux deux côtés du format large.
const atlas=[
  ['Salon',[198,75,448,270],salonDeThe],
  ['Bosquet',[1315,103,408,251],riveHaute],
  ['Branche',[1550,0,480,425],branche],
  ...pendants(),
  ['Ramure',[1464,-61,640,495],feuillage],
  ['Entree',[-38,273,247,252],entree],
  ['Balcon',[-164,518,925,452],balcon],
  ...jardins(),
  ['Ouest',[-334,671,1156,414],cadreOuest],
  ['Est',[1102,550,1138,536],cadreEst],
  ...heraut,
  ['Diademe',[724,82,397,190],couronne],
  ['Pierre',[-34,-45,68,90],cristal,[922,174,.75]],
  ['Gauche',[-34,-45,68,90],cristal,[846,176,.49]],
  ['Droite',[-34,-45,68,90],cristal,[998,176,.49]]
]
module.exports={atlas}
