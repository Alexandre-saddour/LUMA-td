// Le renard suit du regard une étincelle. Les silhouettes se prolongent
// au-delà de leurs articulations pour que le cou et la queue restent fermés.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile,stalactite}=require('../pont/glace.cjs')
const givre=(y,t)=>v(y,t,'fff8df','ffffff','dcefff','9fc6ff','8a85ed')

function ilot(){
  const s='M17 814Q27 879 74 889Q104 918 145 921Q192 959 234 890Q271 875 306 812Z'
  forme(s,h(20,305,'21b9fd','25eefe','3270ed','11b2fe','1760d6','08dff3','8ef4fe','2d56ca','04aefe'))
  masque(s,()=>{
    forme('M41 821L163 937L61 905Z',v(803,920,'2822ad','04dbff'))
    forme('M113 807L217 961L121 869Z',v(806,922,'0660db','44ffff'))
    forme('M246 818L194 926L317 805Z',v(817,922,'1247c1','3af5fe'))
    forme('M147 812L160 921L209 852Z',v(810,934,'0257bb','07a3ef','90ffff'))
    forme('M10 806H318Q267 843 152 855Q42 845 10 806Z',v(814,861,'4826a3','163eaa','00c5fb00'))
    ligne(s,'8feeff',4)
  })
  stalactite(55,835,12,53)
  stalactite(66,839,8,36)
  stalactite(250,838,15,51)
  const haut='M16 816C10 795 58 803 69 788C91 758 132 786 165 788C206 791 304 781 307 810C309 834 257 826 230 841Q210 853 157 842C102 829 80 852 54 833Q23 837 16 816Z'
  poser(0,7,1,()=>forme(haut,v(807,857,'bee4ff','478bea')))
  forme(haut,v(776,845,'ffebed','b2ceff','869bf0','d5e6ff'))
  ligne(haut,v(799,848,'fff5e3','ffffff','8bedff'),3)
  forme('M18 816Q60 791 122 803L209 813Q164 834 106 814Q79 804 18 816Z',h(21,167,'fff7e6','dff2ff','ccccff'))
  ovale(153,819,108,11,'6051bb',.43)
  lumiere(182,817,108,26,'3730b5',.7)
  forme('M192 844Q214 815 265 815Q266 806 289 806Q306 808 307 812Q299 826 258 830Q224 850 192 844Z',v(806,844,'fff6e8','e4faff','90bbff'))
  lumiere(128,919,69,42,'00edff',.45)
}

function queue(){
  const s='M17 -26C-19 -58 -43 -3 -88 -46C-106 -62 -90 -98 -103 -117Q-103 -104 -114 -99Q-154 -71 -144 -39L-151 -46C-139 23 -20 36 17 -13Z'
  ligne(s,'4a3da9',3.3,.74)
  forme(s,gradient(-97,-102,-57,16,'e0fff8','47faf3','4ea2ff','7c55d8','766ee0'))
  masque(s,()=>{
    forme('M-150 -79Q-156 0 -29 9Q-41 27 -128 17Z',v(-85,6,'b2ffff','8eb4ff','5854b8'))
    forme('M-139 -18Q-120 12 -52 0C-154 -4 -129 -86 -79 -82L-110 -139L-183 -51Z',v(-112,-10,'fff7da','ffffff','a9edff','448cfe'))
    forme('M-102 -123Q-140 -66 -110 -25L-109 -40Q-91 -14 -71 -17Q-81 -21 -86 -36Q-74 -23 -51 -22L-71 -83Z',v(-109,-14,'fff4dd','ffffff','a8f3ff'))
    forme('M-91 -68Q-105 -19 -44 -7Q-12 1 4 -14Q-39 -2 -94 -55Z','32cefd',.93)
    ligne(s,v(-106,17,'fff8d8','d4ffff','8c9feb'),4.6)
    for(const [x,y,k] of [[-111,-21,5],[-77,-8,3],[-126,-51,3],[-103,-14,2]])etoile(x,y,k)
  })
}
function corps(){
  const s='M-53 -22Q-42 -53 -6 -63Q49 -72 67 -29Q78 2 38 7H-32Q-64 4 -53 -22Z'
  ligne(s,'4651b7',4)
  forme(s,givre(-61,9))
  masque(s,()=>{
    forme('M-56 -32Q-12 6 55 -23Q47 15 -14 10L-54 1Z',v(-31,5,'4685ee','6476d0'),.84)
    forme('M-9 -51C-20 -21 19 6 29 1C36 0 62 -22 60 -49Z',givre(-30,7))
  })
  // Pan de l'écharpe rabattu sur le dos.
  const pan='M-16 -57Q-43 -38 -75 -50L-67 -36L-79 -31C-44 -9 -16 -18 6 -52Z'
  forme(pan,v(-56,-20,'ffac53','ff4772','c92c67'))
  ligne('M-61 -46L-60 -25M-53 -44L-49 -22','ffde74',3)
  for(const x of [-2,50])poser(x,0,1,()=>{
    ovale(0,3,14,7,'554eb5',.83)
    ovale(0,0,14,8,givre(-6,11))
    ligne('M-5 5Q-5 1 -2 0M3 5Q3 1 6 1','859fee',1.8)
  })
  const col='M-27 -57Q25 -41 73 -60Q84 -31 40 -25Q-26 -21 -27 -57Z'
  ligne(col,'732963',4)
  forme(col,v(-57,-25,'ffce67','ff6540','ff476c','bf3a68'))
  ligne('M-13 -40Q30 -18 66 -39','ffb333',3)
  ovale(40,-29,11,11,'cb543e')
  ovale(40,-30,10,10,h(31,49,'fdb831','fffbad','ff961d'))
  etoile(40,-31,8,'ffffd8')
  ovale(40,-24,2.1,2.1,'8b573b')
}

