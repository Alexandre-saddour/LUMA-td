// Les quatre portées occupent chacune une vraie ligne droite du tracé.
// Les piles sont verticales dans l'image, même sur une chaussée oblique.
const {createCanvas}=require('@napi-rs/canvas')
const {groupe,forme,ligne,v,h,flou,masque,tracer,Path2D}=require('../../commun/pinceaux.cjs')
const {aile}=require('./relief.cjs')
const {detroit,traversee,aile:rive}=require('./rives.cjs')
const {voute}=require('../../commun/viaduc.cjs')

function axe(points,projection){
  const proj=([x,y])=>[x,y/projection]
  let s='M'+proj(points[0][0])
  for(let i=1;i<points.length;i++){
    s+=' C'+proj(points[i-1][2])+' '+proj(points[i][1])+' '+proj(points[i][0])
  }
  return s
}

// Vérifier la chaussée entière, y compris les coudes voisins. Un axe peut
// être bien posé alors que le bord d'un virage mord sur le détroit.
function verifierPassage(plan,i,trace,pont){
  const {x,y,pente,largeur,rayon}=pont
  const est=x>960
  const vide=tracer(detroit)
  const [xmin,ymin,xmax,ymax]=vide.getBounds()
  const g=Math.floor(xmin),h=Math.floor(ymin)
  const w=Math.ceil(xmax)-g, hauteur=Math.ceil(ymax)-h
  const c=createCanvas(w,hauteur).getContext('2d')
  c.translate(-g,-h)
  c.clip(vide)
  if(est){ c.translate(1920,0); c.scale(-1,1) }
  c.scale(1,plan.projection)
  c.lineWidth=plan.diametre
  c.lineJoin=c.lineCap='round'
  c.stroke(new Path2D(trace))
  const {data}=c.getImageData(0,0,w,hauteur)
  let passage=false
  for(let k=0;k<data.length/4;k++){
    if(data[4*k+3]<125)continue
    passage=true
    const u=g+k%w+.5
    const px=est?1920-u:u, py=h+Math.floor(k/w)+.5
    // Tolérance d'un pixel sur la rive du tablier pour l'anticrénelage.
    if(Math.abs(px-x)>largeur/2 || Math.abs(py-y-(px-x)*pente)>rayon+1){
      throw Error(plan.voies[i].id+' • piste dans le vide hors du pont en '+[px,py])
    }
  }
  if(!passage)throw Error(plan.voies[i].id+' • aucun franchissement')
}

