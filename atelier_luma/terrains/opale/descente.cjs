// La pente resserre le ruban et assombrit sa tranche. Sa surface reste
// pêche jusque dans l'ombre pour détacher toute la voie des parois bleues.
const {poser,forme,ligne,ovale,gradient}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function echantillons(plan){
  const voie=plan.voies[0], e=plan.projection, points=[]
  let distance=0
  for(let i=1;i<voie.length;i++){
    const [x,y,,,u,v]=voie[i-1],[X,Y,a,b]=voie[i]
    for(let n=i===1?0:1;n<=220;n++){
      const t=n/220,s=1-t
      const p=s*s*s*x+3*s*t*(s*u+t*a)+t*t*t*X
      const q=(s*s*s*y+3*s*t*(s*v+t*b)+t*t*t*Y)/e
      const dx=s*s*(u-x)+2*s*t*(a-u)+t*t*(X-a)
      const dy=(s*s*(v-y)+2*s*t*(b-v)+t*t*(Y-b))/e
      const l=Math.hypot(dx,dy)
      const prec=points.at(-1)
      if(prec)distance+=Math.hypot(p-prec.x,q-prec.y)
      points.push({x:p,y:q,nx:-dy/l,ny:dx/l,d:distance})
    }
  }
  for(const p of points){
    p.t=p.d/distance
    p.r=plan.largeur*.5+4.8-5.3*p.t*p.t*(3-2*p.t)
  }
  return points
}
function bord(pts,cote,dy){
  return pts.map(p=>[p.x+p.nx*p.r*cote,p.y+p.ny*p.r*cote+dy])
}
// Dégradés dans le sens du trajet. Les raccords sont perpendiculaires
// à la tangente et ne coupent pas la spire voisine.
function ruban(pts,k,dy,tons){
  const l=pts.at(-1).d
  let i=0
  for(let n=1;n<tons.length;n++){
    let j=i
    while(j<pts.length-1&&pts[j].d<n*l/(tons.length-1))j++
    const segment=pts.slice(Math.max(0,i-1),j+1)
    const p=pts[i],q=pts[j]
    const g=gradient(p.x,p.y,q.x,q.y,tons[n-1],tons[n])
    forme([...bord(segment,-k,dy),...bord(segment,k,dy).reverse()],g)
    i=j
  }
  for(const p of [pts[0],pts.at(-1)])
    ovale(p.x,p.y+dy,p.r*k,p.r*k,p.d?tons.at(-1):tons[0])
}
function reperes(pts){
  // Motif de nacre/chemin_01.svg avant projection : trois traits arrondis
  // entre deux chevrons. Le premier trait part à la sortie du portail.
  const echelle=1.02, pas=48*echelle
  let j=1
  for(let i=0,d=87;d<pts.at(-1).d-76;i++,d+=pas){
    while(pts[j].d<d)j++
    const a=pts[j-1], b=pts[j], t=(d-a.d)/(b.d-a.d)
    const x=a.x+(b.x-a.x)*t, y=a.y+(b.y-a.y)*t
    const angle=Math.atan2(b.y-a.y,b.x-a.x)
    const fleche=i%4===1, k=echelle*(fleche ? .8845 : 1)
    poser(x,y,k,()=>{
      if(fleche){
        ligne([[-4,-9],[5,1],[-4,11]],'b44e4c',8.4,.25)
        ligne([[-5,-10],[5,0],[-5,10]],'c95750',6.9)
      }else{
        ligne([[-6.5,0],[6.5,0]],'d87255',5,.45)
      }
    },k,angle)
  }
}

function descente(plan){
  const pts=echantillons(plan)
  poser(0,0,1,()=>{
    // Une ligne d'ombre ininterrompue sépare la route des reflets nacrés.
    ruban(pts,1.19,9,['24134960','09135291'])
    ruban(pts,1.1,7.5,['4e346e','663663','54246b','302661','191955'])
    ruban(pts,1.1,0,['543268','573169','302068','161854'])
    ruban(pts,1,5.5,['e88b79','ed8073','c46179','a4557b','7b4976'])
    ruban(pts,1,0,['fff9da','fff7df','fff8da','fff1d2','fff0dd','fff5e3'])
    ruban(pts,.84,0,['ffe2ad','ffe8bf','ffe6ba','ffe2b4','ffdaac','ffcca2','ffc5a4','ffc3a5','ffceaa','ffdcb0'])
    // Reflet froid des deux parois sur le bord amont de la descente.
    const ombre=pts.filter(p=>p.t>.56&&p.t<.89)
    const arrete=ombre.map(p=>{
      const facteur=Math.sin(Math.PI*(p.t-.56)/.33)
      const rayon=p.r*(1-.5*facteur*facteur)
      return [p.x-p.nx*rayon,p.y-p.ny*rayon]
    })
    forme([...bord(ombre,-1,0),...arrete.reverse()],'713276',.115)
    // Une fine lumière sur le côté extérieur relève les virages.
    ligne(bord(pts,-.8,0),'fff7e2',1.8,.46)
    reperes(pts)
  },plan.projection)
}
module.exports=descente
