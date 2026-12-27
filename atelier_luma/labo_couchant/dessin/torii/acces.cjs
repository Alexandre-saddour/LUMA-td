const {forme,ligne,v,h,lumiere}=require('../bambous/pinceaux.cjs')

const {portail,serre:verriere}=require('../fenetre/acces.cjs')
const {feuille}=require('../fenetre/floraison.cjs')
function serre(){
  verriere()
  lumiere(-2,-80,53,42,'ffc50a',.42,.19)
  forme('M-16 -123L11 -123L10 -117Q-2 -113 -16 -117Z',v(-123,-117,'e29288','ffbea3'))
  forme('M-54 -38L-14 -37L10 -43L21 -47L18 -24L-7 -16Q-15 -49 -54 -38Z',h(-54,24,'a7637a','ffc399','ffdeb0','db7988'))
  ligne('M-56 -38Q-48 -81 -46 -84M-47 -78Q-43 -91 -37 -92','d8fff1',2.4,.84)
  ligne('M0 -53L0 -66','ffec2b',3,.97)
  for(const [x,y,a] of [[-65,-11,-.93],[-7,-31,-.27],[11,-33,.53],[1,-28,-1.32],[12,-34,1.06],[1,-28,.83],[9,-1,-.77],[16,8,.35],[15,5,1.04],[9,9,-1.12]]){
    feuille(x,y,21,6.8,a,2)
  }
  ligne('M-65 -4Q-38 -3 -9 5','ea7764',1.85)
}
module.exports={portail,serre}
