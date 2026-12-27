const {Path2D,poser,forme,ligne,v,h,lumiere,masque,ovale,stalactite,hasard} = require('./glace.cjs')

// Deux rives prises sur les échantillons de la scène, dans le plan du sol.
// La source s'évase dans la boucle avant de se resserrer entre les socles.
function ruisseau(lit,projection){
  const points=lit.points, [x0,y0]=points[0], [x1,y1]=points.at(-1)
  const bords=[[],[]]
  for(let i=0;i<points.length;i++){
    const [x,y]=points[i], [a,b]=points[Math.max(0,i-1)], [u,t]=points[Math.min(points.length-1,i+1)]
    const angle=Math.atan2((t-b)/projection,u-a)
    const r=lit.largeur/2*(1+.07*Math.exp(-(((y-y0)/19)**2))+.28*Math.exp(-(((y-y1+21)/27)**2))
      +.17*Math.sin((x-x0)/12)*Math.exp(-(((y-y0)/16)**2))+.1*Math.sin(y*.093))
    for(const s of [-1,1])bords[(s+1)/2].push([x-s*r*Math.sin(angle),y+s*r*projection*Math.cos(angle)])
  }
  const [est,ouest]=bords
  const p=new Path2D()
  p.moveTo(...est[0])
  for(const a of est)p.lineTo(...a)
  for(const a of ouest.reverse())p.lineTo(...a)
  p.bezierCurveTo(x0-61,y0+27,x0-52,y0-16,...est[0])
  p.closePath()
  return p
}

function cascade(x,y,largeur) {
  poser(x,y,largeur/42,()=>{
    const r=hasard(321)
    // La lèvre, le coude et l'impact sont trois profils différents.
    const nappe='M-26 -34Q-30 -18 -29 2C-28 45 -34 86 -47 140Q-22 162 25 148C21 107 41 17 26 -28Q14 -39 -26 -34Z'
    lumiere(-12,153,140,44,'02edf7',.66)
    ovale(-12,155,91,16,'04a0d8',.72)
    ovale(-11,155,77,11,'44fff1',.88)
    ovale(-12,154,71,10,'08c2df',.98)
    ovale(-13,151,53,8,'d5ffff')
    forme(nappe,h(-36,31,'0595ef','00fff4','00cec9','00efe4','76fff5','0bd2e9'))
    masque(nappe,()=>{
      forme(nappe,v(-32,142,[0,'24ecf9'],[.11,'b8fffd'],[.22,'03fffa00'],[.6,'15badc5c'],[1,'c9ffff']))
      forme('M-28 68C-24 13 -14 20 -17 115Q-9 47 -4 75Q3 121 11 124C8 88 17 36 21 85L28 134L31 26V167H-53Z',v(50,150,'11dded','4dfff4','f1ffff'),.91)
      for(let i=0;i<16;i++){
        const u=r()*52-26, a=-15+r()*65
        ligne(`M${u-1} ${a} Q${u+2} 63 ${u-11} 147`,v(a,149,'dfffff','dfffff00','bcffff'),.6+r()*3,.33+r()*.4)
      }
      ligne('M-20 -27C-19 -9 -11 -15 -15 59M2 -32Q12 -14 8 47M20 -23Q29 5 21 55',v(-30,56,'fcffff','68fcff00'),4,.91)
      ligne('M-25 -34Q-30 -18 -29 2C-28 45 -34 86 -47 140M26 -28C41 17 21 107 25 148',v(0,128,'faffff','91fffa','edffff'),4,.94)
    })
    for(let i=0;i<22;i++){
      const u=r()*99-61,t=148-Math.cos((u+12)/45)*13
      const k=4+11*r()
      ovale(u,t+r()*6,k,k*.84,v(t-k,t+k,'ffffff','cdfff6','5bf5fa'))
    }
    for(let i=0;i<34;i++){
      const u=r()*151-85,t=158-r()*35
      const k=1+r()*2.2
      ovale(u,t,k,k,'e7ffff',.76)
    }
    ligne('M-96 147C-125 170 -37 179 36 169M56 166Q108 153 67 149M-60 179Q-9 188 38 178','a6fffd',2,.82)
  },.8)
}

