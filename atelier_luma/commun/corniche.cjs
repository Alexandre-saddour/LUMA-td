const {groupe,masque,forme,ligne,flou,gradient,lumiere} = require('./pinceaux.cjs')

// Profil d'une corniche en trois quarts. Chaque pan décrit deux courbes
// indépendantes, une en haut et une au contact du sol. Une paire désigne
// un point, deux une quadratique, trois une cubique (commandes L, Q et C).
const extremite = points => points.slice(-2)
function segment(points) {
  const cmd = {2:'L',4:'Q',6:'C'}[points.length]
  if(!cmd) throw Error('Segment de corniche incomplet')
  return cmd+points.join(' ')
}
function retour(depart,points) {
  const courbe = points.slice(0,-2)
  if(courbe.length===4) courbe.push(...courbe.splice(0,2))
  return segment([...courbe,...depart])
}
function chemin(points) {
  return 'M'+points[0].join(' ')+points.slice(1).map(segment).join('')
}
function bande(haut,bas) {
  let s=chemin(haut)+'L'+extremite(bas.at(-1)).join(' ')
  for(let i=bas.length-1;i>0;i--) s+=retour(extremite(bas[i-1]),bas[i])
  return s+'Z'
}

// L'ombre au pied est continue, y compris au fond d'une encoche.
// L'ombre portée plus large se dissipe aux points de rencontre avec le sol.
function ombrer(bas,force) {
  const p=chemin(bas),a=bas[0],b=extremite(bas.at(-1))
  const encre=gradient(...a,...b,'0b184900',[.12,'091340'],[.84,'0b1646'],'0b164600')
  groupe(c=>{
    c.translate(-1.4,2.1)
    flou(2.8,()=>ligne(p,encre,7.8,.51*force))
    c.translate(.95,-1.4)
    flou(.85,()=>ligne(p,encre,3.7,.74*force))
    ligne(p,encre,1.3,.51*force)
  })
}

// Quatre valeurs pour une même roche, selon son exposition. Les reflets
// chauds et froids sont localisés le long des arêtes exposées.
const basalte={
  rentrant:['141f55','0d1649'],
  face:['24336f','1b265b'],
  biais:['344486','24316b'],
  pointe:['445398','2b3b78']
}
function corniche({haut,bas,pans,arriere,peindre,ombre=1,matiere=basalte}){
  if(haut.length!==bas.length || haut.length!==pans.length+1)
    throw Error('Il faut un pied et une teinte par pan de corniche')
  const crete=chemin(haut),mur=bande(haut,bas),dessus=crete+arriere+'Z'
  ombrer(bas,ombre)
  forme(mur,matiere.face[1])
  const aretes=[]
  for(let i=0;i<pans.length;i++){
    const [ton,reflet=0]=pans[i]
    const a=extremite(haut[i]),b=extremite(haut[i+1])
    const c=extremite(bas[i]),d=extremite(bas[i+1])
    const flanc=bande([a,haut[i+1]],[c,bas[i+1]])
    const pente=gradient((a[0]+b[0])/2,(a[1]+b[1])/2,(c[0]+d[0])/2,(c[1]+d[1])/2,...matiere[ton])
    forme(flanc,pente)
    masque(flanc,()=>{
      forme(flanc,gradient(...a,...b,'6a7cd532','43579600','090f3b4c'))
      if(reflet>0) lumiere(...a,12,8,'db4c69',.27*reflet)
    })
    if(i>0) ligne([a,c],gradient(...a,...c,'0f144835','0c144aab','060f3660'),.9,.65)
    const bord=chemin([a,haut[i+1]])
    if(reflet!==0) aretes.push({a,b,bord,reflet})
  }
  masque(mur,()=>{
    flou(1.5,()=>ligne(chemin(bas),'0b1240',3.1,.45))
  })
  masque(dessus,()=>peindre(dessus))
  masque(dessus,()=>{
    flou(3.7,()=>ligne(crete,'8795f4',8.4,.18))
  })
  for(const {a,b,bord,reflet} of aretes) {
    const tons=reflet<0 ? ['788dda22','95aaed','6877c65a'] : ['f09eae','df87ae','9e82c438']
    const eclat=gradient(...a,...b,...tons)
    ligne(bord,eclat,2.2,Math.abs(reflet)*.25)
    ligne(bord,eclat,1.04,Math.abs(reflet)*.91)
  }
}
module.exports={corniche}
