// Le cours de la scène positionne les deux rives sous chaque tablier.
// Plus haut, les vasques s'élargissent sous les corniches du jardin.
const {Path2D,forme,ligne,v,h,ovale,lumiere,masque,poser,groupe}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function rives(lit,projection,debut,fin){
  const axes=lit.points, ouest=[],est=[]
  for(let i=0;i<axes.length;i++){
    const [x,y]=axes[i]
    if(y<debut||y>fin)continue
    const [x0,y0]=axes[Math.max(0,i-1)], [x1,y1]=axes[Math.min(axes.length-1,i+1)]
    const a=Math.atan2((y1-y0)/projection,x1-x0)
    const dx=Math.sin(a)*lit.largeur/2,dy=Math.cos(a)*projection*lit.largeur/2
    ouest.unshift([x-dx,y+dy])
    est.push([x+dx,y-dy])
  }
  return {ouest,est}
}

function serpentine(lit,projection){
  const {ouest,est}=rives(lit,projection,688,810)
  const p=new Path2D()
  p.moveTo(...lit.points[0])
  p.bezierCurveTo(808,343,815,406,766,420)
  p.bezierCurveTo(709,435,717,493,750,508)
  p.bezierCurveTo(810,533,832,538,840,563)
  p.bezierCurveTo(850,587,808,614,881,640)
  p.bezierCurveTo(901,648,887,665,...est[0])
  for(const a of est)p.lineTo(...a)
  for(const a of ouest)p.lineTo(...a)
  p.bezierCurveTo(804,662,765,684,779,635)
  p.bezierCurveTo(787,605,667,602,701,553)
  p.bezierCurveTo(725,512,584,521,628,478)
  p.bezierCurveTo(644,462,713,465,690,407)
  p.bezierCurveTo(677,373,711,351,...lit.points[0])
  p.closePath()
  return p
}

function orient(lit,projection){
  const {ouest,est}=rives(lit,projection,407,482)
  const p=new Path2D()
  p.moveTo(...lit.points[0])
  p.bezierCurveTo(1166,292,1213,386,1147,390)
  p.quadraticCurveTo(1130,391,...est[0])
  for(const a of est)p.lineTo(...a)
  p.bezierCurveTo(1141,497,1197,471,1208,493)
  p.bezierCurveTo(1223,515,1152,491,1104,522)
  p.bezierCurveTo(1071,544,1041,506,...ouest[0])
  for(const a of ouest)p.lineTo(...a)
  p.bezierCurveTo(1068,397,1048,401,1066,366)
  p.quadraticCurveTo(1062,355,...lit.points[0])
  p.closePath()
  return p
}

// Le rebord arrière et son reflet descendent dans l'eau. L'ombre du
// tablier suit le chemin même si l'on supprime les décors du port.
function vasque(zone,lit,contour,profondeur){
  zone.fill(contour)
  ligne(contour,v(320,768,'8083ec','8592f2','a8adff','606ad1'),19,.84)
  ligne(contour,v(318,660,'ffe4f9','a4eef5','f0cdff'),5.6)
  forme(contour,v(311,675,'2a419f','1e329b','334ebb','1634a6'))
  masque(contour,()=>{
    poser(4,profondeur*.57,1,()=>forme(contour,v(339,680,'0447b6','0a79d4','006fce')))
    poser(5,profondeur,1,()=>forme(contour,v(318,790,'1257b6','03accb','005fb6','00b6d2','12c9e6','007dc2')))
    lumiere(803,584,136,68,'06fff7',.41)
    lumiere(722,408,87,56,'3bfbf7',.52)
    lumiere(1103,391,79,54,'29fcfa',.46)
    for(const [x,y,w] of [[711,394,19],[733,403,13],[770,388,10],[658,484,22],[681,489,8],
      [726,532,12],[762,548,31],[750,557,13],[811,573,15],[780,590,11],[854,660,23],
      [1125,372,16],[1145,365,8],[1100,410,21],[1083,512,9],[1190,495,13]]){
      ovale(x,y,w,2.4,'9ffff9',.78)
    }
    for(const pont of lit.ponts){
      const [a,b,,,x,y]=pont.pose
      const pente=b/a
      groupe(c=>{
        c.transform(1,pente,0,1,x+6,y+21)
        forme('M-110 -17H116V13H-110Z','073c8f',.55)
      })
    }
    ligne(contour,'5960d2',2.4)
  })
}

// En amont de l'arche le tablier est la piste de campagne. Les deux
// pieds et l'intrados se dessinent depuis la rive aval relevée par Pont.
function arcade(pont){
  const [a,b,c,d,x,y]=pont.pose,s=Math.sign(d)
  const dx=x+c*pont.largeur*s,dy=y+d*pont.largeur*s
  const l=Math.abs(a)*pont.longueur,rayon=l-11
  groupe(ctx=>{
    ctx.transform(1,b/a,0,1,dx,dy)
    const r=rayon
    const voute='M'+(-r)+' 27C'+(-r*.64)+' 5 '+r*.54+' 4 '+r+' 27'
    const mur=voute+'L'+(l+3)+' 24V-10H'+(-l-3)+'V24Z'
    poser(1,5,1,()=>forme(mur,'18368e',.85))
    forme(mur,h(-l,l,'9885ea','efd0f4','c7aff1','8f78dc'))
    ligne(voute,'fff2e4',3.3)
    for(const signe of [-1,1]){
      const u=(l-4)*signe
      ovale(u,25,11,4,'192790',.54)
      forme([[u-6,-6],[u+6,-6],[u+7,25],[u-7,25]],h(u-7,u+7,'fde7ee','ffeed2','c880c2'))
      ovale(u,24,7,2.2,'ffd59e')
      ovale(u,12,8,2.8,'ffde75')
    }
    ligne([[-l-3,6],[l+3,6]],'fff3bf',3.4)
    ligne([[-l,8],[l,8]],'ffa73a',1.8)
  })
}

