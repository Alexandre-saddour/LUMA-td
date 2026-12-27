const d=require('../../dessin.cjs')
const {poser,masque,ovale,forme,ligne,v,h,lumiere,hasard,serie,gradient,patine}=d
const {feuilles}=require('../../../commun/details.cjs')
const {chaine}=require('../../../commun/chaine.cjs')
function rouge(x,y,w=20){
  lumiere(x,y+5,w*.98,w*1.42,'ff3642',.69)
  forme([[x-13,y],[x,y-1],[x+13,y],[x+2,y+2],[x,y+w*.42],[x-2,y+w*.46],[x-4,y+w],[x-4.1,y+w*.43],[x-1,y+w*.39],[x-1.6,y+3]],v(y-2,y+w,'ffe45a','ff6136','ff3b5f00'))
}
function lame(x,y,b,w){
  poser(x,y,w/16,()=>{
    lumiere(0,39,52,68,'ff4012',.83)
    forme('M-29 -2Q-8 -4 -9 14L-9 60Q-7 51 9 58V11Q9 1 4 -2',h(-9,9,'ffb219','ff6013','ffcd14','fb5508'))
    for(let i=0;i<4;i++){
      const u=4*i-7
      ligne(`M${u-17} -2Q${u} -1 ${u} 8V56`,'fff471',1.14,.86)
    }
    lumiere(0,57,38,19,'ffcc19',.77)
  },(b-y)/57)
}
// Ordre horaire. Une entrée peut préciser le pied x, y du pan et
// le rayon d'une veine. Les retours arrière disparaissent sous la table.
function table(points,profondeur=90,fuite=-17,teintes=['634599','382977','503583'],grain=1){
  const r=hasard(points[0][0]*91+points[0][1])
  const p=points.map(([x,y,a,b,feu])=>[x,y,a??x+fuite+r()*10,b??y+profondeur*(.9+r()*.21),feu])
  const x=Math.min(...p.map(a=>a[0])),X=Math.max(...p.map(a=>a[0]))
  const y=Math.min(...p.map(a=>a[1])),Y=Math.max(...p.map(a=>a[1]))
  const contour=p.map(([x,y])=>[x,y]),pied=p.map(([, ,a,b])=>[a,b])
  forme(pied,'110f37')
  for(let i=0;i<p.length;i++){
    const [u,z,a,b]=p[i],[U,Z,A,B]=p[(i+1)%p.length]
    const s=[[u,z],[U,Z],[A,B],[a,b]]
    const l=gradient(u,z,a,b,...(i%3?['30215c','201544','121033']:['51317b','2b1d59','1e1346']))
    forme(s,l);ligne(s,l,.56)
    masque(s,()=>{
      forme([[u,z],[U,Z],[A,B],[a,b]],gradient(u,z,U,Z,'100c4100','ba4b990a','140e465f'))
      if(Math.abs(U-u)>67)for(let j=1;j<=3;j++){
        const f=.23*j
        forme([[u+(U-u)*f,z+(Z-z)*f],[U,Z],[A,B],[a+(A-a)*f,b+(B-b)*f]],j===2?'08041e':'a44b99',.145)
      }
      ligne([[u,z],[a,b]],v(z,b,'d35092','421760','1b0c39'),2,.46)
      if(profondeur>60)lumiere(a,b,67,61,'e72454',.24)
    })
  }
  forme(contour,v(y,Y,...teintes))
  masque(contour,()=>{
    for(let i=0;i<=(X-x)/18;i++){
      const a=x+r()*(X-x),b=y+r()*(Y-y)
      forme([[a-64,b+11],[a,b-11],[a+62,b-8],[a+106,b+13],[a+8,b+3]],i%2?'c273a3':'180c45',.10)
    }
    patine(x,y,X,Y,35,.055*grain)
    lumiere((x+X)/2,Y+23,(X-x)*.64,55,'ff457f',.19)
  })
  for(let i=0;i<p.length;i++){
    const [u,z,,,f]=p[i],[U,Z]=p[(i+1)%p.length]
    if(u>U)ligne([[u,z],[U,Z]],h(u,U,'945baa11','ec7aab','b274da11'),1.05,.74)
    if(f)rouge(u,z,f)
  }
}
function colonne(x,y,w,b,l=0,feu=0){
  const k=w*.51,z=Math.min(8,w/7)
  const p=[[-k,0],[-k*.25,-z],[k*.89,-z*.72],[k,z*.46],[k*.21,z],[-k*.87,z*.64]]
  table(p.map(([a,c],i)=>[x+a,y+c,x+l+a*.81,b+c,i===4?feu:0]),b-y,l)
}
function griffe(x,y,k=1){
  poser(x,y,k,()=>{
    const s='M-39 6Q-10 -98 119 -96Q34 -60 49 9L40 19Z'
    forme(s,h(-35,58,'30195c','160c36','412665'))
    masque(s,()=>{
      forme('M-42 -9Q66 -109 147 -97L81 -112L-35 -82Z',v(-94,-6,'ae488b','47267b'))
      forme('M12 32Q8 -40 110 -94L51 -78L-8 -12Z','080922',.58)
      forme('M32 13Q36 -72 120 -98L88 -40L53 5Z',h(21,102,'ff5473','7d275e','372562'))
    })
    ligne('M-37 0Q-10 -98 119 -96Q34 -60 49 9',v(-97,7,'ffc688','ff6689','ff577900'),1.36)
  })
}
function plante(x,y,k=1,sens=1){
  poser(x,y,sens*k,()=>{
    lumiere(0,0,42,6,'100826',.9,.45)
    forme("M-26 3Q-14 -14 11 -19Q32 -17 34 1Q0 -4 -26 3",v(-18,1,"941037","250d35"))
    for(let i=-3;i<=3;i++)poser(0,0,i<0?-1:1,()=>{
      forme('M0 0Q-19 -37 20 -48Q4 -35 0 0',v(-48,0,'ff404d','c60842','620d36','230829'))
      ligne('M0 0Q-19 -37 20 -48','ff8050',.7,.45)
    },.96-.09*Math.abs(i)+.11*Math.cos(4*i),.405*i)
  })
}
function crochet(x,y,k,ampoule=true){
  poser(x,y,k,()=>{
    forme('M-87 45Q-94 -24 -54 -36Q-12 -52 3 -13L0 -6Q-33 -42 -53 -11L-63 56Z',v(-42,26,'a11655','3a103c','180627'))
    ligne('M-85 0Q-61 -68 -1 -19','ff6762',1.62)
    for(let i=0;i<3;i++)forme([[-26-i*21,-34+i*6],[-37-i*19,-51+i*7],[-42-i*17,-32+i*5]],'d71a4b')
    if(ampoule){
      lumiere(0,0,32,28,'ff7723',.52)
      for(let u of [-7,6,0])ovale(u,u?0:3,6,9,v(-9,11,'fa5e08','ffe32c'))
    }
  })
}
module.exports={...d,chaine,feuilles,rouge,lame,table,colonne,griffe,plante,crochet}
