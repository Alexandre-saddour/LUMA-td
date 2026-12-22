const {groupe,masque,forme,ligne,h,v,gradient,lumiere,patine,Path2D}=require('./pinceaux.cjs')
// Une arête est définie par son départ sur la table et sa pointe dans le
// vide. Chaque facette a une orientation et une exposition au contre-jour.
const tons=[
  ['212159','0d113b','151443'], ['292963','161b53','242160'],
  ['363576','242662','282567'], ['45428b','2d3079','40377c'],
  ['272767','151955','121345'], ['171541','0e0e35','130e31']
]
const point=(p,q,t)=>[p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t]
function prisme(aretes,retour,peindre,{feu=1,grain=.09}={}){
  if(aretes.length<3||aretes.slice(0,-1).some(a=>!tons[a[4]]))
    throw Error('Profil de basalte incomplet')
  const haut=aretes.map(([x,y])=>[x,y]),bas=aretes.map(([,,x,y])=>[x,y])
  const paroi=[...haut,...bas.slice().reverse()]
  const dessus=new Path2D('M'+haut.map(p=>p.join(' ')).join('L')+retour+'Z')
  const min=Math.min(...haut.map(p=>p[1])),max=Math.max(...bas.map(p=>p[1]))
  forme(paroi,v(min,max,'231d56','15164e','24153f'))
  for(let i=0;i<haut.length-1;i++){
    const a=haut[i],b=haut[i+1],u=bas[i],w=bas[i+1], [,,,,ton,braise=0]=aretes[i]
    const hautMilieu=point(a,b,.5),pied=point(u,w,.5)
    const s=[a,b,w,u],l=braise*feu
    const [ombre,ventre,pointe]=tons[ton]
    forme(s,gradient(...hautMilieu,...pied,ombre,[.46,ventre],[.77,pointe],l>.45?'341458':pointe))
    masque(s,()=>{
      forme(s,gradient(...a,...b,'07082880','17164900','6054b646'),.96)
      forme(s,'210f9d',.13)
      const ar=point(i%2?a:b,i%2?u:w,.35+(i%4)*.11)
      forme([a,b,ar,i%2?w:u],v(a[1],pied[1],'20275e00','0a0c3f'),.43)
      if(l>0){
        const reflet=gradient(...hautMilieu,...pied,'f6174000',[.77,'eb143a00'],[.93,'c81446'],'ff4624')
        forme(s,reflet,l*.57)
        const rayon=gradient(...u,...w,'ff3538','ff163a','ff6b22')
        const bord=[point(u,a,.055*l),point(u,w,.38),point(w,b,.13*l),w,u]
        forme(bord,rayon,l*.88)
        ligne([u,w],'ff3636',1.8,l)
        lumiere(...w,25,30,'ff3b32',l*.41)
      }
    })
    ligne([a,u],gradient(...a,...u,'0a0825','100e38','1a104300'),1,.55)
  }
  masque(paroi,()=>ligne(haut,'0c0a32',7,.29))
  masque(dessus,()=>{
    peindre(dessus)
    if(grain) patine(haut[0][0],min-110,haut.at(-1)[0],Math.max(...haut.map(p=>p[1])),48,grain)
  })
  for(let i=0;i<haut.length-1;i++){
    const a=haut[i],b=haut[i+1],e=aretes[i][5]||0
    const t=e>.5&&feu>.3?'f23b66':i%3===2?'dc709b':'7784cb'
    ligne([a,b],gradient(...a,...b,t+'00',t,t+'45'),1.24,.5+.36*e)
  }
}
// Petit sommet indépendant sous un socle. Le point (0, 0) est son ancrage.
// L'ombre du socle est apportée par Godot, la roche reste entière sans lui.
function satellite(modele){
  const z=modele===1?10:0
  prisme([[-43,-1,-38,15,2],[-38,11,-26,32,1],[-28,17,-22,27,3],
    [-17,20,-11,42+z,2],[-10,23,-7,40,1],[1,24,1,51+z,2],[13,22,10,38+z,0],
    [23,20,20,35,3],[35,14,24,38,1],[42,4,36,19,3],[40,-4,40,7]],
    'L27 -12 12 -15 -15 -14 -31 -10',s=>{
      forme(s,v(-17,25,'423e8b','51448e','605196'))
      forme('M-42 0L-24 0 0 17 25 14 35 21 3 26 -39 13Z','7164a7',.49)
      ligne('M-39 9L-34 12 -27 13M-10 22L2 24 11 22M26 18L36 12','bd92bd',1.6,.65)
    },{feu:0,grain:.11})
}
// Éclats autour des grandes îles.
function eclat(x,y,k,rotation=0){
  groupe(c=>{
    c.translate(x,y); c.rotate(rotation); c.scale(k,k)
    prisme([[-26,-9,-18,11,2,.56],[-12,-5,-11,18,1,.43],[4,-3,4,23,2,1],
      [19,-6,16,13,1,.87],[26,-10,24,5]],'L9 -16 -12 -15',s=>{
      forme(s,h(-25,22,'514d99','38418b','e34269'))
      forme('M-14 -14L8 -16 0 -11 -15 -6 -27 -8Z','5656a9')
      ligne('M-26 -9L-12 -5 5 -4 19 -6 25 -10','f65967',1.2)
    })
    ligne('M-8 -5L-1 -1 4 5 5 21M4 5L13 -4 24 -7','ff5136',1.35)
    lumiere(4,4,9,13,'ff4121',.58)
    ligne('M1 1L4 5 11 -3','ffe486',1)
  })
}
module.exports={prisme,satellite,eclat}
