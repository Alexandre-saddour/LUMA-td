const {poser,forme,ligne,v,h,gradient,lumiere,ovale,Path2D}=require('./pinceaux.cjs')
const {maillons}=require('../../../commun/chaine.cjs')
const {boucles}=require('./plan.json')

// Alterner les anneaux ouverts et les maillons vus sur le chant. Le profil
// des attaches se perd derrière le tablier sans rosace côté spectateur.
function boucle(points) {
  const pieces=maillons(points,22)
  const anneau=new Path2D()
  anneau.ellipse(0,0,18.3,8.23,0,0,Math.PI*2)
  for(const [i,p] of pieces.entries())if(!(i%2)){
    const bord = i===0 ? 1 : i===pieces.length-1 ? -1 : 0
    poser(p.x+6*bord,p.y+6*Math.abs(bord),1,()=>{
      ligne(anneau,'240d2e',8.4)
      ligne(anneau,v(-12,12,'a33845','5d2453','422052','25113d','541837'),6.65)
      ligne('M-17 -2C-14 -10 12 -11 17 -2',h(-18,17,'311239','622545','3d1446'),3.25)
      ligne('M-16 -7Q-5 -14 12 -9','fc7855',1.02,.92)
      ligne('M-12 8Q0 14 14 7','7b2141',1.5,.87)
    },1,p.angle)
  }
  for(const [i,p] of pieces.entries())if(i%2){
    poser(p.x,p.y,1,()=>{
      const lien='M-9.85 0H9.85'
      ligne(lien,'1a0d30',9.4)
      ligne(lien,v(-4,4,'a33f5a','532050','36103f'),7.8)
      ligne('M-10 2L10 2',h(-10,10,'241139','592453','220c34'),2.7)
      ligne('M-10 -3L8 -3','fb5351',.98,.49)
    },1,p.angle)
  }
}
function rivet(x){
  poser(x,403.5,1,()=>{
    lumiere(1,1,12,11,'200626',.72,.5)
    ovale(.45,.6,8.25,8,'220d2b')
    ovale(0,0,6.8,6.8,v(-7,7,'fff367','ffac16','ff660b','ed560e'))
    forme('M-6 2Q-4 -1 -2 0L1 -2L5 -2L6 0Q2 7 -6 2','f88e13')
    ovale(-2.2,-4.3,2.1,1.05,'ffe572')
    ligne('M4 -4Q7 -1 5 2','ffbd2c',1)
  })
}
function poutre(){
  for(const coords of boucles)boucle(coords)
  for(const sens of [1,-1])poser(814,0,sens,()=>{
    forme('M-314 418L-275 429L-234 428Q-232 428 -215 416Z','351338')
    forme('M-160 418L-134 441L-110 417L-102 431L-56 416Z','241334')
    forme('M-157 419L-133 434L-121 419Z','471f49')
    forme('M-312 418L-281 450Q-276 453 -273 445L-302 416Z',h(-311,-275,'190d2f','53224f','30143a'))
  },1)
  forme('M448 373H1174V418.7H448Z',v(387,418,'331442','452061','482061','2a1037'))
  forme('M450 410.5H1164V417H450Z',v(410,417,'773373','42164b','32123a'))
  ligne('M472 411H1159','a14b97',.95,.7)
  forme('M450 382H1161V395H450Z',v(382,395,'8c3d88','65297c','572775'))
  forme('M460 382H1161V388.2H460Z',v(382,388,'f78bac','c75398','9d4397'))
  forme('M458 355.4H1163V363H458Z',v(355,363,'ffb982','fc6491','923a8f','602267'))
  ligne('M465 356H1159','ffc070',1.75)
  const sol='M451 361H1173V383.2H451Z'
  forme(sol,v(361,383,'ffd074','ffe694','ffcc74'))
  forme('M455 363H1168V381H455Z',h(455,1168,'fb8b86','fc8a79','fe8a79','ff8a84'))
  for(const x of [513,579,635,682,720,774,858,925,984,1048,1097]){
    const dx=(x-814)*.006
    const court=[513,635,720,984,1097].includes(x)
    ligne([[x,383],[x+dx,388],[x+dx,court?388:394]],'451744',court?.82:1.28,court?.46:.68)
    ligne([[x+1,383],[x+1+dx,388]],'ffbfd2',1,.57)
  }
  for(const x of [528.5,634,733.5,817,898.5,989.5,1101.3])rivet(x)
}

// Tranches indépendantes sur une même verticale. L’éclat tire vers le ciel
// au sommet et vire au fuchsia en descendant sur l’arête intérieure.
function rang(x,y,w,b,d,dx,cap=false){
  const u=w*.5, l=x-u,r=x+u,m=r+dx
  const face=`M${l} ${y-1}h${w}v${b}l-1.6 1.5h-${w-3}l-1.4 -1Z`
  forme(face,h(l,r,'392059','4f2977','41246e','32205d'))
  forme(face,v(y,y+b,'51195f00','130c3f49'))
  forme([[r-1,y],[m,y-d],[m+.2,y+b-d],[r-1,y+b]],h(r-1,m,'813279','3b184c','29153e'))
  forme([[l,y+1],[l+dx,y-d],[m,y-d],[r,y+1]],h(l,m,'9951af','c468b7','ec6c95'))
  if(cap){
    forme([[l+1,y],[l+dx,y-d+1],[m-3,y-d+1],[r-2,y]],h(l,m,'964dae','d266be','e873a0'))
    ligne([[l,y-.2],[l+dx,y-d],[m-1,y-d],[r-1,y]],'ffe593',1.65)
    ligne([[l+1,y],[r-1,y]],'ffbad8',1.4)
  }
  ligne([[r-1,y+b-1],[r-1,y],[m,y-d]],v(y-d,y+b,'fff9ae','ff677e','c63b73','5f2c6e'),1.8)
  ligne([[m,y-d],[m,y-d+b-2]],v(y-d,y+b,'ffcb84','e44575','692362'),1.4)
  ligne([[l+1,y+1],[l+1,y+b-2],[r-2,y+b-1]],'231141',1.4,.69)
}
function pilier(){
  rang(-24,43,47,26,12,8)
  forme('M-47 44L-33 34H7L-3 44Z',h(-47,7,'4c2b79','5b3488','b44785'))
  ligne('M-47 44H-1L7 32','fa6d9d',1.35,.73)
  rang(-25,7,36,33,10,7)
  ligne('M-43 24H-7M-25 24V40','241539',1.05,.43)
  forme('M-41 24L-35 9H-10L-12 16Z','87509e',.15)
  forme('M-43 7L-41 0H-5L-7 9Z','200e36')
  rang(-25,-12,37,14,10,7,true)
  ligne('M-25 -12V-8L-26 -5','a44b8b',.8,.66)
}
function entree(){
  forme('M-43 1L0 -5L22 -3L-2 24L-36 33Z',h(-18,22,'731944','a23c5600'),.56)
  forme('M-43 48L-4 34L14 34L7 65L-44 72Z','130e3c',.4)
  rang(-5,-34,31,36,8,7)
  forme('M-20 -27H10V-15H-20Z','311545',.65)
  rang(-4,-38,30,11,8,6,true)
  pilier()
}
function pont(){
  poutre()
  poser(474,362,1,entree)
  poser(1149,362,-1,entree,1)
}
module.exports={pont}
