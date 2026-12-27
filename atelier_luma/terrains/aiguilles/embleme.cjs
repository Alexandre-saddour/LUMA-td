const {poser,forme,ligne,v,h,lumiere}=require('../../labo_desert/dessin/gres.cjs')

// Incrustation au flanc de la falaise, sous le losange. La silhouette et
// les filets sont communs aux deux éclairages pour que le serti reste fixe.
function embleme(){
  for(const cote of [-1,1]){
    poser(0,0,cote,()=>{
      const contour='M7 -6C52 -22 88 -10 142 -52Q127 -18 102 -13L112 -15Q96 2 78 3L85 3Q64 21 41 17L46 21L11 19Z'
      poser(1,6,1,()=>forme(contour,'480d36',.65))
      forme(contour,v(-50,20,'ffc656','c45725','a92327','842144'))
      forme('M6 -8C47 -22 83 -9 142 -54C101 -10 43 -14 14 0Z',v(-44,2,'ffed88','f9a942','ffba3f'))
      forme('M18 1C53 -13 100 -13 134 -43C114 -10 70 -17 40 11L17 13Z',h(21,124,'5a183d','822342','c55323'))
      forme('M18 2Q46 -9 103 -23Q69 -9 61 -6Q49 2 43 11L16 10Z',v(-18,10,'00b4ac','13647b','282557'))
      forme('M34 14Q67 -13 111 -18Q92 -2 65 0ZM24 16Q57 17 81 4Q64 20 24 16',
        h(26,99,'b73424','ea6625','ffce45'))
      ligne('M34 9L46 -7M51 4L69 -12M14 4Q92 -17 121 -32',v(-32,5,'ffd656','f29235'),2.3)
      forme('M8 11L26 11Q29 19 23 30Q17 28 8 11',v(10,30,'ffa033','a53025'))
    })
  }
  forme('M-29 -2L0 -29L29 -2L0 41Z',v(-24,37,'8d173a','732242','471239'))
  forme('M-29 -8L0 -31L29 -8L0 33Z',h(-29,29,'de5523','ffdb48','ffab30','b93622'))
  forme('M-29 -8L0 -31L29 -8L0 -17Z','ffe176')
  forme('M-21 -6L0 -23L21 -6L0 21Z',v(-22,21,'232056','133463','09617d'))
  forme('M-15 -6L0 -19L15 -6L0 14Z',v(-18,10,'1bc2c9','057285','11335a'))
  forme('M-15 -6L0 -19L-5 -3L0 14Z','26bbbc')
  forme('M-15 -6L0 -19L15 -6L-1 -10Z','78efe0')
}

function joyau(){
  lumiere(0,-6,57,51,'19ffef',.5)
  forme('M-17 -6L0 -20L17 -6L0 16Z',v(-20,17,'eaffff','13fff0','00bfc7','1477a9'))
  forme('M-1 -20L5 -5L0 16L17 -6Z','06d6dd')
  forme('M0 -18L-6 -4L0 10L6 -4Z','f5ffff')
  forme('M-14 -7L0 -10L13 -7L0 -4Z','e6ffff')
}
module.exports={embleme,joyau}
