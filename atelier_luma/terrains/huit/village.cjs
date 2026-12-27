// Le hameau se lit en trois étages. Les maisons partagent une façade
// bleue à hublot et un dos de coquille strié, orienté vers la mer.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,masque,banc}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {parasol}=require('../../labo_trois_lunes/dessin/coquilles.cjs')
const {arbre,cerisier,buisson,bouquet,palme}=require('../jardin/flore.cjs')
const {rocher}=require('../jardin/ile.cjs')

function maison(x,y,k){
  poser(x,y,k,()=>{
    ovale(0,0,95,13,'5349af',.59)
    const s='M-102 0C-101 -72 -39 -113 12 -103Q93 -92 90 -7Q55 3 -102 0Z'
    forme(s,gradient(-62,-76,-8,12,'fffef4','ffeddd','faf0ec','e8c1ea','b78ddd'))
    masque(s,()=>{
      for(let i=0;i<5;i++)poser(i*19,0,1,()=>{
        forme('M-97 5Q-77 -118 42 -113C-49 -110 -82 -41 -89 6Z',v(-103,1,'ffb3cf','f1b1cf','c79cdf','a481cb'))
        ligne('M-88 -12Q-71 -98 5 -107','fffff2',3.4,.74)
      })
      forme('M-51 9C-42 -114 92 -121 94 -5Z',gradient(-32,-76,27,5,'ffe7e0','fffbed','e6c6e8','d6aadb'))
      forme('M-42 9C-37 -103 87 -112 87 -4L74 0C64 -95 -36 -87 -35 7Z',v(-90,1,'ffe0d7','f1bddd','a688d5'))
      const porte='M-31 6C-36 -85 76 -112 76 1Z'
      forme(porte,h(-29,72,'052f9c','0053de','0964ed','0234ad'))
      forme('M-31 7C-39 -57 34 -113 69 -40C36 -93 -20 -39 -18 5Z',v(-69,1,'07116e','0032aa','004edf'))
      ligne('M-14 3V-16Q-15 -36 -3 -34Q6 -33 6 -21V3','1135a6',2)
      ovale(-12,-19,3.8,5.7,'032890')
      ovale(-12,-22,2,2.4,'1a86ee')
      const a=26,b=-44
      ovale(a,b,20,20,'062399')
      ovale(a,b,18.3,18.7,v(-62,-26,'ff9c02','ffef48','ffa000'))
      ovale(a,b,16,16,gradient(19,-59,33,-29,'fff463','fffc68','ffb51c'))
      ligne('M26 -62V-27M8 -43H44','eb5b22',2.8)
      lumiere(a,b,34,32,'ff9f15',.32)
      lumiere(a-8,b-8,8,7,'fffbd3',.69)
      ligne('M-34 -8Q-29 -73 27 -74','ffcae5',1.8)
    })
    ligne('M-82 -58Q-45 -109 7 -103','fffcf2',3)
    forme('M-39 1L83 -4L95 1L-14 8Z','fff1ce',.7)
  })
}
function etal(){
  ovale(-9,2,67,9,'733785',.37)
  for(const x of [-48,39]){
    ligne([[x,0],[x,-50]],'934a36',6.9)
    ligne([[x-1,0],[x-1,-50]],'ffbf70',3.8)
  }
  forme('M-59 -50L-42 -69L23 -71L49 -55Z',v(-72,-48,'fffb64','ffac05'))
  for(let i=0;i<6;i++)poser(-57+17.5*i,-51-i*.7,1,()=>{
    forme('M0 0L17 0V6Q9 15 0 7Z',v(0,12,...(i%2?['fff5ab','ffbc23']:['ffb31e','eb690b'])))
    if(i%2)forme([[0,0],[17,0],[18-i*6,-15],[8-i*6,-15]],'ffef8a')
    ligne('M0 0H17','fff7b2',1.7)
  })
  forme('M-81 -19L-28 -18L-6 -26L-4 -5L-28 4L-79 0Z',v(-25,7,'ffb733','ce5d16','fe9e1d'))
  forme('M-30 -17L-8 -25V-4L-29 4Z','97452d')
  forme('M-75 -14L-32 -13L-31 -5L-75 -7Z','723864')
  for(const x of [-64,-51,-39])ligne([[x,-17],[x,-4]],'f8a435',4)
  for(const [x,y,r] of [[-60,-28,8],[-46,-32,7],[-34,-26,8],[-71,-23,6],[-54,-22,8],[-20,-23,6],[-40,-22,6],[-31,-21,6]]){
    ovale(x,y,r,r,gradient(x-3,y-6,x+2,y+5,'fffff4','ffe2ee','a690e0','514cb5'))
    ovale(x-3,y-3,1.8,1.8,'ffffff')
  }
  ligne('M-81 -18L-30 -16L-6 -24','ffbd51',4)
  ligne('M-22 -1V-50','99411f',6)
  ligne('M-23 -1V-49','ffcd81',3.6)
}

function hameau(){
  poser(-119,1,.93,arbre)
  buisson(311,197,1.07)
  buisson(343,174,.87)
  bouquet(349,174,.43,1,false)
  maison(483,185,.72)
  for(const x of [527,576,602,624])ligne([[x,166],[x,187]],'fff7d9',4.1)
  ligne('M527 165Q626 159 629 172Q641 184 559 183','f7aa63',4.5)
  ligne('M527 163Q626 157 629 170Q641 182 559 181','fffede',2.2)
  poser(582,188,.92,parasol)
  poser(538,192,.94,banc,.79,-.025)
  maison(402,215,.78)
  buisson(319,227,1)
  buisson(378,222,.53)
  bouquet(349,222,.62)
  bouquet(294,228,.55,-1,false)
  buisson(98,246,1.42)
  palme(84,242,.81)
  buisson(176,207,.96)
  bouquet(162,185,.49)
  maison(186,264,.95)
  buisson(101,261,.66,1,2)
  bouquet(126,257,.73)
  buisson(293,239,.5,-1)
  poser(263,265,.89,etal)
  buisson(79,288,1.22)
  maison(83,326,.99)
  bouquet(46,332,.71)
  buisson(-97,338,1.02,1,2)
  bouquet(-84,301,.89,-1,false)
  palme(-36,361,.81)
  bouquet(151,322,.41,-1)
  buisson(261,295,.51)
  bouquet(236,294,.46,1,false)
  buisson(402,252,.49)
  buisson(636,218,.77)
  cerisier(679,220,.71)
  buisson(675,232,.62)
  bouquet(708,236,.48,-1,false)
}

function bosquet(){
  buisson(1545,226,.76,-1)
  buisson(1599,212,.81)
  buisson(1701,261,1.24)
  cerisier(1794,293,.68)
  buisson(1806,301,1.01)
  cerisier(1650,256,.9)
  buisson(1598,246,.69)
  rocher(1633,258,.94)
  buisson(1696,274,.73,-1,2)
  bouquet(1565,242,.59,-1,false)
  buisson(1715,279,.59)
  buisson(1932,316,1.27)
  bouquet(1854,288,.78)
  cerisier(2075,295,1.31)
  buisson(2096,334,1.5)
  bouquet(1984,323,1,-1,false)
}
module.exports={bosquet,hameau}
