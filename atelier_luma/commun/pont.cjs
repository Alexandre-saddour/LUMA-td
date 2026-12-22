const {groupe,masque,forme,ligne,flou,h,v,gradient,lumiere,patine} = require('./pinceaux.cjs')

// Pont de basalte sur un tronçon horizontal, vu de trois quarts.
// L’axe de la faille et le fond ne bougent pas avec la route. Les piles
// rejoignent le fond, les retours du parapet s’alignent sur les virages.
function traversee({gauche,droite,bas},{axe,fond}) {
  if(Math.min(axe-gauche,droite-axe)<140 || fond-bas<94)
    throw Error('Espace insuffisant pour les culées de ce pont')
  return {x:axe,y:bas,hauteur:fond-bas,gauche:gauche-axe,droite:droite-axe}
}

function local({x,y},fn){
  groupe(c=>{ c.translate(x,y); fn() })
}
function arche(pont){
  local(pont,()=>{
    const H=pont.hauteur+8
    const corps=`M-157 -15L157 -15 165 -4 Q126 27 131 68 V${H} H91 V99
      C91 62 52 33 0 33 C-52 33 -91 62 -91 99 V${H} H-131 V68 Q-126 27 -165 -4Z`
    // Le trou reste transparent. Les voussoirs en éventail sont éclairés
    // du dessous et le filet de lave reste visible entre les deux piles.
    const intrados=`M-91 ${H} V99 C-91 62 -52 33 0 33 C52 33 91 62 91 99 V${H}`
    const extrados=`M-106 ${H} V99 C-106 54 -60 19 0 19 C60 19 106 54 106 99 V${H}`
    flou(5,()=>forme(corps,'0b061e',.86))
    forme(corps,h(-131,131,'14193e','3a2357','612340','3a2357','12153e'))
    masque(corps,()=>{
      lumiere(0,87,171,105,'fc3921',.72)
      for(let d of [1,-1])groupe(c=>{
        c.scale(d,1)
        const joue=`M132 18L106 73 107 109 98 ${H} H163 V9Z`
        forme(joue,v(16,H,'101338','242047','240f2d'))
        forme(`M117 31L111 87 118 ${H} 103 ${H} 86 98 99 40Z`,'852540',.36)
        ligne('M116 81L119 39 138 19','140e35',1.33,.75)
        lumiere(75,63,76,45,'eb4523',.18)
      })
      // Assises horizontales et joints alternés des culées.
      for(let i=0,y=32;y<H;y+=17,i++){
        ligne([[-158,y],[158,y]],'190f34',1.26,.83)
        ligne([[-104,y+1],[106,y+1]],'e45a57',.66,.35)
        for(let x=-144+i%2*17;x<151;x+=34){
          ligne([[x,y],[x,y+16]],'211038',.87,.78)
        }
      }
      ligne(extrados,'160d35',2.2)
      ligne(intrados,v(29,101,'a62a4d','99314d','691b3d'),27)
      for(let i=0;i<18;i++){
        const a=-Math.PI+Math.PI*i/18,b=a+Math.PI/18
        const cote=(angle,rx,ry)=>[Math.cos(angle)*rx,99+Math.sin(angle)*ry]
        const dessus=cote(a,105,79),dessous=cote(a,91,66)
        const pan=[dessus,cote(b,105,79),cote(b,91,66),dessous]
        forme(pan,gradient(...dessus,...dessous,i%3===0?'4b204a':'5c2146','952b4b','dd3e32'))
        ligne([dessus,dessous],'341334',1.24,.92)
        ligne([[dessus[0]+1,dessus[1]],[dessous[0]+.9,dessous[1]]],'ff8262',.7,.45)
      }
      ligne(extrados,'190f34',1.4)
      flou(4,()=>ligne(intrados,'ff551c',4.15,.88))
      ligne(intrados,'ff9c3d',1.78)
      forme('M-174 24L-156 39 -131 51 -95 41 -68 35 -32 23 43 23 105 41 131 50 177 20V-48H-167Z',v(16,54,'0f0b37','16103900'),.68)
      patine(-146,22,146,H,18,.095)
      forme(`M-130 ${H}V${H-35}H130V${H}Z`,v(H-35,H,'340d2b00','210b28'),.75)
    })
    ligne(intrados,h(-92,92,'ff5740','ffbf49','ff6d36','ffa738','ff6231'),1.08,.94)
  })
}

