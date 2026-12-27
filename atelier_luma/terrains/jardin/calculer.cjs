// Personnages et plantes en 2×. La côte continue hors cadre, en 1,6×.
// Un essai ne produit que les fichiers de build/jardin.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,masque,poser,groupe}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const ciel=require('./ciel.cjs')
const {relief,rives}=require('./ile.cjs')
const {plages}=require('./plages.cjs')
const {chutes}=require('./eau.cjs')
const {lanterne}=require('./phare.cjs')
const {composition,pieds,articulations}=require('./verger.cjs')

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/jardin'), assets='assets/atlas/nacre/jardin'
const cadre=[-320,-80,2560,1280]
const donnees=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','jardin'],{encoding:'utf8'})
const plan=JSON.parse(donnees.trim().split('\n').at(-1))
const [lit]=plan.cours
if(plan.cours.length!==1||lit.ponts.length!==1||lit.ponts[0].anomalie)
  throw Error('Vérifier la traversée du Jardin '+JSON.stringify(lit?.ponts))
const motifs=composition(plan)
const toile=()=>createCanvas(1920,1080).getContext('2d')
const courant=toile()

// Réserver le dessus et la tranche de chemin_01.svg, puis le pied des tours.
function verifier(atlas){
  const trace=toile(), controle=toile()
  const e=plan.projection
  trace.scale(1,e)
  trace.lineCap=trace.lineJoin='round'
  trace.lineWidth=plan.largeur+10
  for(const voie of plan.voies){
    const p=new Path2D()
    p.moveTo(voie[0][0],voie[0][1]/e)
    for(let i=1;i<voie.length;i++){
      const [x,y,a,b]=voie[i],[,,,,u,w]=voie[i-1]
      p.bezierCurveTo(u,w/e,a,b/e,x,y/e)
    }
    trace.stroke(p)
    trace.save()
    trace.translate(0,10)
    trace.stroke(p)
    trace.restore()
  }
  trace.resetTransform()
  for(const [x,y] of Object.values(plan.socles)){
    trace.beginPath()
    trace.ellipse(x,y+3,31,20,0,0,Math.PI*2)
    trace.fill()
  }
  const reserve=trace.getImageData(0,0,1920,1080).data
  const erreurs=[]
  function verifierZone(nom){
    const image=controle.getImageData(0,0,1920,1080).data
    for(let i=3;i<image.length;i+=4){
      if(image[i]>96&&reserve[i]>100){
        const p=(i-3)/4
        erreurs.push(nom+' ('+p%1920+', '+Math.floor(p/1920)+')')
        break
      }
    }
    controle.clearRect(0,0,1920,1080)
  }
  const dehors=new Path2D(rives(plan).bord)
  dehors.rect(0,0,1920,1080)
  controle.fill(dehors,'evenodd')
  const pont=lit.ponts[0]
  controle.save()
  controle.transform(...pont.pose)
  controle.clearRect(-pont.longueur,-pont.largeur-15,2*pont.longueur,2*pont.largeur+30)
  controle.restore()
  verifierZone('Bord et ouverture sous le tablier')
  controle.drawImage(courant.canvas,0,0)
  verifierZone('Anses intérieures')
  for(const [nom,[x,y,w,b],,pivot,[u,t]] of motifs){
    controle.save()
    if(pivot){
      controle.translate(pivot[0],pivot[1])
      controle.scale(pivot[2],pivot[2])
    }
    controle.drawImage(atlas,u*2,t*2,w*2,b*2,x,y,w,b)
    controle.restore()
    verifierZone(nom)
  }
  if(erreurs.length)throw Error('Conflits avec les voies ou socles • '+erreurs.join(' / '))
  console.log('Jardin • '+Object.keys(plan.socles).length+' socles dégagés • pont à '+pont.pose.slice(4).map(Math.round))
}

