const {forme,v,h,gradient,ligne,ovale,lumiere,plans,masque,poser}=require('../bambous/pinceaux.cjs')

// Du sommet jusqu'aux deux ailes, les tuiles ont un pas mesuré sur la
// courbe. On porte les poses sur chaque versant en partant de la clé.
function versant(beziers){
  const points=[]
  for(const [a,b,c,d] of beziers){
    for(let i=points.length?1:0;i<=120;i++){
      const t=i/120,s=1-t
      points.push(a.map((x,j)=>s**3*x+3*s*s*t*b[j]+3*s*t*t*c[j]+t**3*d[j]))
    }
  }
  return points
}
const gauche=versant([[[1048,50],[949,50],[925,149],[834,149]]])
const droite=versant([[[1048,50],[1165,50],[1161,149],[1279,149]]])
const toit=[...gauche.slice(1).reverse(),...droite]
const deplace=(points,n)=>points.map(([x,y])=>[x,y+n])

function faitage(courbe,pas){
  const poses=[courbe[0]]
  let longueur=0
  for(let i=1;i<courbe.length;i++){
    const [x,y]=courbe[i],[u,b]=courbe[i-1]
    longueur+=Math.hypot(x-u,y-b)
    if(longueur>=pas){longueur-=pas;poses.push([x,y])}
  }
  if(longueur>pas*.39)poses.push(courbe.at(-1))
  ligne(deplace(courbe,13),'19183b',22)
  ligne(deplace(courbe,9),'00315b',21)
  ligne(deplace(courbe,3),'065c87',12)
  ligne(deplace(courbe,-3),'fa9874',7.4)
  ligne(deplace(courbe,-4.5),h(847,1276,'ffe58e','fff2a1','ffbc7a','fc8379'),1.85)
  for(let i=0;i<poses.length-1;i++){
    const [x,y]=poses[i],[u,b]=poses[i+1],a=Math.atan2(b-y,u-x)
    const w=Math.hypot(u-x,b-y)
    // Décaler les joints du rang inférieur d'une demi-tuile.
    poser((x+u)/2,(y+b)/2+1,w/34,()=>{
      forme('M-21 -1L21 -1L20 16Q17 23 7 19Q1 13 -7 19Q-19 23 -21 16Z',v(-1,20,'003252','00678e','004271','042749'))
      forme('M-19 3Q-11 0 -7 4L-1 13Q-7 11 -15 14L-20 11Z',v(2,15,'064b74','006491'))
      forme('M-6 15Q-7 4 -3 3L4 3Q9 9 8 15Q2 12 -6 15Z',h(-6,8,'0876a5','0b618b','034c77'))
      forme('M-8 16Q-2 9 7 15Q6 21 0 20Q-6 19 -8 16Z',v(12,21,'045580','022d58'))
    },1,a)
  }
  ligne(courbe,'042541',7)
  ligne(deplace(courbe,-1.7),'036e9c',5)
  for(let i=0;i<poses.length;i++){
    const [x,y]=poses[i],u=poses[Math.max(0,i-1)],w=poses[Math.min(poses.length-1,i+1)]
    poser(x,y,1,()=>{
      forme('M-5 2L-4 -5Q-1 -9 4 -5L6 3Q0 6 -5 2Z',v(-6,4,'0084a5','006596','004975'))
      ligne('M-4 -4Q-2 -8 2 -6','ffba64',1.45)
    },1,Math.atan2(w[1]-u[1],w[0]-u[0]))
  }
}

// L'arc est ouvert sur l'herbe. Chaque moulure rejoint exactement la
// même horizontale, y compris si on change son épaisseur.
const cx=1048,cy=197,seuil=285
function arc(r){
  const t=Math.asin((seuil-cy)/r)
  return Array.from({length:161},(_,i)=>{
    const a=t-(Math.PI+2*t)*i/160
    return [cx+1.025*r*Math.cos(a),cy+r*Math.sin(a)]
  })
}
function baie(){
  const mur=[[665,188],[818,186],[820,154],...deplace(toit,15),[1291,187],[1467,197],
    [1467,299],[1343,294],[1240,290],[1120,285],...arc(100.5),[857,280],[666,266]]
  forme(mur,gradient(749,162,1367,222,'f7a696','ffc4ae','ffd0b6','ffc8a9','ffbead'))
  masque(mur,()=>{
    const soubassement='M650 239Q934 253 1139 254Q1300 254 1476 270V306H650Z'
    forme(soubassement,v(239,301,'715579','444b7b','464878'))
    masque(soubassement,()=>{
      for(let j=0;j<3;j++){
        let x=632+(j%2)*18
        for(let i=0;x<1476;i++){
          const w=29+((23*i+13*j)%19),y=239+(x-650)*.033+j*18-4*Math.sin(x*.006+1)
          const b=[-2,4,0,-1][(i+j)%4]
          poser(x,y,w/36,()=>{
            forme('M2 5Q2 -1 9 0L32 1Q38 1 36 8L34 16L29 19L5 19Q-1 17 2 5Z',gradient(6,0,29,20,j?'736184':'af7b88','726489',i%3?'575786':'48477a'))
            forme('M3 3Q13 0 34 2L28 5L8 4L2 12Z',j?'997393':'db978a',.6)
            forme('M18 18L24 15L33 13L30 18Z','404779',.55)
          },1,(b-1)*.025)
          x+=w
        }
      }
    })
    ligne('M662 239Q933 254 1139 254Q1300 254 1471 270','ffbc9b',2.3,.81)
    ligne(deplace(toit,22),'803455',21,.46)
    ligne('M653 201L784 199M1375 214L1475 218','7b4261',12,.56)
    ligne('M1465 214L1465 277','b45873',6,.44)
    const moulure=(r,R,t)=>forme([...arc(R),...arc(r).reverse()],t)
    moulure(99.9,114.3,v(82,285,'ffdab3','ec967f','ae5768','b65068'))
    moulure(99.9,110.8,v(86,284,'835369','924467','ad5067','f58d69'))
    moulure(99.7,104.5,v(92,283,'522952','742b57','f18764','ffe37d'))
    ligne(arc(113.8),'ffe5bd',2.5,.7)
  })
  masque(arc(100.5),()=>{
    forme('M1059 283Q1075 270 1091 270Q1112 251 1136 262L1136 290H1059Z',v(266,284,'d7d60a','5d9214'))
    forme('M1071 284Q1085 275 1095 276L1122 265L1118 287Z','568410')
  })
  // Une mince dalle et deux reflets de longueurs différentes sur l'herbe.
  forme('M989 282L1104 283L1094 288L998 288Z',h(993,1100,'ffe579','fff1af','ffe06b'))
  forme('M997 287H1100L1139 296L1084 297L1064 302L950 297Z',h(950,1132,'cee000','ffd506','f4da1f'),.7)
  forme('M1029 286H1093L1098 288L1026 290Z','fff389')
  lumiere(1040,292,125,14,'ffd326',.36)
  faitage(versant([[[666,178],[725,178],[761,180],[835,172]]]),29)
  faitage(versant([[[1280,176],[1350,183],[1395,190],[1466,191]]]),30)
  faitage(toit,32.8)
}
module.exports={baie,arc}
