// Les voiles se replient au-dessus des spirales du plateau. Les traits de
// lumière restent verticaux même aux endroits où la robe change de sens.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile,hasard,flou}=require('../pont/glace.cjs')

function voile(ruban,debut,fin,teintes,hauteur,intensite){
  const alea=hasard(703)
  const bord=h(debut,fin,...teintes)
  flou(21,()=>ligne(ruban,bord,40,.44*intensite))
  const points=ruban.match(/-?\d+/g).map(Number)
  // Les courbes de l'aurore sont des cubiques successives.
  for(let i=0;i<points.length-2;i+=6){
    const n=Math.max(Math.abs(points[i+6]-points[i]),86)
    for(let j=0;j<=n;j++){
      const a=j/n,b=1-a
      const [x,y]=[i,i+1].map(u=>b**3*points[u]+3*b*b*a*points[u+2]+3*b*a*a*points[u+4]+a**3*points[u+6])
      const t=(i+6*a)/(points.length-2), z=Math.min(t,.999)*(teintes.length-1)
      const idx=Math.floor(z),q=z-idx
      const ton=[0,2,4].map(l=>{
        const canal=k=>parseInt(teintes[k].slice(l,l+2),16)
        return Math.round((1-q)*canal(idx)+q*canal(idx+1)).toString(16).padStart(2,'0')
      }).join('')
      const haut=y-hauteur*(.93+.2*Math.sin(x*.022)+.25*alea())
      const force=Math.min(1,5*t,6*(1-t))*(.45+.22*alea()+.068*Math.cos(x*.18))
      forme([[x-1.6,haut],[x+1.6,haut],[x+1.6,y],[x-1.6,y]],v(haut,y,[0,ton+'00'],[.71,ton+'69'],[1,ton]),force*intensite)
    }
  }
  flou(8,()=>ligne(ruban,bord,14,.91*intensite))
  ligne(ruban,bord,2,.75*intensite)
}

function rubans(){
  voile('M-535 108C-74 248 44 -82 324 85C434 135 605 69 678 -41',-535,678,['6042ae','4769ef','8e67ff','e999ff'],133,.75)
  voile('M142 136C349 -2 486 235 764 68C882 -3 917 71 992 -35',142,992,['8774fb00','19cae9','36ffdf','6dfff6'],155,.95)
  voile('M585 213C736 150 1005 184 1020 119C1028 87 965 93 940 94',585,940,['4a83ff00','786bfc','ed88ff'],82,.88)
  voile('M483 170C823 247 724 104 940 94C1096 87 1114 111 1268 -28',483,1268,['5755fe00','38ecfb','2dffbd','74f8fb'],130,.99)
  voile('M1083 133C1375 -24 1576 142 1841 -35',1083,1841,['8a70ff00','e671ff','8dbaff','42fbd8'],135,.74)
  voile('M1474 168C1543 215 1743 209 1681 124',1474,1681,['9a70fc00','bd6dfd','e7a5ff'],102,.73)
  voile('M1370 213C1668 178 1559 127 1711 119C2028 101 1861 -32 2394 26',1370,2394,['e47fff00','3ff7fb','3cf9c9','a381fd','38ffe9'],173,.93)
}

function lune(){
  lumiere(1400,174,384,177,'ff91cb',.72)
  lumiere(1400,136,188,153,'ffb6a1',.84)
  poser(1400,132,1,()=>{
    const croissant='M-14 -88C-84 -32 -23 77 68 32Q84 24 89 13C80 86 -14 119 -67 60C-117 4 -78 -82 -14 -88Z'
    flou(13,()=>forme(croissant,'ffdc8d',.87))
    forme(croissant,gradient(-42,-79,45,91,'fffde1','fff8aa','ffc584','ff9082'))
    masque(croissant,()=>{
      forme('M-14 -88C-88 -49 -63 92 75 28L27 -56Z','fffdda',.49)
      for(const [x,y,t] of [[-60,4,10],[-52,-23,6],[-46,23,4],[-28,52,15],[11,61,6]]){
        ovale(x,y,t,t,'f09171',.27)
        ovale(x-1,y+2,t*.88,t*.87,'ffdfa4',.89)
      }
    })
    ligne(croissant,'fffde5',2.4,.99)
    etoile(25,-18,28,'ffe77e')
    etoile(25,-18,18,'fffdeb')
    etoile(62,-49,7,'fff9da')
    etoile(-45,27,6,'ffffff')
    ligne('M-115 40Q-68 113 20 95M-15 -113Q-75 -104 -106 -45','fff5cc',1.5,.67)
    ovale(-118,33,3,3,'ffebc1')
    ovale(-111,-35,3.8,3.8,'ffebc1')
    for(let i=0;i<5;i++)ovale(49+i*9,88-i*5,1.8,1.8,'ffedc5',.84)
  },1,.09)
}

function pic(x,y,k,ton){
  poser(x,y,k,()=>{
    const s='M-167 116L-128 74L-85 67L-60 39L-43 38L-10 5Q-4 -1 1 4L24 25L50 40L68 62L85 55L163 112V183H-167Z'
    forme(s,v(7,149,ton,'5642be','2f2894'))
    masque(s,()=>{
      forme('M-191 123L-75 38L-15 0L6 -6L-11 45L-26 46L-65 97L-82 89L-136 145Z',gradient(-77,13,-30,103,'fdacdb','a878f4','4d5abf'))
      forme('M-60 72L0 -1L28 21L94 78L23 45L-1 35L0 28L-20 47L-16 34Z',v(-1,53,'fdc8ef','a29df9','828ff4'))
      forme('M-90 65L-44 25L-19 0L2 -6L81 49L54 54L29 36L31 43L-2 12L-11 32L-13 22L-38 49L-39 44L-65 64L-58 52Z',h(-69,38,'7d97f7','e1cfff','fff4ea','f6bdef'))
      forme('M0 17L67 107L35 73L23 74Z','8f78ec',.77)
      ligne(s,'f4caff',2.5,.68)
    })
  },Math.abs(k)*1.01)
}