function pontDeGlace(pont) {
  if(pont.anomalie)throw Error(pont.anomalie)
  const [a,b,,,x,y]=pont.pose
  if(Math.abs(b)>.03)throw Error('Adapter la voûte à la nouvelle inclinaison du tablier.')
  // La chaussée va ici de droite à gauche. Seule la normale projetée
  // détermine le bord proche, jamais le sens de circulation.
  const largeur=pont.largeur*Math.abs(pont.pose[3])
  poser(x,y+largeur+4,pont.longueur*Math.abs(a)/46,()=>{
    const arc='M-45 0H45L27 25L19 28C16 9 -15 10 -20 27L-32 19Z'
    forme(arc,v(0,28,'0739a5','0079c7','00d3ed'))
    ligne('M-20 27C-15 10 16 9 19 28','65f5ff',2.2)
    forme('M-38 0L-23 23Q0 1 25 23L40 0Z',v(1,22,'3d87df','30cef5','06a7e8'))
    for(let i=-2;i<=2;i++)ligne([[13*i,1],[9*i,13+2*Math.abs(i)]],'1156b2',1.8,.74)
    stalactite(-17,15,4.2,15)
    stalactite(15,14,6,12)
  },1)
  for(const signe of [-1,1]){
    poser(x,y+(signe>0?largeur+7:-largeur-4),pont.longueur/46,()=>{
      for(let i=0;i<4;i++){
        poser(-34.5+i*23,0,1,()=>{
          forme('M-12 0Q-12 -4 -6 -5H9Q12 -5 12 -1L10 6Q10 10 -9 9Q-12 8 -12 0Z',v(-4,10,'66d5ff','45b9f4','1563c3'))
          forme('M-12 -1Q-11 -7 -4 -7H6Q11 -7 12 -1Q12 3 6 3H-8Q-12 2 -12 -1Z',v(-8,3,'fff5de','d8f6ff','8adaff'))
          ligne('M-10 -3Q-7 -7 8 -5','ffffff',1.5)
        })
      }
    },1)
  }
}

function torrent(plan){
  const [lit]=plan.cours, chemin=ruisseau(lit,plan.projection)
  if(lit.ponts.length!==1)throw Error('Le torrent doit traverser une seule fois la voie.')
  const [x,y]=lit.points[0]
  ligne(chemin,v(y,740,'78a3e6','78abe8','e9edff'),16,.54)
  ligne(chemin,v(y,740,'fff5ed','e4f2ff','ebfaff'),8)
  forme(chemin,v(y,750,'246ece','03cae9','09addf'))
  masque(chemin,()=>{
    poser(1,11,1,()=>forme(chemin,v(y,743,'063d92','036bc6','0bddf4','04c4e3','1df8ff')))
    const facette=hasard(805)
    for(let u=x-51;u<x+144;){
      const w=3+facette()*18, bas=y+3+facette()*12, devers=facette()*10-1
      forme([[u,y-25],[u+w,y-25],[u+devers+w*.86,bas],[u+devers,bas-6]],
        v(y-19,bas,'74fcff','00cdff00'),.24+.32*facette())
      u+=w+facette()*3
    }
    ligne(chemin,h(x,x+142,'98f8ff','0088e1','b2fbff'),3,.93)
    lumiere(x+27,y+9,61,17,'05fffe',.68)
    ovale(x+23,y+9,15,2,'a4fff7',.72)
    const [,,,b,u,t]=lit.ponts[0].pose
    lumiere(u,t-b*22,49,60,'042462',.94)
    const r=hasard(142)
    for(let i=0;i<38;i++){
      const [x,y]=lit.points[Math.floor(r()*lit.points.length)]
      ovale(x+31*(r()-.5),y+5,r()*8+1,r()*1.7,'bbffff',.26+r()*.53)
    }
  })
  poser(x,y,1,()=>{
    forme('M-60 32C-38 34 -30 20 -15 20C-4 20 8 13 26 17C43 21 68 13 80 37Q83 45 80 55Q21 39 -60 32Z',v(16,45,'fff4de','dceaff','bdd8ff00'))
    forme('M-55 32C-35 32 -29 20 -15 20Q-11 20 5 17Q-11 20 -20 27Q-36 36 -55 32Z','fff8ef')
    forme('M123 12C137 22 157 19 175 36Q143 26 132 46Q139 31 123 12Z',v(11,31,'fffce9','c3e3ff'))
    stalactite(55,-16,5,11)
    stalactite(61,-16,3,7)
  })
  cascade(...lit.points.at(-1),lit.largeur)
  // Les deux lèvres interrompent les filets du torrent au bord du vide.
  poser(...lit.points.at(-1),1,()=>{
    forme('M-76 -36C-48 -57 -40 -31 -27 -36C-17 -41 -23 -25 -29 -14Q-31 -26 -76 -36Z',v(-49,-14,'fff7e2','dbedff','9bcafa'))
    forme('M23 8C36 -11 23 -39 31 -43C35 -29 40 -17 59 -14Q72 -12 82 -2Q46 -12 23 8Z',v(-38,1,'fffaff','94bffa'))
    stalactite(-35,-21,9,29)
    stalactite(35,-2,11,45)
    stalactite(45,0,6,22)
  })
  pontDeGlace(lit.ponts[0])
}
module.exports={torrent,ruisseau}
