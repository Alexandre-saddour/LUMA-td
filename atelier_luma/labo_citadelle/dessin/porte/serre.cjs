const {poser,forme,lumiere,masque}=require('../chaines/pinceaux.cjs')
const {fanion,tour,antenne,verriere,entree,aile,plante}=require('../chaines/acces.cjs')

// Conserver la parabole à gauche. Seule la porte change de sens.
function serre(){
  masque('M-97 -64H170V23H29L26 5L-40 -8H-97Z',()=>lumiere(38,-6,125,34,'210e44',.66,.68))
  forme('M-59 -30Q-57 -56 -28 -33L99 -56Q137 -68 139 -31L124 -3L30 1L-42 -9Z','174143')
  poser(70,-153,.94,()=>poser(-348,-563,1,fanion))
  poser(103,-100,.93,()=>poser(-392,-616,1,tour))
  aile(-28,-41,.98)
  poser(-32,-111,.92,()=>poser(-249,-607,1,antenne))
  poser(38,-139,.89,()=>poser(-315.5,-574.5,1,verriere))
  plante(123,-27,.83)
  aile(91,-7,.99)
  plante(-36,-20,.83)
  poser(0,0,-.875,()=>poser(-331,-726,1,entree),.875)
  plante(49,4,.86)
}
module.exports={serre}