function brume(){
  const r=hasard(1817)
  const groupes=[
    [-492,492,110,'535fe1','3135a1',.64],[-488,636,130,'384ccd','20165d',.92],
    [-496,851,110,'9a6aff','34218a',.91],[-460,958,139,'8077ea','302cb1',.95],
    [-489,1061,105,'52d6ff','3d56cd',.97]
  ]
  for(const [depart,niveau,taille,clair,fonce,op] of groupes){
    const haut=x=>niveau+70*Math.sin(x*.002+1)-54*Math.cos(.006*x+1)+30*r()
    let x=depart,y=haut(x)
    const s=[['M',x,y]]
    while(x<2490){
      const a=taille*(.68+1.12*r()),q=a*(.42+.4*r())
      const u=x+a,t=haut(u)
      s.push(['C',x+a*.22,y-q,u-a*.22,t-.74*q,u,t])
      x=u;y=t
    }
    const contour=s.map(([lettre,...pts])=>lettre+pts.join(' ')).join('')
    const silhouette=contour+'V1280H-499Z'
    forme(silhouette,v(niveau-132,niveau+92,clair,fonce),op)
    masque(silhouette,()=>{
      for(const [code,x,y] of s)if(code==='C')lumiere(x,y+47,taille,taille*.88,clair,.59)
      ligne(contour,v(niveau-160,niveau+48,'ffe0ff','b6e2ff55'),3,.56)
    })
  }
}

function ciel(){
  const r=hasard(840)
  forme('M-490 -110H2510V1150H-490Z',v(0,1080,[0,'111555'],[.11,'422597'],[.236,'fe91d5'],[.37,'5556db'],[.6,'30208a'],[.81,'170e57'],[1,'533fee']))
  lumiere(429,151,341,175,'ae67ff',.82)
  lumiere(1149,270,684,177,'ffb998',.81)
  rubans()
  for(let i=0;i<1170;i++){
    const x=r()*2920-500,y=r()*1080,b=.32+1.64*r()
    if((y>195&&y<474)||Math.hypot(x-1400,y-132)<95)continue
    ovale(x,y,b,b,'fff8fe',.28+r()*.68)
    if(i%18===0)etoile(x,y,2+r()*5.7,i%7?'ffedcf':'d6ffff')
  }
  lune()
  for(const a of [[-238,138,-1.47],[34,211,.95],[232,188,-.89],[621,177,.94],[744,211,-.81],[889,167,.99],[1002,203,.72],[1141,146,-1.21],[1261,192,-.72],[1520,198,.94],[1662,149,1.46],[1876,194,-1.1],[2063,159,1.29],[2281,186,-1.12]])pic(...a,'885dde')
  forme('M-468 262Q-209 219 82 281Q265 234 463 248C784 277 736 167 926 237Q1006 297 1225 224Q1296 207 1439 243Q1694 204 1935 240L2344 205V456H-468Z',v(213,453,'7062d6','4441ac','4840b8'))
  // Quelques sapinières à peine détachées du versant au fond des cols.
  const alea=hasard(119)
  for(const [x,y,w,pente] of [[-260,258,429,22],[683,246,194,16],[1017,259,280,-18],[1684,239,469,27]]){
    for(let i=0;i<w;){
      const b=16+26*alea(),a=x+i,t=y+Math.sin(i*.028)*7+i*pente/w
      const pin='M0 -46Q1 -32 8 -27L5 -27Q8 -18 13 -15L8 -15Q13 -7 17 -4L13 -4L20 16H-20L-12 -4L-17 -4Q-9 -15 -9 -17L-14 -16L-5 -28L-9 -26Q-1 -39 0 -46Z'
      poser(a,t,b/45,()=>forme(pin,v(-42,14,'5651ae','6259bd','6e5ec500'),.73))
      i+=4+12*alea()
    }
  }
  lumiere(1376,246,326,116,'ffb8bd',.86)
  forme('M-453 296H2384V581H-453Z',v(296,581,'4337a000','332999','29209500'))
  brume()
  // Vent stellaire dans les échappées sous les deux rives.
  for(const [x,y,k] of [[43,839,1],[1766,744,1.2],[641,964,.76],[1277,938,-.49]]){
    poser(x,y,k,()=>{
      for(let i=0;i<3;i++){
        const s='M-235 -8Q-84 26 78 -7T329 -11'
        poser(i*18,7*i,1,()=>ligne(s,h(-164,291,'83ffff00','fdabf7','8ffff700'),1.8-i*.31,.66))
      }
      for(let i=0;i<39;i++){
        const u=r()*386-166,z=-Math.sin(u*.01)*13+(r()-.53)*53
        if(i%8===0)etoile(u,z,4+4*r(),'fff4ad')
        else ovale(u,z,1.6,1.6,'ffe2a6',.79)
      }
    },Math.abs(k),-.23)
  }
}
module.exports={ciel}
