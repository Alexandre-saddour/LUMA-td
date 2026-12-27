const {poser,forme,ligne,v,h,lumiere,masque,ovale,gradient,plaque} = require('./glace.cjs')

// Le phoque est dessiné en pièces séparées. La queue reste derrière le corps,
// la tête suit le cou et les yeux se ferment sous les paupières.
function glacon(){
  plaque(0,0,254,64,25,771)
  lumiere(-4,0,112,25,'216ccd',.65)
  ovale(-8,2,80,10,'496dce',.4)
  ovale(-16,1,62,7,'153788',.35)
}
function nageoires(){
  const s='M-10 -5C4 -11 9 -34 26 -33C39 -33 32 -17 22 -11C37 -20 48 -13 43 -5Q37 6 0 7Z'
  forme(s,gradient(15,-27,22,6,'fffaf0','b3d4ff','85a8e8','536dc7'))
  ligne('M4 -16C17 -35 29 -36 32 -29M27 -12Q39 -17 43 -10','fff1ce',2)
  ligne('M13 -7Q19 -8 24 -13','4669ab',1.8,.7)
}
function corps(){
  const dos='M-46 -25C-34 -72 23 -82 48 -58C68 -40 54 -26 81 -26Q94 -5 49 -3C29 -1 4 8 -38 -3Z'
  forme(dos,v(-66,2,'fff7e6','f9fbff','cee7ff','819ce2'))
  masque(dos,()=>{
    lumiere(-32,-45,72,65,'677dc6',.81)
    ligne(dos,v(-65,1,'fff1cb','ffffff','8292d1'),4,.76)
    for(const [x,y,w] of [[20,-56,4.4],[32,-52,3.8],[29,-44,3],[46,-36,5],[57,-31,2.4],[43,-28,3.1],[50,-22,2.1]]){
      ovale(x,y,w,w*.64,'9bb4dc',.59)
    }
  })
  // Pointe de l'écharpe sous la joue et pli du revers.
  forme('M-28 -29Q-9 -32 7 -33C12 -19 40 -17 51 -18L45 -8L50 -3Q24 1 4 -8L-11 0Z',v(-28,-3,'bb173e','f62c52','c01a48'))
  ligne('M39 -17L35 -4M31 -19L28 -6','ffba59',3)
  forme('M-10 -50Q6 -47 4 -30C5 -16 -12 -3 -28 -5L-29 -28Z',h(-23,7,'7b1640','ff4758','cc2047'))
  const aile='M19 -18C20 -3 1 11 -15 10C-31 9 -30 -5 -15 -10L5 -25Z'
  forme(aile,gradient(-1,-18,5,10,'ffffff','e0efff','8dadf5'))
  ligne('M20 -17C20 -5 2 9 -12 10Q-25 11 -25 0','5e81c3',1.6,.7)
  ligne('M-19 6L-14 3M-12 8L-7 5','88a5d7',1.5)
  ovale(-62,-3,19,10,v(-11,9,'fcfdff','b6d8ff','7793df'))
  lumiere(5,-26,13,14,'ffaf47',.8)
  ovale(5,-26,6,6,v(-31,-21,'fff6a6','ff9914'))
  ligne('M5 -26V-22','81412b',1.7)
  ovale(3,-29,2.4,1.3,'ffffe1')
}

function tete(){
  const s='M-48 5C-53 -23 -33 -48 -4 -49C24 -50 45 -33 44 -3Q46 27 16 32C-19 39 -45 31 -48 5Z'
  forme(s,v(-49,34,'fff1da','fffdf3','f4faff','bad6ff','8eade8'))
  masque(s,()=>{
    lumiere(-22,-7,63,61,'ffffff',.92)
    ligne(s,v(-45,29,'ffebc1','f5fbff','8fabed'),3,.74)
    for(const x of [-32,23]){
      lumiere(x,11,15,9,'ff9b9f',.94)
      ovale(x,11,8.5,4.2,'ff9ea9',.57)
      ligne([[x-4,9],[x-5,12]],'fff4dc',1.3)
      ligne([[x,9],[x-1,12]],'fff4dc',1.3)
    }
  })
  forme('M-19 -37Q-15 -54 0 -57Q-5 -54 -6 -49Q4 -55 15 -52C7 -51 5 -40 6 -37Z',v(-57,-37,'fff0d6','fffefa'))
  for(const s of [-1,1])poser(-6,16,s,()=>{
    ligne('M17 2Q32 0 49 9M18 5Q37 8 45 15','4464ae',1.05,.75)
    ovale(7,1,10,7,'ffffff',.83)
    for(const [x,y] of [[9,1],[13,3],[8,5]])ovale(x,y,.9,.9,'6b84a3')
  })
  ligne('M-13 12Q-8 19 -6 10Q-5 18 2 13','293661',2.2)
  forme('M-12 8C-14 3 2 3 0 8Q-6 16 -12 8Z','242451')
  ovale(-7,6,2.6,.9,'9194c4')
}
function yeux(ouvert){
  for(const x of [-27,15]){
    if(ouvert){
      ovale(x,0,6.7,8.7,v(-9,9,'111b47','24244d','0f6c99'))
      ovale(x-2,-4,2.65,2.65,'ffffff')
      ovale(x+2,3,1.42,1.42,'99ffff')
    }else{
      poser(x,0,1,()=>ligne('M-7 0Q0 8 7 0','27315a',3.3))
    }
  }
}
module.exports={glacon,nageoires,corps,tete,yeux}
