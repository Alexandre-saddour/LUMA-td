const {poser,forme,ligne,v,h,gradient,masque,patine,lumiere,Path2D}=require('./pinceaux.cjs')
// Les sommets de chaque pan pilotent aussi la lèvre du plateau. Les
// coordonnées du pied sont facultatives sur les marches de profondeur égale.
// [x, y, ton, x_pied, y_pied, courbure du segment vers le sommet suivant]
const tons=[
  ['39277d','251760','171044'],['291d69','1f1656','171043'],
  ['4a287c','2e1b60','29104c'],['372373','291f68','1a1150'],
  ['28185b','1d134e','180d3e'],['59236d','35195d','5a164c']
]
function grain(path,x,y,a,b,avant){
  const k=avant?.84:1
  forme(path,v(y,y+b,...(avant?['573796','4b338f','3c2b7f']:['473592','6347b0','533c9e','6849b6'])))
  let z=21+Math.floor(x*105+y)
  const r=()=>{z=(Math.imul(z,1664525)+1013904223)>>>0;return z/4294967296}
  for(let i=0;i<Math.floor(a*b/1430)+10;i++){
    const u=x+r()*a,t=y+r()*b,l=30+64*r(),m=l*(.17+.28*r())
    const col=['e686e1','253084','b08afb','120c59','342181'][i%5]
    forme([[u-l,t],[u-l*.71,t-m*.5],[u+l*.14,t-m],[u+l,t-m*.25],[u+.67*l,t+.4*m],[u-l*.14,t+m]],
      gradient(u-l,t+m,u+l,t-m,col+'00',col,col+'30'),(.047+.097*r())*k)
  }
  patine(x,y,x+a,y+b,39,.047)
}
function plateau(points,dos,profondeur,options={}){
  const {avant=false,dx=0,recul=62,ombre=0,rose='',feu='',eclat=null,detail=null}=options
  const pied=points.map(([x,y,,u=x+dx,t=y+profondeur])=>[u,t])
  const p=points.map(([x,y])=>[x,y])
  const X=Math.min(...p.map(a=>a[0])), Y=Math.min(...p.map(a=>a[1]))-recul
  const w=Math.max(...p.map(a=>a[0]))-X,b=Math.max(...p.map(a=>a[1]))-Y
  const axe=points.slice(1).map(([x,y],i)=>{
    const [u,t,,,,arc]=points[i]
    return arc?`Q${(x+u)/2} ${(y+t)/2+arc} ${x} ${y}`:'L'+x+' '+y
  })
  const crete='M'+p[0].join(' ')+axe.join('')
  const face=crete+'L'+pied.slice().reverse().map(a=>a.join(' ')).join('L')+'Z'
  const table=new Path2D(crete+dos+'Z')
  if(ombre){
    poser(0,3,1,()=>forme(face,'100938',ombre))
    ligne(pied,'16104c',3,ombre*.75)
  }
  forme(face,'231653')
  for(let i=0;i<axe.length;i++){
    const [x,y,k]=points[i],[u,t]=pied[i],[a,d]=pied[i+1]
    const pan='M'+x+' '+y+axe[i]+'L'+a+' '+d+'L'+u+' '+t+'Z'
    const [clair,milieu,noir]=tons[k]
    forme(pan,v(y-.1,Math.max(y+1,(t+d)/2),clair,[.41,milieu],noir))
    masque(pan,()=>{
      forme(pan,gradient(x,y,a,y+(x===a?1:0),'7855b31f','26155106','0d08342a'))
      if(k===5)forme(pan,h(x,a,'ff357c44','ff678400'))
    })
  }
  if(avant)forme(face,'180537',.25)
  masque(table,()=>{
    grain(table,X,Y,w,b,avant)
    if(eclat)lumiere(...eclat,'ed69e9',.49)
    if(detail)detail()
  })
  ligne(crete,'9f65cc',1.25,avant?.21:.35)
  if(rose){
    masque(face,()=>ligne(rose,'ff477f',9,.24))
    ligne(rose,gradient(X,Y,X+w,Y+b,'fd839f','f94790','f76194'),2.1,.84)
    masque(table,()=>ligne(rose,'ff63a4',6.4,.36))
  }
  if(feu){
    ligne(feu,v(Y-10,Y+b,'ffe38e','ff8f7f','fd437c'),2.55)
    masque(table,()=>ligne(feu,'ff4c89',8.5,.37))
  }
}
function veine(x,y,k=1,dir=1){
  poser(x,y,k*dir,()=>{
    lumiere(0,0,50,12,'fd295b',.5)
    forme('M-28 -7Q-11 -5 0 -3L57 -10L13 -1L0 3Z',h(-27,51,'fc258035','ff7f62','fa367b90'))
    forme('M-19 -5L-5 -3L28 -5L4 2Q2 4 -1 58L-2 4Q-4 -1 -19 -5Z',v(-5,58,'ff576b','fc305c','eb246100'))
    forme('M-11 -3L17 -4Q2 -1 1 4L-1 35L-2 4Q-3 0 -11 -3Z',v(-4,35,'ff9832','ff7942','fe397300'))
    lumiere(0,6,9,24,'fc2f55',.28)
  },k)
}
module.exports={plateau,veine}