function relever(plan) {
  const traces=[], ponts=[]
  for(const [i,voie] of plan.voies.entries()){
    const points=voie.points
    traces.push(axe(points,plan.projection))
    // Retrouver la portée après ajout ou suppression d'un virage. Les deux
    // appuis doivent tomber sur le même segment rectiligne de la voie.
    const est=points[0][0][0]>960
    const candidats=[]
    for(let j=1;j<points.length;j++){
      const [xa,ya]=points[j-1][0], [xb,yb]=points[j][0]
      const pente=(yb-ya)/(xb-xa)
      if(!Number.isFinite(pente)||Math.abs(pente)>.63) continue
      if([points[j-1][2],points[j][1]].some(([px,py])=>Math.abs(py-ya-(px-xa)*pente)>.03))continue
      const u=est?1920-xa:xa, w=est?1920-xb:xb
      if(Math.max(u,w)<rive[0][0]||Math.min(u,w)>670)continue
      const coupe=traversee(u,ya,est?-pente:pente)
      if(!coupe)continue
      const {milieu,largeur}=coupe
      if((u-milieu)*(w-milieu)<0 && Math.min(Math.abs(u-milieu),Math.abs(w-milieu))>=largeur*.5){
        candidats.push({xa,ya,pente,milieu,largeur})
      }
    }
    if(candidats.length!==1)throw Error(voie.id+' • revoir les deux rives de la portée')
    const {xa,ya,pente,milieu,largeur}=candidats[0]
    const x=est?1920-milieu:milieu
    const y=ya+(x-xa)*pente
    const sy=Math.min(.39,largeur/211)
    const appui=y+sy*142
    const rayon=plan.diametre*.5*Math.hypot(plan.projection,pente)
    const pont={x,y,pente,largeur,appui,sy,rayon}
    verifierPassage(plan,i,traces[i],pont)
    ponts.push(pont)
  }
  return {traces,ponts}
}
// Le haut des piles tient sur les rives. Le pied et les voussoirs
// disparaissent derrière la roche selon la découpe des deux berges.
function soubassement({traces,ponts},plan){
  for(const {x,y,pente,largeur,appui,sy} of ponts){
    const est=x>960
    aile(est,()=>{
      const u=est?1920-x:x
      const penteLocale=est?-pente:pente
      const sx=largeur/204
      const contour=detroit.map(([px,py],i)=>{
        const marge=Math.max(0,Math.min(11,38-(py-y-(px-u)*penteLocale)))
        return [px+(i<rive.length?-marge:marge),py]
      })
      masque(contour,c=>{
        c.transform(sx,penteLocale*sx,0,sy,u,y)
        voute({x:0,y:0,appui:(appui-y)/sy})
      })
    })
  }
  // Les ombres sont portées par la piste. Elles s'éteignent avec elle.
  const diam=plan.diametre
  groupe(c=>{
    c.scale(1,plan.projection)
    for(const corrige of traces){
      groupe(ctx=>{
        ctx.translate(0,4)
        flou(3.35,()=>ligne(corrige,'0c0b35',diam+8,.81))
        ligne(corrige,'0f0b37',diam+4,.56)
      })
      ligne(corrige,'100a34',diam+4.8,.85)
      ligne(corrige,'e84061',diam+.94,.7)
    }
  })
}
function crenel(x,y,gros){
  groupe(c=>{
    c.translate(x,y)
    c.scale(.89,.84)
    if(gros){
      forme('M-9 -6H9V5L7 7H-7L-9 5Z',h(-9,9,'351c47','49458a','272561','16123b'))
      ligne('M-9 -4V5L-7 7H7L9 5V-4',h(-9,9,'ff856d','8668a0','e54956'),.78)
      ligne('M-8 -3H9','898ada',1)
      for(const dx of [-5.7,5.7])crenel(dx,-5,false)
    }else{
      forme('M-3.1 -3H3.1V2.1L2 2.8H-2L-3.1 2.1Z',v(-3,3,'6569b1','302e75','16183d'))
      forme('M-3.1 -2L-2 -3.4H2.6L3.2 -1.6H-2.7Z',v(-3.4,-1.7,'fff1d2','8393cd'))
      ligne('M2.8 -2V2','ff7c8e',.57)
    }
  })
}
function parapets({ponts}) {
  for(const {x,y,pente,largeur,rayon} of ponts){
    groupe(c=>{
      c.transform(1,pente,0,1,x,y)
      const r=largeur*.373
      for(const proche of [false,true]){
        const haut=proche?rayon+4.4:-rayon-2.5
        const base=haut+(proche?5:3)
        const mur=[[-r-7,haut-2],[r+7,haut-2],[r+7,base],[-r-7,base]]
        ligne([[-r-8,haut+1],[r+8,haut+1]],'120a33',8,.81)
        forme(mur,v(haut-2,base,'8c83c0','483e78','29285b','151639'))
        ligne([[-r-7,haut-2],[r+7,haut-2]],h(-r,r,'d38bb0','f59a9b','8796ea'),1.21,.95)
        const n=Math.max(1,Math.floor((r-12)/10))
        for(let i=-n;i<=n;i++)crenel(i*(r-5)/(n+1),haut-3,false)
        for(const sens of [-1,1])crenel(sens*r,haut-1,proche || y<580)
      }
    })
  }
}
module.exports={relever,soubassement,parapets}
