const {poser,forme,ligne,v,h,ovale,hasard,ruban,preparer}=require('./glace.cjs')
const {ciel}=require('./ciel.cjs')
function piste(p){
  ruban(p,[[3,5,'327ac5',.32],[1.5,2,'4ebcff'],[0,2,'ccfeff'],[0,-2,k=>v(80/k,380/k,'149dff','26adff','1ca2ff')]],(s,k,c)=>{
    const r=hasard(401)
    for(let i=0;i<1300;i++)ovale(r()*850,(85+r()*344)/k,.4+r()*.64,1.1,'d6feff',.4)
    c.setLineDash([.2,18])
    ligne(s,'dbffff',2.4,.51)
  })
  for(const [x,y,a] of p.fleches)poser(x,y,1,()=>ligne([[-2,-3.7],[2.5,0],[-2,3.7]],'fffef1',3.3),1,a*Math.PI/180)
}
preparer(__dirname,(id,p)=>{
  const dessin=require('./'+id+'.cjs')
  if(dessin.planche)return dessin.planche(p)
  return {...dessin,ciel:()=>ciel(dessin.ciel),piste:()=>piste(p),cadres:{avant:[0,303,855,178],piste:[0,76,855,355]}}
},{
  motifs:require('./derive.cjs').motifs,
  planete:s=>s.replace(/<circle cx="59\.3"[^>]+\/><circle cx="108"[^>]+\/><circle cx="57\.6"[^>]+\/><circle cx="106\.5"[^>]+\/>/,
    '<path d="M51 61Q60 73 66 58M100 48Q109 60 115 45" stroke="#00175c" stroke-width="4.3" stroke-linecap="round" fill="none"/>')
    .replace('#B4FAFF','#ffed92').replace('#E4F7FF','#fff1b1').replace('#B2B7FF','#ffbb4b')
})
