const {forme,ligne,v,h,gradient,lumiere,masque,patine}=require('../chaines/pinceaux.cjs')

const {paliers}=require('./marbre.cjs')

// Joints à mi-distance des centres de deux dalles. Le calcul se fait
// dans le plan du sol, avant de comprimer l'axe vertical à la projection.
function couper(poly,u,t,d){
  const res=[]
  let a=poly.at(-1),f=a[0]*u+a[1]*t-d
  for(const b of poly){
    const g=b[0]*u+b[1]*t-d
    if((f<=0)!==(g<=0))res.push([a[0]+(b[0]-a[0])*f/(f-g),a[1]+(b[1]-a[1])*f/(f-g)])
    if(g<=0)res.push(b)
    a=b;f=g
  }
  return res
}
function arrondir(pts,r){
  const n=pts.length
  return pts.map(([x,y],i)=>{
    const coin=([a,b])=>{
      const t=Math.min(.35,r/(Math.hypot(x-a,y-b)||1))
      return [x+t*(a-x),y+t*(b-y)]
    }
    return (i?'L':'M')+coin(pts[(i+n-1)%n])+'Q'+[x,y]+' '+coin(pts[(i+1)%n])
  }).join('')+'Z'
}
function dalles(x,y,X,Y,pas,op=1){
  let graine=97+x*5+y
  const tirage=()=>{graine=(Math.imul(graine,1664525)+1013904223)>>>0;return graine/4294967296}
  const centres=[],e=pas*.407
  for(let i=-1;i<=(Y-y)/e+1;i++)for(let j=-1;j<=(X-x)/pas+1;j++){
    centres.push([j+.42*(i%2)+.43*tirage(),i+.42*tirage()])
  }
  for(const [a,b] of centres){
    let cell=[[-1,-1],[1,-1],[1,1],[-1,1]]
    for(const [c,f] of centres){
      const u=c-a,t=f-b,l=u*u+t*t
      if(l>5||!l)continue
      cell=couper(cell,u,t,l*.5)
    }
    const pts=cell.map(([c,f])=>[x+(a+c*.982)*pas,y+(b+f*.97)*e])
    const pierre=arrondir(pts,4)
    const U=x+a*pas,V=y+b*e
    const base=tirage(),reflet=tirage()
    const couleur=base<.31?'c466d3':base<.62?'4c2980':'8352bb'
    forme(pierre,gradient(U-.3*pas,V-.6*e,U+.23*pas,V+.45*e,'662db500',couleur),op*(.115+.28*reflet))
    ligne(pierre,v(V-.5*e,V+.5*e,'150d4c','150d4c22','1f0a47'),1.45,.21*op)
  }
  patine(x,y,X,Y,39,.019)
}
function sol(){
  // Sous les deux boucles, la muraille porte les arches et les tourelles.
  const contour='M-10 478L580 404L670 371L1010 380L1114 431L1280 448L1520 377L1656 420L1641 494L1668 748L1688 960H-20Z'
  forme(contour,h(0,1672,'2c165d','25124e','2b1957','201145','28175b','271555','23124f'))
  masque(contour,()=>{
    for(let i=0,x=0;x<1675;x+=54,i++){
      const y=570+Math.sin(x*.006)*92
      forme([[x,y],[x+38,y],[x+24,960],[x-8,960]],v(y,941,...(i%2?['1b0e47','371b63']:['482171','1f1044'])),.53)
      ligne([[x,y],[x-8,962]],'170e3f',2,.38)
    }
    lumiere(265,937,389,192,'f13764',.58)
    lumiere(820,763,199,254,'190837',.68)
  })
  const val='M-3 463L712 381L939 387L1117 450L1301 449L1534 423L1608 481L1532 590L1439 732L1281 792L1110 777L916 681L849 574L721 677L652 773L498 785L211 688L-16 602Z'
  forme(val,h(0,1600,'683495','502e93','48297d','492a85','563599','43247b'))
  masque(val,()=>{
    dalles(0,395,1595,797,94,.76)
    lumiere(563,490,222,140,'20124a',.46)
    lumiere(1187,475,318,90,'1d0d44',.46)
    lumiere(865,660,207,218,'201046',.84)
  })
  paliers()
}
module.exports={sol,dalles,arrondir}
