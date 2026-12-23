const {poser,forme,ovale,ligne,gradient,v,h,lumiere,flou,masque,hasard}=require('./sous_bois.cjs')
const {lisiere}=require('./lisiere.cjs')
const lunes={saule:[748,78,28,478,130],cascades:[103,33,18,402,90],
  racines:[480,64,21,597,145],marais:[701,33,22,307,80],
  spores:[83,31,25,326,95],minuit:[706,29,21,306,81]}
function croissant(x,y,r){
  poser(x,y,r/25,()=>{
    lumiere(0,0,45,43,'ffae22',.23,.33)
    const s='M14 -18C39 -1 16 32 -10 23Q-16 21 -20 14C4 25 25 4 14 -18'
    flou(5,()=>forme(s,'ffcf26',.61))
    forme(s,v(-20,25,'fff8be','ffdc53','fff095'))
  })
}
function horizon(points,teinte,yfin=680){
  for(const [x,y,r] of points){
    forme(`M${x-r} ${y}Q${x-r} ${y-r} ${x} ${y-r}A${r} ${r} 0 0 1 ${x+r} ${y}V${yfin}H${x-r}Z`,teinte)
    ovale(x,y,r,r,teinte)
  }
}
function silhouette(x,y,k,t,retombant){
  poser(x,y,k,()=>{
    forme('M-7 0C-7 -26 -37 -21 -52 -41Q-23 -29 -16 -29L-36 -61H-26Q-1 -16 -5 -45L-11 -64H-5L2 -42L16 -65L18 -61L6 -34Q32 -42 37 -60Q40 -44 20 -35L35 -38L56 -46L42 -38Q3 -29 7 0',t)
    for(const [a,b,r] of [[-50,-40,24],[-32,-48,24],[0,-60,35],[35,-43,25],[57,-37,17]]){
      if(retombant)for(let i=-1;i<=1;i++)ovale(a+i*r*.78,b+10,r*.16,15+4*i,t)
      forme(`M${a-r} ${b+5}a${r} ${r} 0 0 1 ${r*2} 0Q${a+r} ${b+14} ${a} ${b+8}Q${a-r} ${b+15} ${a-r} ${b+5}`,t)
    }
  },Math.abs(k))
}