// L'ordre de dessin est indépendant du rangement par hauteur dans la planche.
function ranger(){
  const rangees=[]
  let fin=6
  for(const piece of [...motifs].sort((a,b)=>b[1][3]-a[1][3])){
    const [,,w,b]=piece[1]
    let r=rangees.find(r=>r.x+w+6<=2048)
    if(!r){
      r={x:6,y:fin}
      rangees.push(r)
      fin+=b+6
    }
    piece[4]=[r.x,r.y]
    r.x+=w+6
  }
  if(fin>2048)throw Error('Atlas du rivage trop haut • '+fin)
  return [0,0,2048,fin]
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/jardin.gd" id="jardin"]',
    '[ext_resource type="Script" path="res://scripts/presentation/map/jardinier.gd" id="jardinier"]',
    `[ext_resource type="Texture2D" path="res://${assets}/verger.png" id="motifs"]`,'',
    '[node name="Verger" type="Node2D"]','script = ExtResource("jardin")',
    `cascades = PackedVector4Array(${chutes.flat().join(', ')})`
  ]
  function sprite(nom,parent,[a,z,k],offset,[u,t],w,b){
    lignes.push('',`[node name="${nom}" type="Sprite2D" parent="${parent}"]`)
    if(a||z)lignes.push(`position = Vector2(${a}, ${z})`)
    lignes.push(`scale = Vector2(${k/2}, ${k/2})`,'texture = ExtResource("motifs")','centered = false')
    if(offset)lignes.push(`offset = Vector2(${2*offset[0]}, ${2*offset[1]})`)
    lignes.push('region_enabled = true',`region_rect = Rect2(${2*u}, ${2*t}, ${2*w}, ${2*b})`,'region_filter_clip_enabled = true')
  }
  for(const [nom,[x,y,w,b],,pivot,caseAtlas] of motifs){
    if(pivot===pieds)continue
    sprite(nom,'.',pivot||[x,y,1],pivot&&[x,y],caseAtlas,w,b)
    if(nom==='Phare'){
      const [cx,cy,k]=lanterne
      lignes.push('','[node name="Lanterne" type="Node2D" parent="."]',
        `position = Vector2(${cx}, ${cy})`,`scale = Vector2(${k}, ${k})`)
    }
  }
  const [a,z,k]=pieds
  lignes.push('','[node name="Jardinier" type="Node2D" parent="."]',`position = Vector2(${a}, ${z})`,
    `scale = Vector2(${k}, ${k})`,'script = ExtResource("jardinier")')
  // Les pivots sont en coordonnées du dessin. Les nœuds articulés restent
  // à échelle 1 pour ne pas cumuler la réduction de la texture en 2×.
  const axes={'':[0,0]}
  for(const [chemin,[px,py],[x,y,w,b]] of articulations){
    const morceaux=chemin.split('/'), nom=morceaux.pop()
    const [ox,oy]=axes[morceaux.join('/')]
    axes[chemin]=[px,py]
    lignes.push('',`[node name="${nom}" type="Node2D" parent="${['Jardinier',...morceaux].join('/')}"]`,
      `position = Vector2(${px-ox}, ${py-oy})`)
    const caseAtlas=motifs.find(m=>m[0]===chemin)[4]
    sprite('Dessin','Jardinier/'+chemin,[0,0,1],[x-px,y-py],caseAtlas,w,b)
  }
  return lignes.join('\n')+'\n'
}

cuire(sortie,{
  ciel:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
  // Deux prolongements de 384 px, raccordés à l'écran par ExtendedSky.
  nuages:[[0,0,512,720],()=>{
    masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,ciel))
    masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,ciel))
  }],
  relief:[cadre.map(x=>x*.8),()=>poser(0,0,.8,()=>{
    relief(plan,courant)
    plages()
  })],
  verger:[ranger(),()=>{
    for(const [,[x,y,w,b],peindre,,[u,t]] of motifs)
      masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,peindre))
    groupe(c=>verifier(c.canvas))
  }]
})
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const fichier of ['ciel.png','nuages.png','relief.png','verger.png'])
    fs.copyFileSync(join(sortie,fichier),join(racine,assets,fichier))
  fs.writeFileSync(join(racine,'scenes/verger.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/jardin.tres'),`[gd_resource type="Resource" format=3]

[ext_resource type="Script" path="res://scripts/presentation/map/terrain/relief_precalcule.gd" id="relief"]
[ext_resource type="Texture2D" path="res://${assets}/relief.png" id="sol"]

[resource]
script = ExtResource("relief")
image = ExtResource("sol")
cadre = Rect2(${cadre.join(', ')})
remplace_details = true
signature = ${plan.signature}
signature_cours = ${plan.signature_cours}
`)
}
