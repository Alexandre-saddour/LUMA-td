// Le fennec du Désert solaire garde le bord du plateau. Les pièces de
// l’animal partagent le repère du tapis, sauf les deux oreilles articulées.
const {forme,v,h,gradient,ligne,masque,poser,ovale,lumiere}=require('../../labo_desert/dessin/gres.cjs')

function tapis(){
  const etoffe='M-134 16Q-77 0 -49 -29Q44 -30 116 -57Q103 -31 67 -8C51 6 46 40 41 66Q-34 90 -95 88C-95 70 -91 55 -98 44Q-106 28 -134 16Z'
  poser(3,5,1,()=>forme(etoffe,'741136',.39))
  forme(etoffe,'ffcc50')
  masque(etoffe,()=>{
    forme('M-122 17Q-66 -5 -43 -26Q37 -25 108 -52Q93 -30 62 -8Q49 15 37 63Q-27 83 -92 84Q-85 29 -122 17',gradient(-30,18,-22,62,'18bea7','026887','013461'))
    forme('M-98 44Q-74 56 48 30Q75 3 127 -46V-86H-168V38Z',v(-44,54,'007e78','035971','17afa2'))
    ligne('M-81 85Q-75 56 -89 36L41 13Q31 36 29 68','ffc546',1.8)
    ligne('M-123 10Q-91 22 -79 49Q-56 46 -53 56L-5 46Q-4 35 46 26L56 -11L104 -47','ffe581',1.6)
    ligne('M-102 75L-69 70L-60 61L-49 66L-22 60L-10 50L0 55L53 42','f5aa46',1.7)
    for(const [x,y,k] of [[-34,55,1],[-72,58,.28],[8,43,.36]]){
      poser(x,y,k,()=>{
        forme('M0 -21L4 -7L12 -12L7 -4L24 0L6 4L13 12L4 7L0 21L-5 6L-14 12L-7 4L-24 0L-7 -4L-13 -12L-4 -7Z',v(-20,21,'ffff9b','ffdc64','fba52b'))
        forme('M0 -9L3 0L0 9L-3 0Z','fffac7')
      },k,-.2)
    }
    ovale(0,4,85,13,'132559',.72)
    ovale(0,-3,86,17,'042c49',.31)
  })
  for(const [x,y] of [[-94,87],[-32,81],[41,65]]){
    ligne([[x,y],[x-3,y+11]],'db6226',2)
    ovale(x-3,y+9,4.2,4.7,v(y+4,y+12,'fff2ad','ffbf22','dc591d'))
    forme(`M${x-4} ${y+12}q-5 3 -8 19q8 4 15 1q-2 -17 -7 -20`,h(x-12,x+3,'ef6828','ffda53','fd8c11','ce4333'))
  }
}

function corps(){
  const cape='M-64 -7C-100 -30 -19 -75 28 -61C70 -51 79 -22 60 -7Q49 8 7 3Z'
  forme(cape,gradient(25,-65,43,-5,'fff89e','ffbf53','f98431','b33d26'))
  masque(cape,()=>{
    forme('M-55 -48C-7 -10 -37 -11 0 -4C-3 -18 13 -46 53 -37Q35 -43 34 -53Q84 -31 54 1H-52Z',v(-41,1,'eb752c','ba4532','752342'))
    forme('M4 -9C8 -51 69 -48 60 -17Q48 -43 19 -28Z','ffb138')
    forme('M-74 -8Q-12 15 20 -29Q49 -10 52 -1V6H-69Z','fff6c1',.84)
    lumiere(15,-58,44,24,'fff7bd',.69)
  })
  ligne('M-32 -54C3 -75 57 -58 66 -32','fffac8',2.2)
}
function queue(){
  const s='M64 -34C83 -14 71 8 28 9C-19 9 -34 23 -56 6C-28 3 -35 -10 -4 -14C19 -17 55 -2 64 -34'
  forme(s,v(-30,14,'fff18c','ffc24b','fb8632','c54a24'))
  masque(s,()=>{
    forme('M-70 -36H12L5 -12L17 -10L5 -4L20 -3L8 4L23 10V36H-70Z',v(-16,14,'fffecb','fff1b6','fcb369'))
    forme('M-29 -6C0 -27 52 4 64 -31C55 8 -6 -21 -29 -6','fffaa2')
    forme('M-44 10C-2 0 56 12 69 -14Q58 8 29 18H-40Z','cd5132',.42)
  })
  ligne('M-12 -12C8 -18 36 -4 54 -19','fffa9b',1.8)
}

function oreille(){
  const contour='M-5 15C-19 2 -24 -34 -19 -50Q-15 -54 -11 -51C12 -35 24 -7 15 11L4 21Z'
  forme(contour,gradient(-8,-44,7,9,'fff6ba','ffbc5f','fb802b'))
  forme('M-2 12C-15 -2 -16 -33 -14 -45C4 -29 15 -3 9 10Q3 13 -2 12',v(-43,11,'c94b55','ff8790','ffb181'))
  forme('M-4 4Q-7 -1 -7 -17L0 -9L1 -18Q10 1 11 8L0 13Z','fff3b7')
  ligne('M-12 7C-22 -13 -24 -54 -16 -51Q-9 -49 1 -37','fffcc8',2.2)
}
function museau(){
  const s='M-32 -17Q-27 -35 -11 -39C7 -49 33 -39 39 -24L44 -26L42 -19L47 -17Q43 1 18 2C-7 2 -18 9 -31 -3L-38 -3Q-38 -10 -32 -17'
  forme(s,v(-40,4,'ffdd74','ff9c40','df522c'))
  masque(s,()=>{
    forme('M-37 -25Q-21 -23 -18 -14Q-9 -24 7 -21Q31 -15 43 -28L50 -5Q12 18 -44 7',v(-22,5,'fffdd2','fff1be','ffc18d'))
    forme('M-13 -42L-8 -31L-13 -24L-19 -31Z','fff9bc')
    forme('M30 -27L42 -34L51 -12Q35 1 12 -5Q26 -7 35 -17L30 -17L39 -26Z','fff1b2')
    ovale(11,-11,6,2.8,'ff917a',.67)
    ovale(-30,-9,4,2.1,'ff8c83',.72)
  })
  ligne('M-30 -15Q-27 -10 -22 -14M-9 -15Q-3 -9 5 -16','532342',2.8)
  forme('M-22 -8Q-17 -12 -11 -9Q-14 -2 -19 -4Q-22 -6 -22 -8','481939')
  for(const [x,y] of [[-34,2],[-7,2]]){
    ovale(x+1,y+2,11,4,'782942',.55)
    ovale(x,y,10,5,v(y-5,y+5,'fffbd4','ffdda4'))
    ligne([[x-4,y],[x-4,y+3]],'edaa72',1.3)
  }
}

const gite=[1585,758,.88]
const pieces=[
  ['Tapis',[-140,-62,265,186],tapis],
  ['Dos',[-83,-72,169,86],corps],
  ['Queue',[-61,-43,144,72],queue],
  ['OreilleGauche',[-28,-57,54,83],oreille,[-75,-40,1,-.28]],
  ['OreilleDroite',[-28,-57,54,83],oreille,[-23,-41,-1,.38]],
  ['Museau',[-52,-50,108,66],museau,[-50,-3,1,-.02]]
]
module.exports={pieces,gite}
