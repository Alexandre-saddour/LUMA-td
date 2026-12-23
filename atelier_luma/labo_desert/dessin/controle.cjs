// Mesure dans l'image du labo, hors ombres. Le socle et le pinceau de
// la piste sont des ellipses avec des hauteurs légèrement différentes.
const assert=require('node:assert/strict')
function echantillons(s){
  assert.match(s,/^M[MLQC0-9. -]+$/)
  const points=[]
  let x=0,y=0
  for(const [,op,suite] of s.matchAll(/([MLQC])([0-9. -]+)/g)){
    const valeurs=suite.trim().split(/ +/).map(Number)
    assert.equal(valeurs.length,{M:2,L:2,Q:4,C:6}[op])
    const b=[x,y,...valeurs]
    if(op!=='M'){
      // Subdiviser la courbe au-dessous du pixel à la taille du modèle.
      let longueur=0
      for(let j=2;j<b.length;j+=2)longueur+=Math.hypot(b[j]-b[j-2],b[j+1]-b[j-1])
      const n=Math.max(Math.ceil(longueur*2),1)
      for(let j=0;j<=n;j++){
        const d=b.slice()
        for(let l=d.length-2;l>=2;l-=2)for(let k=0;k<l;k++)d[k]+=(d[k+2]-d[k])*j/n
        points.push([d[0],d[1]])
      }
    }
    x=valeurs.at(-2);y=valeurs.at(-1)
  }
  return points
}
module.exports=function verifier(p){
  const points=echantillons(p.piste)
  function distance(x,y,w,b){
    let m=Infinity
    for(const [u,t] of points)m=Math.min(m,Math.hypot((u-x)/w,(t-y)/b))
    return m
  }
  for(const [x,y] of p.socles){
    const d=p.diametre
    const m=distance(x,y+d*6/106,(d+p.largeur)/2,d*34/106+p.hauteur/2)
    assert.ok(m>1,`${p.nom} • socle (${x}, ${y}) sur la piste`)
  }
  for(const [x,y] of p.fleches){
    assert.ok(distance(x,y,1,1)<3,`${p.nom} • chevron décentré (${x}, ${y})`)
  }
  console.log(`${p.nom} • ${p.socles.length} socles • ${p.fleches.length} chevrons`)
}

// Les pointes des agaves peuvent frôler le ruban sans que leur pied
// l'intersecte. Contrôler les silhouettes après le dessin à l'échelle du labo.
module.exports.accessoires=async function accessoires(dossier,ids){
  const {resolve}=require('node:path')
  const {createCanvas,loadImage}=require('@napi-rs/canvas')
  const cadres=JSON.parse(require('node:fs').readFileSync(resolve(dossier,'cadres.json'),'utf8'))
  const largeur=1672, hauteur=941
  const c=createCanvas(largeur,hauteur).getContext('2d')
  async function lire(nom){
    const image=await loadImage(resolve(dossier,nom+'.png'))
    c.clearRect(0,0,largeur,hauteur)
    c.drawImage(image,...cadres[nom])
    return c.getImageData(0,0,largeur,hauteur).data
  }
  for(const id of ids){
    const decor=await lire('decor_'+id),piste=await lire('piste_'+id)
    for(let i=3;i<decor.length;i+=4){
      // Ignorer les ombres translucides du feuillage et les bords lissés.
      if(decor[i]<200 || piste[i]<34)continue
      const pixel=(i-3)/4
      assert.fail(`${id} • décor sur la piste en (${pixel%largeur}, ${Math.floor(pixel/largeur)})`)
    }
  }
}
