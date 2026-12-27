// Une coupe passe par la crête et le pied de la paroi. La profondeur
// du replat est indépendante de la hauteur visible de la roche.
// Colonnes : x, y au bord, profondeur, hauteur, inclinaison facultative.
const {forme,ligne,v,h,gradient,masque,lumiere}=require('../../labo_trois_lunes/dessin/nacre.cjs')
function ligneDouce(pts,debut='M'){
  let s=debut+pts[0].join(' ')
  for(let i=1;i<pts.length;i++){
    const [x,y]=pts[i-1],[u,w]=pts[i]
    const [a,b]=pts[i-2]||[x,y], [c,d]=pts[i+1]||[u,w]
    s+='C'+[x+(u-a)*.16,y+(w-b)*.16,u-(c-x)*.16,w-(d-y)*.16,u,w].join(' ')
  }
  return s
}
function bande(dos,face){
  return ligneDouce(dos)+ligneDouce([...face].reverse(),'L')+'Z'
}
const nacre=['93e5ff','e9abf7','ffebc1','e9adff','7ae7ff','c5b6ff','ff9cdf','ffcaac','aaafff','83f1ff']
function terrasse(points,graine,proche=false){
  const front=points.map(([x,y])=>[x,y])
  const fond=points.map(([x,y,r])=>[x,y-r])
  const pied=points.map(([x,y,,a,dx=0])=>[x+dx,y+a])
  const limite=points.map(([,y,r,a])=>[y-r,y+a])
  const x0=front[0][0],x1=front.at(-1)[0]
  const min=Math.min(...limite.map(p=>p[0])),max=Math.max(...limite.map(p=>p[1]))
  const y0=Math.min(...front.map(p=>p[1])),y1=Math.max(...front.map(p=>p[1]))
  let n=graine*731
  const rnd=()=>{n=(Math.imul(n,1664525)+1013904223)>>>0;return n/4294967296}
  const rebord=points.map(([x,y,r])=>[x,y-Math.min(r*(.43+.4*rnd()),4+22*rnd())])
  const mur=bande(front,pied),plat=bande(fond,front)
  const depart=x0-130*rnd()
  const couleurs=Array.from({length:Math.max(4,Math.round((x1-x0)/88))},(_,j)=>nacre[(graine+3*j)%nacre.length])
  const reflet=h(depart,x1,...couleurs)
  const ombre=pied.map(([x,y],i)=>[x+points[i][3]*.27,y+Math.min(points[i][3]*.36,20)])
  forme(bande(pied,ombre),'252985',.3)
  forme(mur,gradient(x0,y0,x0+100,max,...(proche?['7176ed','434fc9','142277']:['626ad3','3d51c2','27369f'])))
  masque(mur,()=>{
    // La lumière suit les changements de direction de la lèvre, puis
    // se perd sur les grandes faces inclinées.
    let x=x0-90
    while(x<x1+160){
      const large=35+84*rnd(),dx=rnd()*150-80
      const t=rnd(),col=t<.18?'f2a5fb':t<.55?'999dff':t<.8?'273894':'151d7d'
      const l=.12+rnd()*.41
      const z=x+large
      forme('M'+x+' '+(y0-60)+'L'+z+' '+(y0-60)+'Q'+[z+dx*.75,(y0+max)*.5,z+dx,max+85].join(' ')+'L'+(x+dx-large*.3)+' '+(max+95)+'Z',gradient(x,y0,z+dx*.3,max,col,col+'30'),l)
      x+=large*.88
    }
    for(let i=1;i<front.length;i++){
      const [a,b]=front[i-1],[x,y]=front[i],[u,t]=pied[i],[q,w]=pied[i-1]
      const e=Math.min(.39,Math.abs(b-y)*.009+.05), c=b>y?'ffadf4':'15237f'
      forme([[a-4,b-20],[x+5,y-20],[(a+u)*.5,t+20],[q-11,w+28]],gradient(a,b,x,t,c,c+'66'),e)
      if(y<b-3)lumiere(a,b,78,67,'ff9adb',.37)
    }
    forme(bande(front,front.map(([x,y])=>[x,y+11])),v(y0,y1+12,'eab3f3','8cadff'),.13)
    for(const [x,y] of pied)lumiere(x,y+14,171,50,'101462',.27)
  })
  forme(plat,gradient(x0,min,x0+45,y1,...(proche?['4254bd','7488ec','9b99f5']:['354eb1','607ad7','94a1f2'])))
  masque(plat,()=>{
    for(let i=1;i<points.length;i++){
      const [x,y,p]=points[i]
      const col=['5cf6e9','fe93e5','fff2bf','6479eb','66bfff'][(graine+i)%5]
      lumiere(x-24,y-6,106+70*rnd(),Math.max(13,p*.7),col,.29+.39*rnd())
    }
    forme(bande(rebord,front),reflet,.72)
    ligne(ligneDouce(front),reflet,4.2,.89)
    ligne(ligneDouce(fond),'b7ddff',2.2,.51)
  })
}
module.exports={terrasse,ligneDouce,bande}