function verifierPonts(plan){
  if(plan.cours.length!==2)throw Error('Les deux lits du port sont nécessaires.')
  for(const lit of plan.cours){
    if(lit.ponts.length!==1)throw Error('Prévoir un seul ouvrage par canal.')
    if(lit.ponts[0].anomalie)throw Error(lit.ponts[0].anomalie)
  }
}
function canaux(zone,plan){
  verifierPonts(plan)
  const [cascade,canal]=plan.cours
  vasque(zone,cascade,serpentine(cascade,plan.projection),20)
  vasque(zone,canal,orient(canal,plan.projection),13)
  for(const lit of plan.cours)arcade(lit.ponts[0])
  sources(cascade,canal)
  for(const chute of chutes(plan))rideau(...chute)
}

// Au niveau du port, l'eau franchit le rebord et tombe dans la lagune.
function rideau(x,y,impact,largeur){
  const k=largeur/2
  poser(x,y,k,()=>{
    const s='M-1.08 -.14Q-1.1 -.13 -1.02 .17L-1.07 1H1.06L.99 .16Q.99 -.1 1.15 -.14Z'
    forme(s,h(-1,1,'92ffff','03e5ed','04c5e1','04edf3','10cbdf','94ffff'))
    masque(s,()=>{
      forme('M-.43 -.22Q-.8 -.02 -.7 .18L-.78 1H-.46L-.45 .16Q-.47 -.02 -.2 -.27Z',v(-.22,1,'ffffff','73fbff','29f2f6'))
      forme('M.27 -.19Q.02 -.14 .11 .22L.03 1H.51L.44 .12Q.45 -.07 .6 -.19Z','01a2d4',.66)
      forme('M.16 .04V1H.32L.25 .04Z','b9ffff')
      forme('M-1.07 .04Q-.84 .01 -.69 .12Q-.63 .05 -.46 .07Q-.23 .05 -.11 .27Q.04 .01 .32 .1Q.71 .04 .98 .13L1.2 -.1H-1.3Z','f5ffff')
      forme('M-1.09 -.13L-.86 -.17L-.79 -.06L-.31 -.09L-.07 -.22L-.08 -.07L.46 -.02L.62 -.15L1.27 -.05V.03H-1.14Z','b8ffff')
    })
  },impact-y)
  lumiere(x,impact,k*2.7,k*.91,'79ffff',.81)
  ovale(x,impact+2,k*1.72,k*.25,'00c6cb')
  ovale(x,impact,k*1.42,k*.24,'ddffff')
  for(const [dx,r] of [[-.94,.27],[-.56,.42],[-.04,.34],[.49,.47],[.95,.28]]){
    ovale(x+k*dx,impact-2,k*r,k*r*.8,v(impact-k*.37,impact+6,'a2ffff','ffffff','eafffc'))
  }
  poser(x,impact,k/30,()=>{
    ligne('M-55 -2Q-72 7 -33 10M32 10Q64 9 59 0M-25 16Q-12 20 9 19','c4ffff',3,.87)
  })
}

function chutes({cours:[cascade,canal]}){
  const [a,b]=cascade.points[0],[u,w]=canal.points[0],[x,y]=cascade.points.at(-1)
  return [[a,b-9,b+31,42],[u+10,w-49,w+24,33],[x,y-8,842,cascade.largeur*.96]]
}

function sources(cascade,canal){
  const [a,b]=cascade.points[0]
  // L'eau sort de la bouche ombrée de la corniche.
  poser(a,b-2,1,()=>{
    const arche='M-34 2Q-32 -36 -1 -37Q32 -36 32 2Z'
    forme(arche,h(-32,31,'9991eb','ffdcbb','fff3d3','efc1e6','8587d7'))
    forme('M-26 4Q-25 -31 0 -31Q24 -30 25 4Z',v(-29,4,'061567','083282','0198c8'))
    ligne('M-31 -4Q-29 -35 -1 -35Q28 -35 29 -6','fff8da',2.4)
    for(const s of [-1,1])ovale(s*30,0,6,3,'f7c4c0')
  })
  const [u,w]=canal.points[0]
  poser(u+10,w-49,1,()=>{
    const s='M-31 -16C-17 -32 23 -30 40 -17Q48 -8 19 1L12 12L-17 9Q-19 1 -31 -4Q-40 -9 -31 -16Z'
    ligne(s,'fff6dd',5)
    forme(s,v(-27,4,'1055b0','00dbed','7ffaff'))
    ligne('M-18 -14Q1 -20 16 -14','aeffff',2.7)
  })
}

module.exports={canaux,chutes,rideau}