function ciel(id){
  const [x,y,r,ax,ay]=lunes[id],e=hasard(x*3)
  forme('M0 0H1200V675H0',v(0,420,'001280','0d43dc','0052e1','06298a'))
  lumiere(720,184,625,148,'224cf6',.72)
  poser(ax,ay,1,()=>{
    const s='M0 0C111 -154 235 -38 306 -133C268 -23 135 -132 0 0'
    flou(11,()=>ligne(s,h(6,310,'008dff00','09d1ff','1cffba','0ee1f600'),16,.65))
    forme(s,h(0,282,'005cf400','0098ff','00ead0','0849d700'))
    lumiere(195,-78,52,10,'13ffd2',.83)
  },ay/119)
  for(let i=0;i<162;i++){
    const u=1200*e(),w=8+132*e(),b=(.57+e()**2*2.5)
    if(Math.hypot(u-x,w-y)<r*1.38)continue
    const intensite=.72+e()*.28
    if(id==='saule' && Math.hypot(u-460,w-135)<18)continue
    forme([[u-b,w],[u,w-b],[u+b,w],[u,w+b]],'ffffff',intensite)
  }
  croissant(x,y,r)
  if(id==='spores'||id==='minuit')return lisiere(id)
  const niveau={saule:186,cascades:130,racines:200,marais:130}[id]
  for(let i=0;i<2;i++){
    let liste=[]
    for(let u=-30;u<1260;){
      const b=17+44*e()
      liste.push([u,niveau+42*i+38*Math.cos(.011*u+x)+e()*29,b])
      u+=b*(.55+e()*.77)
    }
    horizon(liste,i?v(niveau-45,500,'002580','03175e','042795'):v(niveau-35,280,'00349d','012278'))
  }
  let arbres={
    saule:[[615,168,.74],[724,189,.57],[850,166,.65],[984,149,.69]],
    cascades:[[338,111,.49],[435,138,.79],[686,152,.72]],
    racines:[[45,157,.93],[305,105,.86],[495,223,.85],[766,206,1.04],[1124,132,1]],
    marais:[[228,143,.85],[448,131,.59],[776,132,.72],[903,135,.79],[1086,158,.9]]
  }
  for(const [a,b,k] of arbres[id])silhouette(a,b,k,'002481',id==='saule')
}
function nuages(id){
  const profiles={
    saule:[[-3,574,63],[53,589,42],[75,620,39],[146,696,73],[204,705,64],[310,723,74],[390,699,83],[501,702,66],[513,700,101],[612,708,68],[790,726,79],[861,697,78],[978,681,87],[1076,620,37],[1198,690,177]],
    cascades:[[-17,500,49],[-3,606,85],[112,667,75],[191,720,82],[268,683,66],[361,691,95],[471,709,75],[611,693,95],[675,625,40],[719,691,55],[819,707,78],[903,680,82],[998,685,66],[1084,630,47],[1204,673,137]],
    racines:[[-6,625,92],[114,666,72],[162,734,106],[390,724,80],[641,690,82],[690,632,53],[880,700,64],[942,701,92],[1030,690,81],[1103,640,79],[1204,608,110]],
    marais:[[-7,615,56],[84,684,83],[136,690,59],[225,726,75],[883,749,105],[979,742,88],[1096,753,116],[1199,640,87]],
    spores:[[-3,508,44],[44,560,58],[-2,632,106],[92,696,100],[183,700,91],[256,744,101],[349,731,77],[816,774,101],[933,734,94],[1039,695,80],[1116,640,70],[1204,620,103]],
    minuit:[[-5,576,77],[59,600,65],[96,618,54],[174,692,98],[263,738,111],[354,735,96],[510,707,90],[600,733,89],[779,754,97],[891,712,85],[1001,690,105],[1119,625,79],[1196,617,121]]
  }
  const p=profiles[id]
  horizon(p,h(0,1200,'0783ff','39d5ff','27bfff','27c3ff','006cff','00caff','1c9bff'))
  horizon(p.map(([x,y,r])=>[x-5,y+10,r*.976]),v(530,691,'0871ff','006bf4','0048d5'))
  horizon(p.map(([x,y,r])=>[x-14,y+38,r*.84]),v(575,715,'0246d6','0031b7'))
}

// Le bord supérieur et le pied sont deux silhouettes indépendantes.
// Les prismes convergent vers le bas sans découper la surface jouable.
function paroi(s,g,d,y,b,taille=80,teinte=0){
  forme(s,v(y,b,teinte?'0f37aa':'142da3','042084','021457'))
  const e=hasard(g+170)
  masque(s,()=>{
    for(let x=g-7;x<d;){
      const w=taille*(.48+e()*.85),p=x+((g+d)/2-x)*.12+(e()-.5)*53
      const bas=b-e()*(b-y)*.34
      forme([[x,y],[x+w,y],[p+w*.56,bas-53],[p,bas],[p-5,(bas+y)/2]],
        gradient(x,y,p+w,bas,'072083',e()>.46?'1b31b8':'142bab','2033c5'),.87)
      forme([[x,y],[x+w*.29,y],[p+w*.32,bas-40],[p,bas]],'4455eb',.17)
      x+=w+taille*(.16+e()*.57)
    }
  })
}
function mousse(s,y,b,clair=0){
  forme(s,v(y,b,clair?'079f65':'008468','005e66','00816a'))
  masque(s,()=>{
    const e=hasard(39+y)
    for(let x=-130;x<1380;x+=80+e()*99){
      lumiere(x,y+e()*(b-y),170,73,e()<.5?'04ac72':'002860',.28)
    }
  })
}
function rebord(s,haut,bas,clair=0){
  poser(0,8,1,()=>forme(s,'007864'))
  forme(s,v(haut,bas,...(clair?['9fe541','50c946','0e9368']:['66d449','26b75e','008568'])))
}
function frise(s,k=0){
  ligne(s,'005868',17,.82)
  poser(0,-6,1,()=>ligne(s,h(0,1200,...(k?['00b475','7fe141','078d65','8be03f','00956b']:['009d69','61d84d','009d69','6ed640','00916a'])),13))
}
module.exports={ciel,nuages,horizon,paroi,mousse,rebord,frise,croissant}
