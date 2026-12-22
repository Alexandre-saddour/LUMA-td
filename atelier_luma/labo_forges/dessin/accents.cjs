const {forme,ligne,v,h,gradient,ovale,lumiere,groupe,flou}=require('../../commun/pinceaux.cjs')
const {feuilles,galet}=require('../../commun/details.cjs')

function guetteur(x,y){
  groupe(c=>{
    c.translate(x,y)
    lumiere(0,8,42,18,'0d0a25',.87,.63)
    for(const miroir of [1,-1])groupe(m=>{
      m.scale(miroir,1)
      forme('M6 -12L16 -23Q23 -16 18 -3Z',h(6,19,'131230','0b0925','392153'))
      forme('M10 -12L16 -21 16 -11Z',v(-21,-11,'ff894c','ab173c','531231'))
      ligne('M16 -23Q22 -16 18 -4','ff9c45',1.22)
    })
    ovale(0,1,20,16,v(-16,17,'281a49','090921','1d163d'))
    ovale(0,0,16,11,'090822')
    for(const miroir of [1,-1])groupe(m=>{
      m.scale(miroir,1)
      lumiere(7,-1,8,9,'ff9c30',.47)
      ovale(7,-1,3.2,4.2,'ffed35')
      ovale(6.5,-2,1.3,1.65,'ffff9f')
      forme('M1 7Q5 7 11 4Q9 9 2 10Z','4b4288')
      ovale(27,10,12,8,v(2,17,'302357','0b0826'))
      ligne('M18 7Q25 -2 35 6','704377',1)
      for(const i of [25,31]){
        const griffe=`M${i-2} 11q4 -4 5 1l-2 6Z`
        forme(griffe,v(10,18,'f03356','9d103f','602049'))
      }
    })
    forme('M-3 5L0 3 3 5 .4 7Z','ddaeca')
    ligne('M-3 6L0 8 3 6','68559a',.91)
  })
}
function lichen(x,y,k){
  groupe(c=>{
    c.translate(x,y)
    c.scale(k,k)
    c.rotate(-.25)
    lumiere(1,3,44,13,'130d39',.84,.49)
    for(let i=0;i<25;i++)groupe(m=>{
      m.translate(Math.sin(2.4*i)*i*1.31,Math.cos(2.4*i)*i*.46)
      m.rotate(Math.cos(4*i)*.61)
      m.scale(.81,.8)
      ovale(0,2,7.7,3.2,'1e295e')
      ovale(0,.5,7.7,3.2,'43579e')
      ovale(0,-.8,7.7,3.2,v(-4,3,'b3bde5','677bcb','5968b2'))
      ligne('M-7 0L6 -1M-4 -1L-3 -3M0 -1L2 1','455cad',.84)
    })
  })
}
function accents(){
  require('./foyer.cjs')()
  groupe(c=>{c.translate(561,334);c.scale(1.09,.61);galet(0,0,1.03)})
  for(const p of [[348,422,.69,-.13],[361,410,.68,-.27],[1309,406,.7,.27],[1323,422,.9,.09],[915,541,.51,-.2],[893,545,.35],[746,531,.61,.27]])galet(...p)
  lichen(447,495,1)
  lichen(1432,517,.84)
  feuilles(510,715,1.14,-1)
  feuilles(862,766,1.24,1)
  guetteur(827,722)
}
// Deux fragments de basalte servent d'assise aux socles. Ils se déplacent
// et s'effacent avec eux, sans inscrire les emplacements dans le sol.
function ancrage(){
  lumiere(56,26,52,24,'111242',.82,.54)
  ovale(55,24,39,20,'151338',.78)
  forme('M18 28L24 36 30 39 40 42 46 41 54 46 62 42 73 42 83 38 91 29 88 17 75 13 30 13Z',v(16,46,'1c1743','101335'))
  forme('M22 30L29 32 41 37 44 43 33 42 24 39Z',v(30,43,'514584','28255e'))
  forme('M66 41L68 36 78 32 87 30 84 38 77 41Z',v(30,42,'564992','22235c'))
  ligne('M22 30L27 35 33 36 38 39 42 39',h(21,42,'604c8f','a296c2','454278'),.93)
  ligne('M68 36L74 35 78 32 86 31','7a70ad',1.03)
}
module.exports=accents
module.exports.ancrage=ancrage
