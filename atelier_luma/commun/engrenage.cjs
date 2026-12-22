// Disque complet vu de face. Le gris 128 représente le métal nu.
// Le shader projette le disque et lui donne l'éclairage fixe de son puits.
const {groupe,forme,ligne,ovale,masque,Path2D,gradient}=require('./pinceaux.cjs')

function couronne(r,b){
  const p=new Path2D()
  p.arc(0,0,r,0,Math.PI*2)
  p.closePath()
  p.moveTo(b,0)
  p.arc(0,0,b,0,Math.PI*2,true)
  p.closePath()
  return p
}
function cercle(r,t,largeur,alpha=1){
  const p=new Path2D()
  p.arc(0,0,r,0,Math.PI*2)
  ligne(p,t,largeur,alpha)
}
function repartir(n,phase,peindre){
  for(let i=0;i<n;i++)groupe(c=>{
    c.rotate(phase+i*Math.PI*2/n)
    peindre(i)
  })
}

function roue({rayon:r,dents,branches,base,interieur,axe}){
  if(!(r>base&&base>interieur&&interieur>axe&&axe>0&&dents>=8)) throw Error('Profil de roue invalide')
  const k=Math.max(.56,r/200)
  const pas=Math.PI*2/dents
  const pied=Math.sin(pas*.258)*base
  const nez=Math.sin(pas*.192)*r
  const chanfrein=Math.min(2*k,nez*.27)
  const gris=i=>Math.round(i).toString(16).padStart(2,'0').repeat(3)
  // Les branches et le moyeu passent derrière la jante.
  repartir(branches,.36,()=>{
    const l=(base-interieur)*.47,b=interieur+4
    const contour=`M${-l*.82} 0L${-l} ${-b}H${l}L${l*.82} 0Z`
    forme(contour,gradient(-l,-b,l,0,'666666','858585','737373'))
    ligne([[-l,-b],[-l*.82,0]],'bfbfbf',1.45*k)
    ligne([[l,-b],[l*.82,0]],'393939',2.2*k)
  })
  ovale(0,0,axe,axe,'757575')
  cercle(axe,'b2b2b2',1.7*k)
  cercle(axe*.71,'565656',2*k)
  cercle(axe*.34,'969696',1.8*k)
  repartir(dents,0,i=>{
    const a=chanfrein
    const z=base-5*k
    const contour=[[-pied,-z],[-nez-a*.4,-r+a],[-nez+a,-r],[nez-a,-r],[nez+a*.4,-r+a],[pied,-z]]
    forme(contour,gris(123+(i*73%9)))
    ligne(contour,'363636',2.1*k,.74)
    ligne(contour.slice(0,4),'cdcdcd',1.36*k,.92)
    ligne(contour.slice(3),'969696',1.04*k)
    ligne([[-pied+k,-base],[-nez+1,-r+1],[nez-a,-r+1]],'eeeeee',.48*k,.62)
  })
  const jante=couronne(base,interieur)
  forme(jante,'808080')
  cercle(base,'cecece',1.19*k,.85)
  cercle(interieur,'252525',2.4*k)
  cercle(interieur+.92*k,'dddddd',1.22*k)
  // Petits renfoncements, gorges et rayures solidaires de la rotation.
  masque(jante,()=>repartir(dents,.02,i=>{
    const d=base-(base-interieur)*(.21+(i*13%9)*.026)
    ovale(0,-d+.98*k,1.9*k,2.4*k,'aeaeae',.47)
    ovale(0,-d,1.83*k,2.3*k,'353535',.66)
    ovale(.36*k,-d+.16*k,1.18*k,1.48*k,'494949')
    if(i%3===1){
      ligne([[pied*.78,-base+2*k],[pied*.78-2*k,-base+5*k],[pied*.78,-base+8*k]],'444444',1.31*k,.74)
    }
    if(i%4===2)ligne([[0,-interieur],[1.3*k,-interieur-5*k],[.4*k,-interieur-9*k]],'444444',1.3*k,.71)
    const t=(i*17%7)-3
    for(let n=0;n<8;n++){
      const x=Math.sin(27*i+n)*nez,y=-base+(base-interieur)*(.2+(13*n+i)%11*.062)
      ovale(x,y,.4*k,.95*k,n%2?'fdfdfd':'121212',.11)
    }
    if(t===3)ligne([[8*k,-interieur-1],[12*k,-interieur-4],[14*k,-interieur-4]],'dbdbdb',.78*k,.66)
  }))
}

function disque(config){
  const r=config.rayon+3
  return [[-r,-r,2*r,2*r],()=>roue(config)]
}
module.exports={disque}
