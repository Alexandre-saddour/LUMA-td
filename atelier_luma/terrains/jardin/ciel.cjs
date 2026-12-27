// La ligne d'horizon reste fixe pendant l'approche du prologue.
// L'eau continue sous toutes les découpes du relief, jusque sous le pont.
const {forme,ligne,ovale,lumiere,v,h,gradient,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const horizon=211
function nuages(x,y,k,sens){
  poser(x,y,k*sens,()=>{
    const banc='M-50 30V-160Q34 -196 101 -128C164 -161 220 -105 221 -93Q275 -115 307 -78C350 -116 412 -82 432 -43Q476 -52 494 -25C538 -68 601 -36 607 -13Q647 -29 669 -7L754 9L745 58Z'
    forme(banc,gradient(377,-112,352,10,'fff7d3','ffdecd','ffc4d0','e8bbe6'))
    masque(banc,()=>{
      for(const [a,b,r] of [[114,-49,84],[230,-16,75],[280,0,66],[376,-6,61],[480,13,39],[555,9,47],[611,11,27]]){
        ovale(a,b,r,r*.86,gradient(a-r*.5,b-r,a,b+r*.3,'fff5d5','ffe0cd','ffcacd','f3bad6'))
      }
      forme('M-80 42V-97Q140 -140 215 -63Q289 -83 326 -34Q392 -67 433 -14Q501 -43 528 -8Q570 -19 594 1L676 26Z',v(-85,2,'ffd6e4','f7c7e4','cebcf7'))
      for(let i=0;i<6;i++)ovale(115+70*i,7,92-i*9,85-i*10,v(-75+i*9,25,'ffe3de','f5cfea','acb7ff'))
    })
    ligne(banc,'fff9da',2,.76)
  },k)
}
function recif(x,y,k,sens){
  poser(x,y,sens*k,()=>{
    forme('M-189 5Q-133 -46 -94 -39Q-52 -66 -4 -53Q37 -59 76 -47L118 4L59 3C50 -39 7 -39 0 2Z',gradient(-36,-51,-25,0,'abb6fa','7995f3','a4c9ff'))
    forme('M-108 -26Q-78 -59 -38 -57L65 -49L72 -43Q-7 -50 -17 -31Q-43 -17 -108 -26Z','ced3ff')
    forme('M-205 4Q-171 -32 -148 -21C-118 -46 -61 -32 -44 -6L-25 7Z',h(-173,-45,'a9c5ff','8eabfa','668dec'))
    for(const [a,b,r] of [[-56,-51,14],[-27,-53,8],[9,-52,10],[45,-50,17]]){
      ligne([[a,b],[a,b-r]],'798aec',3)
      ovale(a,b-r,r+1,r*.71,v(b-r*2,b,'fee5f3','b39adf'))
    }
    forme('M-19 -54Q-12 -80 1 -76Q14 -74 16 -52Z','f5ddee')
    ovale(-3,-59,4,6,'fbad81')
    ligne('M-181 3Q9 8 161 2','b4eeff',3)
  },k)
}
function monde(){
  poser(706,119,.84,()=>{
    const globe='M-40 0a40 40 0 1 0 80 0a40 40 0 1 0 -80 0'
    forme(globe,gradient(-19,-34,19,32,'fff4fd','ff9cde','bb63f1','796dff'))
    masque(globe,()=>{
      for(let i=0;i<4;i++)ligne([[ -47, -1+i*16],[45,-44+i*16]],i===2?'e874f8':'ffe4fc',9,.51)
    })
    ligne('M-39 4C-81 34 -63 33 8 9C64 -12 97 -33 36 -20','ffd1ff',6)
    ligne('M-24 -26Q-17 -33 -11 -34','fffadd',5)
  })
  for(const [x,y,k] of [[1070,163,.81],[1124,139,.94]])poser(x,y,k,()=>{
    forme('M-41 -17Q-14 -18 1 0Q15 -11 46 3Q19 -1 4 9L-4 8Q-15 -8 -41 -17Z',v(-12,10,'fffdee','ffffff','dceaff'))
  })
}
function mer(){
  forme('M-510 211H2480V1250H-510Z',v(211,1060,
    '9fdaff',[.039,'42a7f5'],[.115,'0181dc'],[.205,'0069bf'],[.286,'009bd0'],
    [.45,'00d3df'],[.572,'36f1e9'],[.72,'00b4dd'],[.85,'0074c0'],'08afd6'))
  lumiere(969,236,461,105,'fcfbff',.5)
  // Reflets horizontaux aplatis au loin. Les pans se séparent en approchant.
  let etat=823
  const r=()=>((etat=Math.imul(1664525,etat)+1013904223>>>0)/4294967296)
  for(let i=0;i<260;i++){
    const t=r(), y=horizon+4+879*t*t, x=-310+r()*2540
    const a=26+134*r()+t*36,b=1+(2+13*t)*r()
    const couleur=['76fffd','3edcfb','0e46a8','55dcfd','0084cb','dbf9ff'][i%6]
    forme([[x-a,y+1],[x-.2*a,y-b],[x+a,y-b*.09],[x+.6*a,y+.54*b],[x-.3*a,y+b*.7]],h(x-a,x+a,couleur+'00',couleur,couleur+'26'),.09+r()*.32)
  }
  for(const [x,y,a] of [[484,221,68],[818,232,42],[576,230,62],[1033,223,108],[1280,222,72],[1392,239,60],[920,442,22],[1025,412,16],[752,565,24],[887,581,47],[803,622,28]]){
    forme([[x-a,y],[x+a*.35,y-2],[x+a,y],[x+3,y+1.4]],'edffff',.79)
  }
  ligne([[-402,212],[2327,212]],'f8ffff',1.8,.73)
}
function panorama(){
  forme('M-510 -120H2480V340H-510Z',v(0,218,'004be0','0074fc','13a2ff','62c3ff','c5e1fe'))
  lumiere(1001,199,592,258,'5ce0ff',.32)
  nuages(-354,215,1.43,1)
  nuages(50,215,1.15,1)
  nuages(2160,212,1.57,-1)
  nuages(1924,216,1.28,-1)
  recif(626,211,.78,1)
  recif(770,211,.29,1)
  recif(1345,211,.64,-1)
  monde()
  mer()
}

// Dégager la ligne d’eau derrière les deux lacets.
module.exports=()=>poser(0,-29,1,panorama,1.02)