function oreille(){
  const s='M-18 -1C-30 -21 -22 -65 -12 -63Q6 -61 24 -14Q4 14 -18 -1Z'
  ligne(s,'4a4b9e',3.2)
  forme(s,gradient(-10,-52,9,-2,'d9fff9','fdfbff','c0cdff'))
  masque(s,()=>{
    forme('M-22 -36Q-8 -42 10 -37L-9 -70L-34 -58Z',v(-63,-34,'0678e6','31cfff','95ffff'))
    forme('M-14 -7C-19 -20 -17 -53 -9 -47Q4 -36 14 -11L6 -16L7 -7Q-2 -10 -3 -5Z',v(-44,-6,'7453d2','fc8fb8','ffd2ba'))
    forme('M-20 -23L-14 -17L-17 -31Q-9 -17 1 -19L4 0L-26 -1Z','ebf9ff')
    ligne(s,'efffff',3)
  })
}
function museau(){
  const s='M-67 -27C-59 -84 36 -90 57 -39Q61 -23 71 -23L65 -17L73 -17C64 8 15 13 -4 9Q-51 9 -71 -16L-62 -14L-73 -31Z'
  ligne(s,'534aaf',3.1)
  forme(s,givre(-72,27))
  masque(s,()=>{
    forme('M-73 -27L-65 -65Q-45 -48 -37 -55C-65 -43 -50 -27 -38 -17Z','c5e1ff')
    forme('M-75 -29L-64 -19L-65 -26Q-34 -33 -11 -19Q13 -34 26 -20Q51 -31 62 -21L67 -34L80 -6L49 7L5 15L-57 4Z',v(-26,12,'ffffff','fff6e8','e4e6ff'))
    for(const x of [-41,51]){
      lumiere(x,-15,14,8,'ff84a9',.73)
      ovale(x,-15,9,3.8,'ff8c9e',.42)
    }
    ligne('M3 -12Q9 -5 14 -14Q19 -7 25 -14','352358',2.55)
    forme('M8 -19Q12 -22 18 -20C25 -18 14 -9 11 -14Q7 -16 8 -19Z','302055')
    ovale(12,-18,2,1.1,'7968cc')
    ligne('M-33 -46Q-28 -49 -23 -47M31 -47Q36 -49 41 -46','847de1',2.6,.72)
    forme('M8 -61Q8 -49 -1 -48Q9 -47 10 -35Q11 -47 19 -49Q10 -49 8 -61Z',v(-59,-39,'83eaff','24a7ed'))
    ligne(s,v(-60,14,'ffffff','d3edff','b4b1f5'),2.7)
  })
  forme('M-28 -64Q-26 -76 -4 -78Q-9 -74 -7 -71Q6 -76 24 -65Z','fffaed')
}
function regard(){
  for(const x of [-25,40]){
    ovale(x,-29,9.3,12,v(-41,-17,'282058','231047','423394','04bcf1'))
    ovale(x,-31,6.6,8.5,'241744')
    ovale(x+2.7,-34,3.6,4.1,'ffffff')
    ovale(x-3,-24,1.7,1.8,'e4fffe')
    ligne('M'+(x-8)+' -35q5 -9 15 -3','261340',2.7)
  }
}
function repos(){
  for(const x of [-25,40])ligne('M'+(x-9)+' -29q8 11 18 0','30194b',3.7)
}

module.exports={ilot,queue,corps,oreille,museau,regard,repos}
