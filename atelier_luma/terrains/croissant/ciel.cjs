// Panorama unique pour l'horizon et ses deux prolongements. Les arbres
// et la crête restent sur les calques que l'aurore royale ne teinte pas.
const {forme,ligne,v,h,gradient,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function etoile(x,y,k){
  lumiere(x,y,15*k,15*k,'aae6ff',.48)
  poser(x,y,k,()=>forme('M0 -9Q1 -2 7 0Q1 2 0 9Q-1 2 -7 0Q-1 -2 0 -9','fffeee'))
}

function aurore(){
  // Un rideau, ouvert sous le compteur. La frange est plus intense au pli.
  const voile='M-410 -56H2320V138C1873 62 1732 40 1582 80C1468 112 1431 181 1275 157C1172 141 1345 94 1091 86C907 80 810 213 630 139C483 79 478 12 193 81Q-163 194 -410 74Z'
  const teinte=h(-380,2290,'00d1f000','177fed','06dfdb','31ffe6','0789be','26ffe0','0acbd4','11b2ea00')
  poser(0,5,1,()=>ligne(voile,'01bcdb',19,.063))
  poser(0,2,1,()=>ligne(voile,'12eed5',11,.065))
  masque(voile,()=>{
    forme(voile,v(28,154,'01b6df00','08dcdc49','29ffcfac'))
    for(let i=0;i<54;i++)poser(0,-i*1.25,1,()=>{
      ligne(voile,teinte,6,.17*Math.exp(-i*.091))
    })
    for(let i=0;i<380;i++){
      const x=296+i*4
      const a=1+Math.cos(i*.47)+.4*Math.sin(i*.89)
      forme([[x-12,0],[x-8,0],[x+5,162],[x-2,162]],v(10,165,'3bffe100','39ffef'),.065*Math.max(0,a))
    }
  })
}
function banc(x,y,k,tons){
  poser(x,y,k,()=>{
    const s='M-311 213C-297 123 -259 84 -197 90C-186 43 -137 19 -92 40C-70 -25 38 -34 64 41C109 21 155 45 172 92Q261 55 304 178V472H-311Z'
    forme(s,gradient(-58,-10,25,196,...tons))
    masque(s,()=>{
      forme('M-300 182Q-245 76 -187 121C-171 52 -109 40 -66 66C-29 -1 55 16 76 63Q139 38 171 106Q210 73 291 174L308 443H-311Z',v(10,177,'465ce3','173398','28329c'),.52)
    })
  })
}
function ciel(){
  forme('M-400 0H2320V1080H-400Z',v(0,1080,'060d53',[.155,'102697'],[.36,'255de1'],'0b166b'))
  aurore()
  lumiere(922,218,360,144,'945cff',.64)
  let n=571
  const r=()=>((n=Math.imul(n,1664525)+1013904223>>>0)/4294967296)
  for(let i=0;i<230;i++){
    const x=r()*2700-390,y=r()*355,a=.55+1.23*r()
    ovale(x,y,a,a,'e0f7ff',(.33+.66*r())*(y<82?.31:1))
  }
  for(const p of [[-60,174,.85],[83,247,.7],[209,109,.72],[271,161,.95],[558,123,.69],[656,180,.55],[748,82,.6],[1095,127,.77],[1158,169,.46],[1333,102,.87],[1441,159,.67],[1725,244,.64],[1884,171,.86],[2066,121,.8]])etoile(...p)
  for(const p of [[-360,179,1.3],[-112,202,1],[144,249,.79],[379,170,.93],[702,198,.56],[959,188,.91],[1251,214,.66],[1415,156,.72],[1710,181,.89],[1988,202,1.3],[2228,150,1]])
    banc(...p,['907fff','6263e2','264ac4'])
  for(const p of [[-254,282,1.3],[24,270,.91],[225,288,.68],[595,219,.65],[832,238,.64],[1179,242,.68],[1389,210,.77],[1634,219,.9],[1871,256,1.1],[2128,269,1.38]])
    banc(...p,['7bcaff','437cf0','1a379b'])
  for(const p of [[-378,368,1.6],[-81,396,1.4],[216,356,.65],[1738,372,.8],[2039,322,1.2],[2275,385,1.6]])
    banc(...p,['647de6','273db0','0d2278'])
}
module.exports={ciel}
