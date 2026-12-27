// La voûte est plus large à sa base qu'au contact du tablier.
// Le pied, les reflets et l'ouverture suivent la même traversée que la piste.
const {forme,ligne,v,h,gradient,ovale,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
function appuis(plan){
  const [lit]=plan.cours, [pont]=lit.ponts
  const [ux,uy,,,x,y]=pont.pose
  const a=ux*pont.longueur
  const haut=y-3
  const col='L'+[x+a-6,haut+uy*a].join(' ')
  return {x,y,a,col,haut}
}
function ondes(x,y,w,b){
  poser(x,y,w/100,()=>{
    forme('M-144 -3C-143 24 113 22 139 2C113 27 -143 32 -144 -3Z','005393',.68)
    forme('M-138 -7C-195 24 -19 25 61 19C-28 32 -202 22 -138 -7Z','7bfaff',.87)
    forme('M98 -11C171 -7 166 4 120 11Q185 -7 98 -11Z','adfeff')
    forme('M-114 1C-119 31 130 14 112 -1C131 22 -135 35 -114 1Z','ebffff')
  },b/16)
}
function or(x,y,w,b){
  poser(x,y,w/30,()=>forme('M-31 0Q-16 -5 9 -3Q36 -4 30 1L4 4Q-16 6 -31 0Z',
    h(-32,32,'ffcf33','fffdb3','ffd224')) ,b/4)
}
function reflet(x,y,e=1){
  poser(x,y,e,()=>{
    lumiere(0,0,66,119,'ffc351',.2)
    for(const [a,b,r,d] of [[-8,0,41,4],[12,7,27,3],[-1,11,17,3],[-15,18,31,5],[2,22,32,4],[19,27,22,4],[3,34,41,5],[-6,40,28,3],[-22,46,16,3],[-2,54,23,4],[39,54,11,2],[-7,67,24,3],[8,73,15,2],[0,85,19,4],[-14,99,10,3],[5,111,12,2]])or(a,b,r,d)
  })
}
function passage(plan){
  const {x,y,a}=appuis(plan)
  poser(x,y,a/52,()=>{
    const s='M-275 152C-191 98 -151 99 -121 87Q-26 30 141 88L263 115L280 192Q204 217 115 207C76 198 30 236 -66 214Q-164 184 -275 209Z'
    lumiere(0,148,243,92,'04e8f8',.8)
    forme(s,v(91,205,'71ffff','66faff','19d9eb','00a4d500'))
    forme('M-189 148Q-84 121 -26 144Q5 143 73 135L174 158L57 198L-57 172Z','0379bf',.58)
    for(const [u,z,k] of [[-99,152,1],[119,147,-1]])poser(u,z,k,()=>{
      forme('M-58 -9C-7 -4 18 -8 68 -1Q92 6 46 8Q28 10 54 14C71 18 42 21 -19 19Q-126 14 -107 2Z','005aa2')
      forme('M-11 0Q117 5 5 11Q70 5 -11 0Z','dafdff')
      forme('M-27 21Q71 29 44 14Q80 28 -27 25Z','01deed')
    },1)
    forme('M-79 121Q2 115 -33 111Q-58 109 -2 105Q49 103 55 96L93 91L100 130L44 140L-11 140L-29 135L28 126Z','d9fffa',.85)
    forme('M-10 143L40 136L57 140L27 147L46 149L-11 156L7 149Z','b9fffd')
    forme('M91 96L129 112L141 150L65 151Q61 122 91 96Z',gradient(74,114,80,148,'fff4db','ceadf3','696ada'))
    forme('M28 181Q103 178 59 173Q145 166 75 153L206 147Q186 159 112 158Q89 158 109 166Q148 172 28 181Z','55e7ed',.84)
    forme('M-144 159Q-52 179 -17 163Q-27 177 -119 173Z','79ffef',.73)
    forme('M-127 189Q-61 190 -42 185Q-34 196 -89 193Z','62ecfa',.67)
    reflet(9,186,.81)
  })
}
function voute(plan){
  const {x,y,a}=appuis(plan)
  poser(x,y,a/52,()=>{
    forme('M-138 141C-100 7 82 -18 146 117L110 149L84 144C75 96 24 69 -4 74C-33 75 -80 105 -84 151L-121 155Z',h(-118,129,'143c9a','002781','003492','1036a6'))
    forme('M-123 152Q-72 26 5 69Q-83 83 -92 149L-105 152Z',v(57,144,'151972','1062c6'))
    forme('M84 144Q76 110 50 91L64 78Q103 123 112 149Z',h(61,97,'00359d','062390'))
    ligne('M-87 149Q-129 160 -167 152M84 144Q121 151 165 147','bdfdff',2.1,.94)
  },1)
}
// Les quatre lèvres et les points d'impact servent aussi à l'écume animée.
const chutes=[[80,529,617,103],[128,623,710,82],[223,717,805,121],[323,810,884,102]]
function cascade(x,y,bas,w){
  poser(x,y,w/100,()=>{
    const b=bas-y
    const rideau='M-76 -1C-8 -8 35 -13 45 14Q51 28 56 '+b+'H-40Q-40 7 -76 -1Z'
    forme(rideau,h(-58,57,'0873ce','25eeff','069ccc','02d4ed','018ada','92fdff'))
    masque(rideau,()=>{
      forme('M-69 7Q5 -15 44 38L59 0L42 -19H-70Z',v(-10,30,'8dffff','fffefe','32edff'),.91)
      for(const i of [-32,-8,2,21,42]){
        forme('M'+(i-18)+' 2q18 -2 20 24l5 70l-5 -14q-1 -84 -20 -80Z',v(4,b,'ffffff','96fffe','4fecff88'))
      }
    })
    ligne('M-73 0C27 -12 47 -8 47 32L55 '+(b-2),'b3ffff',3)
    ovale(9,b,72,10,'26edff')
    ovale(8,b-1,59,7,'effeff')
    for(let i=0;i<8;i++)ovale(-36+i*12,b-3-(i%3)*1.3,9,7+(i%3)*2,v(b-14,b,'8bfaff','ffffff'))
  })
}
module.exports={appuis,ondes,reflet,passage,voute,chutes,cascade}
