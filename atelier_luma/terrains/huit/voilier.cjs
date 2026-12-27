// Le repère du voilier est à l'aplomb du mât, sur sa ligne de flottaison.
// La toile et le fanion ont leurs propres points d'attache sur le mât.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function or(x,y,r){
  poser(x,y,r/10,()=>{
    ovale(0,1,11,11,'c26026')
    ovale(0,0,10.5,10.5,gradient(-5,-10,5,8,'ffff85','ffc700','ee7402'))
    ovale(-3,-4,4.7,4.4,'fff597')
    ovale(-5,-6,2.4,2.2,'ffffff')
    forme('M-3 9Q6 10 10 -1Q10 10 -3 9Z','fff05b')
  })
}

function coque(){
  forme('M-153 -69C-97 -39 31 -88 74 -71Q49 -11 -62 -19Z',v(-76,-23,'f6a92a','8a3d29','411c59'))
  ligne('M-148 -67C-106 -30 16 -92 73 -72','fff387',6.5)
  ligne('M-143 -62C-83 -36 32 -87 70 -69','a34b29',3.3)
  ligne('M0 -47V-258','6d3548',8.4)
  ligne('M-1 -50V-257',v(-257,-47,'ffcf38','e59124','af4527'),5.1)
  ligne('M-2 -57V-247','ffef85',1.8,.85)
  for(const z of [-240,-218,-68]){
    ligne([[-4,z],[4,z-1]],'9d4523',7)
    ligne([[-5,z-2],[4,z-3]],'ffbb29',5.4)
    ligne([[-5,z-4],[3,z-5]],'fff478',1.6)
  }
  or(0,-258,10)
  forme('M-132 -51L-118 -58L-56 -61L-50 -43Z','ffc343')
  forme('M-51 -33V-56Q-54 -66 -41 -66L-7 -67L-12 -36Z','a54425')
  forme('M-45 -34V-59L-13 -62L-14 -36Z',v(-60,-36,'1647c4','082581'))
  const bord='M-153 -71C-149 -12 -107 14 -33 4C56 -3 76 -27 80 -85C58 -56 -83 -37 -153 -71Z'
  forme(bord,v(-73,2,'08165e','0836a6','0a62d8','0553cd','002881'))
  masque(bord,()=>{
    forme('M-161 -76Q-120 9 -15 5L-134 18Z',v(-60,3,'f8c13a','e26418','ff9c08'))
    forme('M-132 -54C-94 1 32 -18 88 -63C64 -4 -56 17 -140 -16Z',h(-134,65,'1c5ff2','1a81f6','1842c1'),.91)
    ligne('M-129 -32C-73 -3 27 -12 74 -55','072aa0',3.2)
    ligne('M-113 -10Q23 19 67 -43','4288ff',2.4,.74)
    forme('M-98 -54L-69 7H-46L-64 -48ZM20 -48L7 6H26L40 -54Z','58bdff',.18)
    ligne('M-141 -45C-93 -22 51 -28 74 -60','001a73',6,.79)
  })
  const liston='M-161 -63C-186 -61 -167 -99 -149 -72C-126 -39 48 -46 67 -76C61 -96 91 -98 79 -77C56 -23 -129 -19 -151 -56Q-153 -66 -161 -63Z'
  forme(liston,v(-89,-35,'fff57c','f79310','f48a19','fcbe44'))
  ligne('M-163 -64C-187 -68 -166 -98 -149 -72C-126 -39 48 -46 67 -76C61 -96 91 -98 79 -77','fff09d',4)
  ligne('M-150 -56C-111 -16 47 -26 76 -70','c85217',3)
  ligne('M-136 -55Q-91 -28 -15 -45','fff191',3)
  ligne('M-163 -65Q-169 -76 -162 -76Q-157 -76 -156 -71','dc7413',4)
  or(-21,-22,10)
  or(11,-25,9.3)
  lumiere(-25,-26,43,17,'fff99d',.13)
}

// Le guindant reste fixe quand la voile se creuse sous la brise.
function voile(){
  const toile='M0 0C-127 19 -199 181 56 152C-18 126 -35 73 0 0Z'
  forme(toile,gradient(-108,56,30,125,'fffde9','fff8cd','ffdc70','ffb726'))
  masque(toile,()=>{
    forme('M0 0C-91 46 -141 160 60 152L17 132L-15 76Z',v(0,159,'fff988','ffdf54','ffc024'))
    forme('M1 -2C-75 87 -52 127 61 153L15 7Z',h(-48,33,'ffc441','ffdc64','ffee93'))
    ligne('M0 1C-91 46 -141 160 60 152','fffcbe',2.2)
    ligne('M0 0Q-104 114 60 152','f7a932',1.7)
    lumiere(-92,63,92,61,'ffffff',.42)
    ligne(toile,'fff8df',3.9)
  })
}
function fanion(){
  forme('M0 0C37 -22 48 -1 72 -9C89 -15 102 -16 116 -9C95 -10 88 4 70 9C42 18 36 -6 0 12Z',v(-13,15,'ffb6a9','ff607e','fa4468','dd265c'))
  forme('M0 0C37 -22 48 -1 72 -9C89 -15 102 -16 116 -9C88 -13 76 9 56 2Q21 -10 0 3Z','ffc0b0',.79)
  forme('M0 1Q36 -11 40 7Q28 -2 0 12Z','e22b58',.71)
}
const mouillage=[1186,847,.74,.535]
const bateau=[
  ['Coque',[-183,-276,280,296],coque,[0,0,1]],
  ['Voile',[-135,-6,204,182],voile,[0,-219,1]],
  ['Fanion',[-5,-22,136,51],fanion,[3,-239,1,.40]]
]
module.exports={bateau,mouillage}