// Une pierre présente sa face avant, un biseau chaud et une coiffe
// légèrement inclinée. Le long des retours, elle tourne avec la chaussée.
function bloc(x,y,X,Y,ep,hauteur,i,loin) {
  const d=Math.hypot(X-x,Y-y),u=(X-x)/d,t=(Y-y)/d
  const p=(s,z,k=0)=>[x+u*s-t*z,y+t*s+u*z+k]
  const a=p(.42,0),b=p(d-.41,0),c=p(d-.34,ep),e=p(.14,ep)
  const f=p(.42,ep,hauteur),g=p(d-.49,ep,hauteur)
  const sur=[p(1,0),p(d-1.6,0),b,c,p(d-1.67,ep+.4),p(1.7,ep+.34),e,a]
  forme([a,b,p(d-.44,0,hauteur),g,f,p(.16,0,hauteur)],'100d33')
  forme([e,c,g,f],h(x,X,'15153f','252356','121640'))
  const feu=loin&&Math.abs(x)<53
  forme(sur,gradient(x,y,X,y+ep,feu?'c66579':i%3?'5856a0':'43438e',feu?'cf7185':'565ea8',feu?'884474':i%2?'49498c':'373d82'))
  ligne([e,c],feu?'f89591':'7777b4',.97,.64)
  ligne([a,b],feu?'ffa577':'c788a7',1.08,.95)
  ligne([a,e],i%2?'ff8c80':'ff9e7a',1,.62)
  ligne([c,g],loin?'dd555c':'a3365b',.92,.85)
  ligne([f,g],'0c0931',1.25)
}
function parapets(pont) {
  local(pont,()=>{
    for(const loin of [true,false]){
      const points=[]
      if(loin){
        // Sur le côté arrière, le virage longe la rive. Une portée plus
        // large raccourcit les retours au lieu d’étirer les pierres.
        const coude=(d,a)=>[[-112,-54],[-107,-44],[-96,-37],[-75,-33]]
          .map(([x,y])=>[x*d,-32+(y+32)*a])
        const k=x=>Math.max(0,1-x/39)
        points.push(...coude(1,k(-pont.gauche-146)),[-51,-33],[-18,-33],[14,-32],[40,-33],
          ...coude(-1,k(pont.droite-144)).reverse())
      }else{
        const coude=(d,a)=>[[-160,-10],[-150,-1],[-130,9],[-97,14]]
          .map(([x,y])=>[x*d,14+(y-14)*a])
        const k=x=>Math.max(0,1-x/44)
        points.push(...coude(1,k(-pont.gauche-146)),[-61,15],[-39,15],[-18,15],[17,15],[35,15],[57,15],
          ...coude(-1,k(pont.droite-144)).reverse())
      }
      const ep=loin?6.6:6.3
      const base=points.map(([x,y])=>[x,y+ep+2])
      ligne(base,'130e39',loin?5:8)
      for(let i=0;i<points.length-1;i++){
        const [x,y]=points[i],[X,Y]=points[i+1]
        const cle=!loin&&Math.abs(x+X)>200 && Math.abs(x+X)<260
        bloc(x,y,X,Y,ep+(cle?1:0),loin?5:cle?10:6,i,loin)
      }
    }
    lumiere(0,-31,68,13,'ff412e',.25)
    lumiere(0,25,78,11,'e43f30',.23)
  })
}
module.exports={traversee,arche,parapets}
