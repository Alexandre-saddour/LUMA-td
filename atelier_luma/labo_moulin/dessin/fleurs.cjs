const {forme,v,h,gradient,ovale,lumiere,masque,groupe}=require('../../commun/pinceaux.cjs')
const {placer}=require('../../labo_nacre/dessin/vegetation.cjs')

function cerisier(){
  // Branches et feuillage partagent le même point d'appui sur la colline.
  const dos='M-81 -80Q-77 -96 -62 -96Q-59 -122 -31 -119C-18 -143 20 -139 32 -117C47 -120 63 -110 63 -92C101 -77 66 -32 40 -42C-16 -21 -86 -35 -81 -80Z'
  forme(dos,h(-82,78,'ffc7cc','ffb1c6','ff82af'))
  masque(dos,()=>{
    forme('M-86 -47Q-82 -91 -58 -92Q-46 -122 -28 -115Q-9 -143 27 -128L73 -115V-16H-85Z',gradient(-30,-114,2,-52,'ffa2be','ff7ead','ff4387'))
  })
  forme('M-50 -54C-24 -58 18 -61 52 -57Q44 -29 12 -34L-28 -31Z','ed2877')
  forme('M-10 -1L-7 -35Q-18 -40 -39 -64L-27 -68 -8 -47 -10 -73 8 -73 6 -47Q25 -57 39 -80L45 -71C32 -47 10 -37 8 -32L9 0Z',v(-74,-1,'111769','171d68','131e70'))
  forme('M-9 -2L-6 -38 -3 -42 -4 -1Z','262784')
  for(const [x,y,a,b] of [[-60,-70,24,24],[-38,-57,20,19],[53,-68,26,23],[-34,-74,15,12],[33,-80,18,16],[0,-79,25,22]]){
    ovale(x,y,a,b,gradient(x-7,y-b,x+5,y+b,'ff80b0','ff568d','fa387e'))
    ovale(x-1,y-2,a*.95,b*.89,h(x-a,x+a,'ff76a7','fe528f'))
  }
  forme('M-84 -76Q-81 -95 -61 -96Q-59 -123 -30 -119Q-21 -135 4 -135Q-18 -130 -27 -115Q-50 -119 -58 -92Q-78 -92 -84 -76Z','ffd7c7')
  forme('M-80 -79C-69 -94 -55 -78 -48 -76Q-51 -65 -56 -64Q-63 -89 -80 -72Z','ff87ad',.59)
  lumiere(-28,-103,64,39,'ffb6bf',.22)
}
function marguerite(x,y,k,jaune=false){
  placer(x,y,k,()=>{
    for(let i=0;i<5;i++){
      const a=i*Math.PI*.4
      groupe(c=>{
        c.translate(21*Math.sin(a),-16*Math.cos(a))
        c.rotate(a)
        ovale(0,0,10.6,13,jaune?'ffc904':'f3d9d4')
        ovale(0,-1,10.9,13,jaune?gradient(-6,-11,3,7,'fff02a','ffdd04','ffc200'):v(-14,6,'fffffd','fffbee','ffeedc'))
      })
    }
    ovale(0,1.3,12.4,9.9,'ef9e02')
    ovale(0,0,12.1,9.5,gradient(-9,6,6,-6,jaune?'fff9c9':'ffbc06',jaune?'fff9f0':'ffda08'))
    lumiere(-5,-4,9,7,'fff5ab',.5)
  })
}
function feuillage(x,y,k=1,sens=1){
  placer(x,y,k,()=>{
    ovale(12,-5,51,10,'075c5e',.43)
    forme('M-45 -8C-59 -21 -36 -41 -23 -29C-23 -45 1 -47 7 -29C20 -61 53 -42 46 -20Q64 2 6 -1Q-32 4 -45 -8Z',v(-41,-2,'d7d33c','61b632','008246','007351'))
    forme('M4 0Q-7 -14 14 -25Q33 -34 39 -14C49 -24 68 -14 52 -5Q40 0 4 0Z',v(-28,-1,'36ad4c','07874d','026242'))
    forme('M-48 -8C-30 -30 -4 -2 0 -21Q11 -42 23 -30Q7 -18 13 -1Q-19 4 -48 -8Z',gradient(-45,-21,3,2,'4bb537','0c9151','006549'))
    forme('M1 -20Q12 -52 35 -42L46 -35Q24 -35 19 -23Z','ffdb51',.63)
  },sens)
}
function bouquet(x,y,k,jaune=false){
  placer(x,y,k,()=>{
    ovale(8,-6,55,11,'066249',.43)
    forme('M-5 -3Q-54 -34 -42 -35Q-19 -41 -4 -24Q-20 -56 6 -53Q15 -52 15 -34C34 -51 64 -47 36 -11Q19 -1 -5 -3Z',v(-45,-5,'a9c51a','3fa931','078545'))
    forme('M-42 -9Q-25 -26 -7 -10L0 0Q-41 0 -42 -9Z',h(-38,1,'098c46','00694a'))
    forme('M-31 -28C-25 -39 -9 -31 -3 -9L-4 -1Q-6 -19 -31 -28Z','0a8747')
    forme('M-2 0Q-6 -25 -3 -46H3L5 -12C13 -33 29 -37 44 -33Q30 -31 25 -15C47 -27 52 -9 31 -4Q17 0 -2 0Z',v(-39,1,'095947','007a41','00523e'))
    marguerite(0,-49,1,jaune)
  })
}
function fleurs(){
  feuillage(1137,153,.65)
  feuillage(1173,154,.54,-1)
  marguerite(1141,140,.34,true)
  feuillage(970,198,.51)
  feuillage(1441,215,.3,-1)
  feuillage(1342,190,.65)
  marguerite(1367,207,.31,true)
  marguerite(934,180,.28,true)
  groupe(c=>{
    c.translate(712,171)
    c.scale(1,.93)
    ovale(5,-3,74,9,'217650',.54)
    feuillage(-13,0,1.15)
    bouquet(-42,-1,.59,true)
    bouquet(41,0,.54,true)
    bouquet(0,5,.72,true)
  })
  // Touffe au bord du petit cratère.
  forme('M372 593Q384 575 393 594C398 572 422 583 411 594Q433 594 416 601L388 605Z',v(578,606,'42ae71','0b5977'),.6)
  groupe(c=>{c.translate(233,517);c.rotate(.32);feuillage(0,0,.69)})
  feuillage(105,706,1.02,-1)
  feuillage(139,721,.76,-1)
  bouquet(98,709,.69)
  marguerite(120,678,.37)
  marguerite(76,671,.37)
  feuillage(522,751,.67,-1)
  bouquet(527,753,.49)
  feuillage(666,824,.93)
  bouquet(651,826,.8)
  bouquet(927,774,1)
  feuillage(1105,811,1.08,-1)
  bouquet(1089,816,.82)
  marguerite(1128,782,.54)
  feuillage(1514,648,1.06)
  bouquet(1502,655,.82)
  marguerite(1542,619,.52)
}
module.exports={cerisier,marguerite,feuillage,bouquet,fleurs}
