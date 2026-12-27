// Les lampions de la fête du palais sont assemblés et animés dans la
// scène de campagne. Les bosquets et les ombres restent sur une planche.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile}=require('../pont/glace.cjs')
const {sapin}=require('../../labo_etudes/glace/dessin/sapins.cjs')
const {bloc}=require('../../labo_etudes/glace/dessin/glace.cjs')
const {palais}=require('./palais.cjs')
const {ilot}=require('./renard.cjs')

function pin(x,y,w,b){
  ovale(x-4,y-2,w*.48,w*.093,'3845ad',.48)
  lumiere(x-3,y-3,w*.73,w*.2,'3e47bd',.51)
  sapin(x,y-b,w,b)
}
function guirlande(x,y,u,t,b){
  const fil='M'+x+' '+y+'Q'+(x+u)/2+' '+b+' '+u+' '+t
  ligne(fil,'56439d',3)
  ligne(fil,'ffbf64',1.45)
  const n=Math.ceil((u-x)/17)
  for(let i=1;i<n;i++){
    const a=i/n,q=1-a,X=x+(u-x)*a,Y=q*q*y+2*q*a*b+a*a*t
    const ton=['ff9c52','ffc377','ff84aa','ffee8d'][i%4]
    lumiere(X,Y+2,15,16,ton,.56)
    ovale(X,Y+1,3.8,4.2,ton)
    ovale(X,Y,2,2.4,'fffad4')
  }
}
function domaine(){
  palais()
  pin(284,257,107,151)
  pin(342,231,69,96)
  pin(235,271,67,88)
  pin(575,228,68,85)
  pin(608,235,48,62)
  guirlande(235,228,283,162,262)
  guirlande(283,162,380,178,239)
  guirlande(537,182,576,188,212)
  forme('M174 295Q205 260 231 263Q244 247 279 247Q323 246 375 213Q337 239 327 255Q250 250 174 295Z',h(197,357,'fff5e3','ffffff','aac6ff'))
  forme('M512 226Q552 232 577 224Q590 223 622 239Q593 228 561 235Z','fffeff')
  bloc(288,259,.39)
  bloc(204,286,.32)
}

function bois(){
  for(const a of [[1555,221,77,115],[1662,235,114,154],[1723,263,61,97],[1601,238,136,182],
    [1671,256,84,108],[1518,221,66,79],[1716,280,73,91],[1626,252,58,75]])pin(...a)
  guirlande(1547,168,1603,109,189)
  guirlande(1603,109,1668,154,192)
  guirlande(1515,184,1600,169,223)
  guirlande(1600,169,1679,192,232)
  guirlande(1679,192,1730,202,233)
  etoile(1602,62,17,'ffda67')
  etoile(1602,62,11,'fffbe1')
  forme('M1488 222Q1568 201 1610 232C1639 244 1668 233 1692 241Q1711 250 1742 276Q1714 266 1669 254C1596 253 1585 211 1488 222Z',h(1490,1762,'fff6e3','fbfcff','acd3ff','fff6e7'))
  forme('M1648 256Q1675 239 1707 262C1717 271 1738 280 1759 282C1772 287 1762 307 1783 317Q1742 296 1715 277Q1695 263 1648 256Z',v(254,311,'e7f2ff','fcf7e3','90adfc'))
  bloc(1693,267,.46)
  bloc(1659,256,.25)
  bloc(1738,290,.32)
  bloc(1755,318,.23)
}

function cristaux(x,y,k){
  poser(x,y,k,()=>{
    ovale(0,0,49,9,'6062c4',.36)
    for(const [u,t,a] of [[-21,.62,-.51],[16,.73,.47],[0,1.1,.09],[-7,.46,-.86],[22,.45,.82]]){
      poser(u,0,t,()=>{
        const s='M-11 -7L-14 -42L-1 -65L15 -41L12 -7L0 1Z'
        forme(s,h(-13,15,'7a6fff','5677ff','1fd5f3','6350cf'))
        forme('M-14 -42L-1 -65L15 -41L-1 -35Z',v(-65,-35,'fff8e4','6ffbff'))
        forme('M-14 -42L-1 -35L-5 -3Z',v(-40,-4,'defff7','27c9fa'))
        forme('M-1 -35L15 -41L9 -21Z','b9eaff')
        ligne('M-1 -65L-1 -35L-4 -1','e9ffff',1.6)
        ligne(s,v(-60,-2,'ffffff','96eaff00'),1.8)
      },t,a)
    }
    lumiere(1,-14,38,27,'55fffc',.75)
    forme('M-67 4Q-43 -6 -37 -5Q-19 -12 7 -3Q32 -8 53 4Q-4 17 -67 4Z',v(-10,6,'fff6de','f3ffff','b0d7ff'))
    etoile(2,-65,5)
    bloc(31,2,.34)
    bloc(-39,1,.19)
  })
}

function banquette(){poser(64,248,.695,ilot,.727)}

function lampion(){
  lumiere(0,-5,83,94,'ffb555',.42)
  lumiere(0,-5,64,69,'ff7372',.45)
  const d='M-39 -30Q-41 -45 -19 -48Q0 -53 24 -47Q42 -43 40 -27Q37 1 21 29Q0 37 -21 29Q-38 2 -39 -30Z'
  ligne(d,'a33058',3.3)
  forme(d,v(-49,31,'de375b','fe6353','ffb540','fffec1'))
  masque(d,()=>{
    lumiere(0,22,44,55,'fff897',1)
    forme('M-39 -35L-19 -42L-10 42L-33 42Z',gradient(-36,-12,-10,-15,'b71954','e62d42','ff832c'),.67)
    forme('M23 -48L40 -33L18 40L10 36Z',h(15,35,'ff9423','d72942'),.73)
    forme('M-19 -42L0 -47L1 32L-9 31Z',v(-41,24,'ffab69','fff3ce'),.29)
    ligne('M-19 -43Q-16 7 -10 32M23 -46Q20 4 11 34',v(-45,34,'ffb644','fff979'),1.4)
    ligne('M-40 -28Q0 -39 42 -27M-36 0Q0 13 36 0','ffe27f',1.4,.78)
    forme('M0 -26Q4 -9 16 -9Q5 -8 0 11Q-4 -7 -16 -9Q-4 -11 0 -26Z','fffac9')
    ligne(d,v(-49,27,'ffe494','ffb524','ffef6d'),3.6)
  })
  ovale(0,29,21,5.6,'b64d25')
  ovale(0,30,18,4.3,'ffad15')
  ovale(0,29,14,2.9,'fff797')
  lumiere(0,29,31,20,'ffe993',.93)
  ligne('M0 33V52','ffbc49',1.7)
  ovale(0,42,3.1,3.1,'ff7b32')
  etoile(0,56,9,'ffda64')
  etoile(0,56,5,'ffffd8')
}
function lueur(){
  lumiere(0,0,28,28,'ffc35b',.59)
  etoile(0,0,12,'ffd563')
  etoile(0,0,7,'fffce9')
}

module.exports={domaine,bois,banquette,cristaux,lampion,lueur}
