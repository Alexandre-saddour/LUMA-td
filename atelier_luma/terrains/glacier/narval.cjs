// Le dos porte une petite constellation. La queue et la nageoire pivotent
// à leur naissance, les yeux se ferment sous la même lumière que la joue.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile}=require('../pont/glace.cjs')

function defense(){
  const s='M47 -49C57 -62 116 -87 146 -98Q151 -99 149 -95C134 -79 90 -43 78 -33Z'
  ligne(s,'6f4981',4)
  forme(s,gradient(91,-74,108,-51,'fff9da','ffd459','ed6c41','a34354'))
  masque(s,()=>{
    for(let i=0;i<6;i++)poser(132-i*13,-93+i*6,1,()=>{
      const k=10+i*3
      forme('M-3 -3Q6 1 4 '+k+'Q10 -2 -1 -4Z','b75237',.79)
      ligne('M-5 -3Q4 1 2 '+k,'fffbbd',2.4,.86)
    })
    ligne('M75 -57L146 -97','fffbe7',3.3,.86)
  })
  etoile(145,-96,9,'fff6ce')
}
function peau(){
  return gradient(-4,-77,14,55,[0,'59f4f3'],[.19,'219eed'],[.5,'3651d4'],[.76,'633ec1'],[1,'e680cf'])
}
function queue(){
  const s='M31 13Q-14 12 -29 -16C-43 -17 -77 -33 -78 -64Q-78 -74 -71 -68C-46 -49 -33 -67 -20 -41C-21 -69 -6 -63 4 -82Q12 -96 15 -75C21 -47 11 -28 -5 -20Q-2 -7 32 -9Z'
  ligne(s,'4a358e',2.5)
  forme(s,v(-83,3,'82ffff','22c3ec','335cdb','4844ba','6941b7'))
  masque(s,()=>{
    forme('M-84 -76Q-34 -40 -18 -21C-20 -51 14 -76 12 -92L-18 -107L-98 -100Z','c9ffff',.83)
    forme('M-21 -23Q-42 -47 -68 -44Q-57 -30 -21 -23Z','1c54cc',.72)
    forme('M-13 -23Q9 -37 11 -58Q-2 -44 -13 -23Z','125dc9',.61)
    ligne(s,v(-86,-10,'fffcfa','5effff','cfabff'),3.1,.86)
  })
  for(const [x,y,r] of [[-55,-44,3],[-44,-39,1.8],[5,-55,3],[-1,-43,1.6]])ovale(x,y,r,r,'d0ffff',.8)
}
function nageoire(){
  const s='M-14 -7C-39 6 -52 28 -90 30C-102 32 -90 52 -57 54C-32 56 1 36 7 11Q10 -14 -14 -7Z'
  ligne(s,'483da0',2.5,.76)
  forme(s,v(-7,54,'2a5ad4','4d42b7','7360de','7edfff'))
  forme('M-96 30C-57 60 -14 27 -3 3C-18 25 -57 22 -83 29Z',gradient(-58,27,-53,51,'2918a900','2dccff'),.83)
  ligne('M-93 36Q-74 60 -33 46','c4feff',2.7,.87)
  etoile(-45,29,6,'a8fff3')
  ovale(-57,32,1.8,1.8,'ffffff')
  ovale(-34,23,2.1,2.1,'ffffff')
}
function corps(){
  forme('M63 40C83 40 95 74 119 56Q120 97 55 74L28 50Z',v(50,90,'43207b','494bd3','6bd9f8'))
  defense()
  const s='M-109 -6C-66 6 -63 -53 -10 -73C61 -101 122 -49 116 11C112 52 76 74 19 75Q-43 76 -71 38Q-88 20 -109 13Q-116 5 -109 -6Z'
  lumiere(2,-32,177,109,'72b5ff',.26)
  ligne(s,'35258e',2.4)
  forme(s,peau())
  masque(s,()=>{
    lumiere(56,-28,83,60,'62f9ff',.46)
    lumiere(-4,20,78,36,'192091',.54)
    forme('M-145 -6Q-84 23 -36 -2C-76 25 -28 60 17 74H-136Z','743ebe',.63)
    forme('M-95 5Q-69 7 -39 -37Q4 -88 67 -57L92 -38L118 -31L102 -101H-80Z',
      gradient(1,-73,15,-42,'fff9d6','71fff9','5fd4ff00'),.91)
    forme('M-13 -65Q19 -83 50 -64Q19 -70 -13 -65Z','ffffff',.87)
    // Plis de la gorge, derrière le sourire.
    const ventre='M-117 10C-36 19 -46 53 24 31C39 26 56 20 80 22Q105 28 118 -6L140 80L-85 91Z'
    forme(ventre,v(10,79,'ffffee','faffff','c3e9ff','efcdff'))
    masque(ventre,()=>{
      for(let j=0;j<5;j++)poser(j*21,0,1,()=>ligne('M-40 23Q-35 69 -8 75',v(34,76,'4c93ed00','798ac8','b77fb4'),1.8,.54))
      ligne(ventre,'8bfdff',5,.54)
    })
    ligne(s,v(-78,72,'fffbd9','41effe','d4beff'),3.9)
  })
  // Recouvrir l'articulation par un dégradé de la peau, même en bout de course.
  forme('M-122 -1Q-106 -1 -84 -5L-83 19Q-102 10 -122 11Z',h(-122,-84,'413bc100','4946c3','4040bd00'),.91)
  // Taches nacrées et constellation en pointillés.
  const constell=[[-79,9],[-58,-5],[-40,-4],[-28,-28],[-5,-38],[5,-21],[27,-39]]
  ligne(constell,'8bfffd',1.45,.53)
  for(const [i,[x,y]] of constell.entries()){
    if(i===3 || i===5)etoile(x,y,i===3?10:7,'fff5b9')
    else ovale(x,y,2.9,2.9,'cdffff')
  }
  for(const [x,y,k] of [[-54,-16,3],[-42,-24,2],[-16,-48,3],[-3,-57,2],[18,-50,5],[29,-54,2.3],[54,-36,3.8],[64,-33,2]]){
    ovale(x,y,k,k*.87,'a7fffc',.78)
  }
  // Les petites fossettes se détachent aussi à la taille de l'atlas.
  lumiere(38,17,26,15,'ff659e',.67)
  ovale(38,17,12,6.6,v(9,24,'ff84ab','ff97bd'))
  for(let i=0;i<3;i++)ligne([[33+5*i,15],[31+5*i,19]],'ffdfda',1.9)
  ligne('M76 11C80 23 98 21 102 9','181650',4.3)
  ligne('M75 12C81 24 98 22 101 13','ffaded',1.2,.73)
  ligne('M40 -22Q45 -28 53 -24','224880',3.4)
}
function oeil(){
  ovale(0,0,10.8,12.7,v(-13,13,'121339','110e48','41378f'))
  ovale(-2.7,-5,4.1,4.1,'ffffff')
  ovale(4,3,2.3,2.3,'a6ffff')
  ligne('M-6 7Q0 14 6 8','8888fa',1.9)
}
function repos(){
  ligne('M-9 0Q-1 13 9 0','181650',4.5)
}
module.exports={corps,queue,nageoire,oeil,repos}
