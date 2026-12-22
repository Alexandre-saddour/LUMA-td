// Une seule coupe du détroit, du fond de scène au premier plan. La même
// géométrie découpe le sol, détermine les portées et masque le bas des piles.
const {forme,ligne,gradient,v,lumiere,masque}=require('../../commun/pinceaux.cjs')
const {fil}=require('./relief.cjs')

const aile=[
  [452,251],[475,266],[480,289],[497,306],[506,325],[504,346],[515,362],
  [513,382],[530,407],[535,422],[537,439],[530,456],[536,472],[531,486],
  [549,507],[575,509],[583,527],[578,541],[606,558],[625,575],[632,594],
  [627,611],[600,620],[589,637],[583,659],[592,673],[588,690],[593,709],
  [584,735],[566,747],[560,770],[567,782],[558,795],[544,801],[538,816],[517,820]
]
const centre=[
  [587,265],[561,276],[551,298],[534,310],[529,334],[543,351],[543,377],
  [553,398],[566,411],[558,434],[557,453],[577,467],[579,484],[591,499],
  [590,518],[610,531],[621,544],[633,562],[636,578],[640,594],[649,606],
  [646,622],[636,642],[631,667],[636,685],[633,700],[626,718],[623,747],
  [609,759],[606,779],[621,791],[627,805],[652,810],[660,821],[674,827]
]
const inverse=points=>points.map(([x,y])=>[1920-x,y])
const retour=points=>'L'+points.map(p=>p.join(' ')).join('L')
const detroit=[...aile,...centre.toReversed()]

// L'épaisseur visible dans la fente reste minime sur les parois fuyantes.
// Les décrochements tournés vers le joueur laissent voir le basalte.
function flanc(bord,sens){
  const pied=bord.map(([x,y],i)=>[x+sens*(i%3===0?6:4),y+23+(i%4)*3])
  forme([...bord,...pied.toReversed()],'111039')
  for(let i=1;i<bord.length;i++){
    const a=bord[i-1],b=bord[i],u=pied[i-1],w=pied[i]
    if(sens*(b[0]-a[0])>7)continue
    const teinte=['352c71','2b245b','3c3476','242158'][i%4]
    const pan=[a,b,w,u]
    forme(pan,v(a[1],w[1],teinte,'141242','090c32'))
    ligne([a,u],'090a2c',1,.67)
    if(i%3!==1)ligne([u,w],gradient(...u,...w,'ee204800','fb1a4a','fc474900'),1.35,.86)
  }
}
function levre(bord,sens){
  const interieur=bord.map(([x,y],i)=>[x-sens*(11+i%4*3),y-6-i%3*3])
  const biais=[...bord,...interieur.toReversed()]
  forme(biais,v(271,858,'e05c8d','364280','42458d','7972cb'),.22)
  masque(biais,()=>{
    for(let i=1;i<bord.length;i++){
      const a=bord[i-1],b=bord[i]
      if(i%4===0)lumiere(...a,34,25,'fc2351',.47)
      if(i%3===1)forme([a,b,interieur[i]],'a171bd',.36)
    }
  })
  ligne(bord,v(265,856,'ff9679','955f9d','f77389','7666b4','fd7385'),1.2,.77)
  for(const i of [1,8,15,23,30])fil(bord.slice(i,i+4),.88)
}

// Chanfreins contigus, amincis vers le milieu de la plaine. La silhouette
// de la roche et la cassure des reflets partagent les mêmes arêtes.
function bordAvant(front){
  const hauts=front.map(([x,y])=>[x,y])
  const crete=hauts.map(([x,y],i)=>[x+[6,-4,9,-7][i%4],y-[17,31,20,23,11][i%5]])
  for(let i=1;i<hauts.length;i++){
    const a=hauts[i-1],b=hauts[i],u=crete[i-1],w=crete[i]
    const reflet=front[i-1][5]||0
    const lueur=reflet>.51?'f77290':'9194f1'
    forme([u,w,b,a],gradient(...u,...a,'463d8800',lueur),.13+reflet*.23)
    ligne([a,u],gradient(...a,...u,'191649','13185100'),1.4,.51)
    if(i%3!==0) ligne([a,b],gradient(...a,...b,lueur+'00',lueur,lueur+'00'),1.33,.68)
    if(i%4===0)ligne([a,u],gradient(...a,...u,'ff9478','f6718700'),.94,.81)
  }
}

// Intersection avec le tronçon rectiligne qui franchit le détroit.
// Le calcul se fait en repère ouest pour les deux sens de circulation.
function traversee(xa,ya,pente){
  const ecart=([x,y])=>y-ya-(x-xa)*pente
  const contact=bord=>{
    const i=bord.findIndex(p=>ecart(p)>=0)
    if(i<1)return NaN
    const a=bord[i-1],b=bord[i]
    return a[0]+(b[0]-a[0])*ecart(a)/(ecart(a)-ecart(b))
  }
  const depart=contact(aile),arrivee=contact(centre)
  if(!Number.isFinite(arrivee-depart))return null
  if(arrivee<=depart) throw Error('Les deux rives se chevauchent')
  return {milieu:(depart+arrivee)/2, largeur:arrivee-depart+40}
}

module.exports={aile,centre,retour,inverse,flanc,levre,bordAvant,detroit,traversee}
