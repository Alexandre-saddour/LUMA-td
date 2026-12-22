const {groupe,forme,ligne,flou,h,v,gradient,ovale,lumiere} = require('./pinceaux.cjs')

function feuilles(x,y,s,miroir=1) {
  groupe(c=>{
    c.translate(x,y)
    c.scale(miroir*s,s)
    lumiere(0,2,38,7,'0a123d',.94,.49)
    forme('M-3 0Q-16 -21 -33 -11Q-19 -13 -3 0','c31549')
    forme('M-3 0Q-20 -19 -33 -11Q-26 -10 -23 -6Q-10 4 -3 0',h(-33,0,'fa3155','a51143'))
    ligne('M-30 -11Q-17 -11 -4 0','910f3f',.78,.82)
    forme('M-2 0Q-10 -10 -12 -20Q-2 -18 3 -8L2 0Z',v(-19,0,'ea2545','900f40'))
    forme('M-1 0Q-5 -24 22 -33Q18 -29 17 -16Q12 -4 -1 0',gradient(-2,-30,17,-1,'fd3963','e31746','951148'))
    forme('M-1 0Q2 -17 22 -33Q12 -25 -1 0','871448')
    forme('M1 0Q19 -22 34 -13C23 -11 22 5 1 0',h(2,34,'a80e36','e41442','ff3b55'))
    ligne('M3 0Q15 -11 32 -13','801345',.95,.87)
    ligne('M-1 -5Q-4 -21 19 -32M4 -4Q14 -18 32 -14','ff5273',.66,.84)
  })
}
function galet(x,y,s,r=0) {
  groupe(c=>{
    c.translate(x,y)
    c.scale(s,s)
    c.rotate(r)
    lumiere(2,7,28,8,'131541',.83,.48)
    forme('M-19 -3L-14 -7 0 -12 16 -7 19 -2 18 2 6 8 -6 6 -19 1Z','1f205c')
    forme('M-19 -3L-9 0 0 1 0 7 -6 6 -19 1Z','34316c')
    forme('M-19 -3L-14 -7 0 -12 16 -7 19 -2 3 1 -4 1Z',v(-12,1,'8068c1','4e4995'))
    forme('M-14 -7L0 -12 16 -7 1 -4Z','7363b4')
    ligne('M-19 -3L-13 -7 0 -11 15 -7 19 -2 3 1 -5 1 -19 -3',h(-19,18,'8867ae','e17ab9','8f67bd'),1.08)
  })
}
function portail() {
  // Halo et lumière du passage devant le portail de jeu.
  lumiere(221,423,81,91,'ffb555',.26)
  lumiere(227,424,58,71,'ffe982',.18)
  groupe(c=>{
    c.translate(230,425)
    c.rotate(.13)
    {
      flou(3.2,()=>ovale(0,1,29,53,'ff8825',.29))
      ovale(0,0,29,53,'ffdf64',.29)
    }
    ovale(0,0,26,48,v(-48,48,'ffce57','ffb546','ffed8e'),.81)
    ovale(0,0,24,44,v(-45,46,'ff9538','fa5280','ffab5b'),.8)
    ovale(0,0,22.7,41,v(-42,45,'ff6278','d31149','ff6370'),.98)
    flou(1.7,()=>ligne('M-13 25C-32 -11 9 -55 18 -15Q27 11 8 24C-6 34 -17 6 -5 -4Q2 -14 5 1Q7 7 0 10','ffa4ac',3.3,.96))
    ligne('M-12 25C-30 -15 12 -52 18 -13C25 12 3 36 -6 20Q-13 10 -4 -3Q2 -9 3 4','ffb7a5',1.45,.75)
    for (const [x,y,r] of [[-13,-15,1],[9,-19,1.3],[15,8,1.5],[-5,24,.82],[-12,9,.99],[2,4,2.1],[-26,-29,1.8],[17,39,1.55],[8,-47,2]]){
      lumiere(x,y,r*3.1,r*4.4,'fff8c6',.81)
      ovale(x,y,r*.72,r*1.14,'fffdd7')
    }
    ovale(0,0,25.9,46.6,'fffab5',.065)
  })
  flou(1.9,()=>ligne('M213 476Q185 449 215 396Q230 371 246 389','ffffae',4.2,.96))
  ligne('M218 477Q188 459 210 403Q224 371 245 387','fff9a0',2.45,.88)
  lumiere(203,449,14,48,'ffdc4c',.41)
  lumiere(241,423,12,56,'ffbdaf',.19)
  for(const [x,y] of [[201,433],[244,382],[242,475],[179,417],[183,453],[258,434]]){
    lumiere(x,y,5,8,'fff496',.63)
    ovale(x,y,1.2,1.2,'fffddc')
  }
}
function serre(){
  lumiere(1419,460,35,26,'ffe657',.51)
  lumiere(1459,403,44,52,'faff2f',.14)
  lumiere(1459,426,35,20,'ffc72d',.42)
}
function ombre() {
  lumiere(57,26,56,25,'161642',.78,.45)
  ovale(56,25,41,20,'202054',.32)
}
const calques = {
  portail: [[124,328,202,192],portail],
  serre: [[1380,345,130,148],serre],
  ombre: [[0,0,114,52],ombre],
}
module.exports={feuilles,galet,calques}
