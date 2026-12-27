const {poser,forme,ligne,v,h,ciel,ruban,preparer,lumiere}=require('./ouvrages.cjs')
const {disque}=require('../../../commun/engrenage.cjs')
const cartes={...require('./traversees.cjs'),...require('./foyers.cjs')}
function chemin(p){
  ruban(p,[[4,4,'120933',.68],[1.35,3,'b62a55'],[0,2,'ffd580'],[0,-1,k=>v(80/k,390/k,'fa737f','ff929e','fb7e8f')]])
}
preparer(__dirname,(id,p)=>{
  const dessin=cartes[id]
  return {...dessin,ciel(){ciel(...dessin.astre)},piste:()=>chemin(p),cadres:{piste:[0,120,855,306]}}
},{ombre:'1c103c',motifs(couche){
  const [cadre,dessiner]=disque({rayon:128,dents:14,branches:8,base:107,interieur:83,axe:29})
  couche('disque',dessiner,cadre)
  for(const [nom,tons] of [['chaud',['a54758','5e1f40','e53a1a']],['froid',['66234e','2f154f','201132']]]){
    couche(nom,()=>forme('M-68 -68H68V68H-68Z',v(-68,68,...tons)),[-68,-68,136,136])
  }
}})
