const {groupe,forme,ligne,h,v,ovale,lumiere}=require('./pinceaux.cjs')

// Arc à pas constant. La tangente de chaque segment oriente le maillon.
// Les maillons minces passent à travers les maillons vus de face.
function maillons([a,b,bas],pas=19){
  const [x,y]=a,[X,Y]=b
  if(![x,X,y,Y,bas,pas].every(Number.isFinite)||pas<=0||X<=x||bas<=Math.max(y,Y)) throw Error('Vérifier la portée et la flèche de la chaîne')
  const arc=t=>[x+(X-x)*t,y+(Y-y)*t+4*(bas-(y+Y)/2)*t*(1-t)]
  const longueurs=[0]
  for(let i=1;i<=200;i++){
    const p=arc(i/200),q=arc((i-1)/200)
    longueurs[i]=longueurs[i-1]+Math.hypot(p[0]-q[0],p[1]-q[1])
  }
  const total=longueurs.at(-1),n=Math.max(3,2*Math.round((total/pas-1)/2)+1)
  const points=[a]
  for(let i=1;i<n;i++){
    const d=i*total/n, j=longueurs.findIndex(u=>u>=d)
    points.push(arc((j-1+(d-longueurs[j-1])/(longueurs[j]-longueurs[j-1]))/200))
  }
  points.push(b)
  return points.slice(1).map(([X,Y],i)=>{
    const [x,y]=points[i]
    return {x:(x+X)/2,y:(y+Y)/2,angle:Math.atan2(Y-y,X-x),pas:Math.hypot(Y-y,X-x)}
  })
}
function ancrage([x,y],sens){
  groupe(c=>{
    c.translate(x,y); c.scale(sens,1); c.rotate(.39)
    lumiere(-2,2,34,41,'10082e',.87,.4)
    for(const [u,w,k,t] of [
      [-7,20,27,'121133'],[-6,19,26,h(-25,12,'191741','514582','251546')],
      [0,18,26,v(-27,24,'ffa18e','504075','33255d','fa3644')],
      [0,17,24.7,h(-17,16,'231947','513670','231439')],
      [3,14,20,v(-20,17,'171035','4e1b45','e53549')],
      [4,12,17,v(-17,17,'ffba78','611335','e13238')],[4,10,15,'190d2c']
    ]) ovale(u,0,w,k,t)
    ligne('M-16 -13Q-9 -28 3 -25Q12 -23 15 -14','ffb39a',1.45)
    lumiere(10,4,19,22,'ff4530',.38)
    ovale(4,2,7,10,'140b29')
  })
}
function maillon({x,y,angle,pas},face){
  groupe(c=>{
    c.translate(x,y);c.rotate(angle);c.scale(pas/19,1)
    if(face){
      const o='M-6 -8H6C17 -8 17 8 6 8H-6C-17 8 -17 -8 -6 -8Z'
      ligne(o,'090927',9)
      ligne(o,v(-11,11,'fff5bd','a65065','44204d','821436','ff2d45'),6.45)
      ligne(o,v(-8,8,'6b395b','200e36','400d35'),3.15)
      ligne('M-12 -6Q-10 -10 -4 -10L6 -10Q12 -10 14 -5','fff3ce',1.63,.93)
      ligne('M-11 5Q-10 7 -5 7H6','d33950',1.3,.91)
      ligne('M0 10Q12 11 15 5','ff303b',1.9)
    }else{
      ligne([[-14,0],[14,0]],'0d092b',11)
      ligne([[-13.3,0],[13.3,0]],v(-4.4,4.4,'ffead4','c896a4','564270','361337','d42141'),8.1)
      ligne([[-9,-3.3],[6,-3.3]],h(-10,6,'e0868700','ffe4bb','ffb19b'),1.64,.96)
      ligne([[-11,1],[12,1]],h(-10,10,'0c0b27','49214b','120e29'),2.1)
    }
  })
}
function chaine(corde){
  const pieces=maillons(corde)
  ancrage(corde[0],1); ancrage(corde[1],-1)
  pieces.forEach((p,i)=>{if(i%2)maillon(p,true)})
  pieces.forEach((p,i)=>{if(!(i%2))maillon(p,false)})
}
module.exports={chaine,maillons}
