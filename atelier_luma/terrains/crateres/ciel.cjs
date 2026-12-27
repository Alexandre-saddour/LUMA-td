// Le ciel continue dans les découpes du col et de la rive droite.
// Toutes les distances sont exprimées dans le repère du décor, avant cadrage.
const {forme,ligne,v,h,gradient,ovale,lumiere,poser,pans,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {cerisier}=require('../jardin/flore.cjs')

function nue(x,y,k,sens=1){
  poser(x,y,k*sens,()=>{
    const banc='M-221 114Q-231 63 -173 60Q-170 24 -125 30Q-109 -9 -69 6C-54 -34 -8 -40 16 -18C48 -44 92 -22 91 12Q134 -3 148 36Q188 31 204 72Q243 62 260 121L267 221H-235Z'
    forme(banc,gradient(42,-30,18,142,'fff8dc','ffdfcd','ffd1d6','e4c4ed','bbb5fa'))
    masque(banc,()=>{
      for(const [a,b,r] of [[-144,103,54],[-107,69,32],[-64,66,50],[-38,60,55],[12,39,39],[62,55,47],[114,83,59],[177,98,40]]){
        ovale(a,b,r,r*.9,gradient(a-r*.42,b-r*.88,a+4,b+r*.1,'ffe8d7','ffcfce','f4bcdc','ecc1e500'))
      }
      forme('M-235 108Q-191 59 -139 86Q-105 36 -55 67Q-29 31 1 50Q48 17 74 66Q103 61 124 90Q176 66 225 127L268 219H-230Z',
        v(40,173,'ffe1dc','f7cce3','e1c4f1','b5b2ff'))
      for(const [a,b,r] of [[-150,156,56],[-83,117,43],[-38,115,48],[18,135,74],[94,142,54],[167,151,35]]){
        ovale(a,b,r,r*.86,v(b-r*.88,b+r*.36,'ffdddf','edc9ee','c8c0f700'))
      }
      lumiere(-62,34,144,74,'fffce5',.37)
    })
    ligne('M-125 30Q-109 -9 -69 6C-54 -34 -8 -40 16 -18C48 -44 92 -22 91 12','fffcea',1.8,.78)
  },k)
}

function ilot(x,y,k,sens=1,chute=true){
  poser(x,y,k*sens,()=>{
    const rocher='M-78 3Q-65 -12 -38 -11C-12 -22 49 -20 77 -1Q71 22 58 32L43 38Q21 61 16 77L-5 72L-23 45L-55 38Z'
    forme(rocher,v(-7,76,'a9b5fc','6d85ed','84aaff'))
    pans(rocher,[
      [v(3,70,'c0c5ff','6266df'),'M-75 0L-43 1L-30 47L-62 51Z'],
      [v(4,64,'6e76e9','807ff4'),'M-37 0L-18 5L-17 23L-33 42Z'],
      [v(-6,82,'4958d9','8eadff'),'M-7 0L52 -7L23 34L14 76L-5 71L-18 46Z'],
      [v(0,51,'5e73dd','9b96f3'),'M49 -9L65 3L52 47L28 50Z']
    ])
    forme('M-77 3Q-64 -7 -50 -6C-49 -14 -29 -16 -12 -14Q22 -29 56 -12Q72 -9 76 -1L31 -4L14 -1L-16 0L-40 3Z',
      h(-77,74,'edf552','8fce1c','39b779','2174a2','b4dc33'))
    forme('M-49 -6C-45 -14 -34 -15 -3 -12Q-28 -11 -31 -5L-33 0H-47Z','d2ed4b')
    forme('M-19 -14Q13 -21 29 -15Q11 -15 5 -11Z','8ddd6b')
    if(chute){
      forme('M-6 164L-4 5Q-4 -5 19 -6Q9 -5 9 4L11 164Z',v(-6,146,'ffffff','88f7ff','c6eeff00'))
      ligne('M-4 129V7Q-4 -3 9 -5M8 140V11Q8 -6 15 -5M29 71V6',v(0,148,'ffffff','bcffff','c3f5ff00'),2.6,.95)
    }
    poser(8,-16,.42,()=>cerisier(0,0,1))
    ovale(14,-15,12,2.4,'1a86ae',.62)
    lumiere(17,92,101,110,'b5c5ff',.7)
  },k)
}

function horizon(){
  forme('M-410 -70H2350V1090H-410Z',v(0,606,'004ad4',[.15,'0868f1'],[.28,'39a1fc'],[.355,'87c8ff'],[.37,'ffdbed'],[.39,'a7bff9'],[.55,'e6cbf7'],'a09aef'))
  lumiere(1011,216,441,106,'b4f1ff',.51)
  for(const [x,y,a] of [[512,102,106],[707,145,92],[913,172,78],[1223,113,67],[1622,140,188],[1345,193,96]]){
    poser(x,y,a/90,()=>forme('M-85 0Q-30 -7 -15 -4Q14 -11 43 -3L90 1Q21 8 -85 0',h(-78,90,'d7f0ff66','fffbfe','eef9ff55'),.77))
  }
  for(const [x,y,a] of [[475,201,1.34],[675,214,.83],[853,232,.48],[1537,211,1.18],[1800,232,1.5],[2100,244,1.7]])nue(x,y,a)
  ilot(751,179,.63,-1,false)
  ilot(1306,154,.75,1)
  ilot(1485,193,.54,-1,false)
  ilot(1547,167,.79,-1)
  for(const [x,y,k] of [[866,124,.95],[930,149,.67]]){
    poser(x,y,k,()=>{
      forme('M-37 -18Q-12 -22 4 -3Q11 -9 20 -4L27 -2L17 -2C11 -1 9 6 -4 5L-13 3L-2 0Q-19 -16 -37 -18Z',v(-19,5,'ffffff','fff6ff'))
      forme('M19 -4L29 -2L18 -2Z','ffad38')
    })
  }
  // Un petit voilier se détache dans l'ouverture entre les deux bancs.
  poser(1208,225,.87,()=>{
    ovale(1,6,36,2,'887fe9',.71)
    forme('M-26 -1H26L16 5H-17Z',v(-2,6,'fffaf0','ce94e8'))
    ligne('M1 -40V-2','fff5cc',1.8)
    forme('M0 -39Q-20 -17 -16 -3H-2Q-8 -14 0 -39',h(-20,0,'779dff','ffffff'))
    forme('M3 -34Q6 -16 21 -3L3 -5Z',h(2,18,'f8fdff','bee8ff'))
    forme('M2 -40L12 -37L2 -35Z','ffd22b')
  })
  for(const p of [[-272,271,1.44],[208,224,1.59],[503,237,1.28],[706,259,.83],[976,231,.92,-1],[1126,274,.61],[1360,245,1.03,-1],[1523,269,1.31],[1857,234,1.3,-1],[2079,288,1.52],[2297,210,1.09]])nue(...p)
  for(const p of [[-210,470,1.85],[85,454,1.32,-1],[553,444,1.62],[979,506,1.36,-1],[1477,506,1.82],[1865,410,1.43,-1],[2209,397,1.22]])nue(...p)
  for(const p of [[-182,711,1.73],[121,712,1.33],[886,686,1.13],[1373,804,1.57,-1],[1566,710,1.24],[1843,655,1.83,-1],[2160,617,1.28],[2305,775,1.89]])nue(...p)
  for(const p of [[-111,876,1.63],[980,953,1.42],[1215,957,1.24],[1426,912,1.02,-1],[1613,980,1.31],[1941,938,1.15,-1],[2277,868,1.56]])nue(...p)
}
module.exports={horizon,nue}
