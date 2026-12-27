// « essai » fabrique uniquement les couches dans build/opale.
// La scène de campagne n'utilise ni le modèle ni les outils du labo.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const {cuire,masque,poser,groupe}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const ciel=require('./ciel.cjs')
const relief=require('./relief.cjs')
const descente=require('./descente.cjs')
const {chutes}=require('./sources.cjs')
const {jardin,composition}=require('./veille.cjs')
const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/opale'), assets='assets/atlas/nacre/opale'
const cadre=[-320,0,2560,1120]
const donnees=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','opale'],{encoding:'utf8'})
const plan=JSON.parse(donnees.trim().split('\n').at(-1))
if(plan.cours.length)throw Error('Une nouvelle traversée demande de reprendre le relief du sillon.')
const motifs=composition()

// Le décor fixe couvre la même fenêtre que le relief en 1,6×. Les pièces
// articulées sont rangées en 2× juste dessous, hors du cadrage.
const t=904
let u=6, hauteur=t
for(const piece of motifs){
  const [,,w,b]=piece[1]
  piece[4]=u
  u+=w+6
  hauteur=Math.max(hauteur,t+b+6)
}
if(u>2048)throw Error('Débordement de la planche de la veillée')

// Vérifier les silhouettes sur les deux bords de la piste et la portée des socles.
const toile=()=>createCanvas(1920,1080).getContext('2d')
function verifier(atlas){
  const trace=toile(), controle=toile()
  const e=plan.projection
  trace.scale(1,e)
  trace.lineCap=trace.lineJoin='round'
  // Inclure le liséré et l'ombre du ruban dans la marge réservée.
  trace.lineWidth=plan.largeur+16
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
    // Le socle s'élargit légèrement à la sélection.
    trace.beginPath()
    trace.ellipse(x,y+3,39,24,0,0,Math.PI*2)
    trace.fill()
  }
  const reserve=trace.getImageData(0,0,1920,1080).data
  const erreurs=[]
  function verifierZone(nom){
    const image=controle.getImageData(0,0,1920,1080).data
    const zones=new Set()
    for(let i=3;i<image.length;i+=4){
      if(image[i]>96&&reserve[i]>100){
        const p=(i-3)/4
        const zone=Math.floor(p%1920/45)+':'+Math.floor(p/1920/45)
        if(!zones.has(zone)){
          erreurs.push(nom+' ('+p%1920+', '+Math.floor(p/1920)+')')
          zones.add(zone)
        }
      }
    }
    controle.clearRect(0,0,1920,1080)
  }
  controle.drawImage(atlas,0,0,4096,1792,...cadre)
  verifierZone('Belvédères')
  for(const [nom,[x,y,w,b],,[a,z,k,angle=0],u] of motifs){
    controle.save()
    controle.translate(a,z)
    controle.rotate(angle)
    controle.scale(k,Math.abs(k))
    controle.drawImage(atlas,u*2,t*2,w*2,b*2,x,y,w,b)
    controle.restore()
    verifierZone(nom)
  }
  if(erreurs.length)throw Error('Conflits avec les voies et les socles • '+erreurs.join(' / '))
  console.log('Le sillon d’opale • '+Object.keys(plan.socles).length+' socles dégagés')
}
function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/veille.gd" id="veille"]',
    '[ext_resource type="Texture2D" path="res://'+assets+'/veille.png" id="motifs"]','',
    '[node name="Veille" type="Node2D"]','script = ExtResource("veille")',
    'chutes = Array[Vector4](['+chutes.map(p=>'Vector4('+p.join(', ')+')').join(', ')+'])'
  ]
  function sprite(nom,a,z,k,angle,dx,dy,r){
    lignes.push('','[node name="'+nom+'" type="Sprite2D" parent="."]',
      'position = Vector2('+a+', '+z+')','scale = Vector2('+Math.abs(k)+', '+Math.abs(k)+')')
    if(angle)lignes.push('rotation = '+angle)
    if(k<0)lignes.push('flip_h = true')
    lignes.push('texture = ExtResource("motifs")','centered = false')
    if(dx||dy)lignes.push('offset = Vector2('+dx+', '+dy+')')
    lignes.push('region_enabled = true','region_rect = Rect2('+r.join(', ')+')','region_filter_clip_enabled = true')
  }
  sprite('Belvederes',cadre[0],cadre[1],1/1.6,0,0,0,[0,0,4096,1792])
  for(const [nom,[x,y,w,b],,[a,z,k,angle],u] of motifs)
    sprite(nom,a,z,k/2,angle,2*(k<0?-x-w:x),2*y,[2*u,2*t,2*w,2*b])
  return lignes.join('\n')+'\n'
}

cuire(sortie,{
  ciel:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
  // Deux prolongements pour les écrans larges, derrière les falaises.
  nuages:[[0,0,512,720],()=>{
    masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,ciel))
    masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,ciel))
  }],
  relief:[cadre.map(x=>x*.8),()=>poser(0,0,.8,relief)],
  piste:[[80,128,1760,720],()=>descente(plan)],
  veille:[[0,0,2048,hauteur],()=>{
    masque([[0,0],[2048,0],[2048,896],[0,896]],()=>poser(256,0,.8,jardin))
    for(const [,[x,y,w,b],peindre,,u] of motifs)
      masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,peindre))
    groupe(c=>verifier(c.canvas))
  }]
})
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const fichier of ['ciel.png','nuages.png','relief.png','veille.png','piste.png'])
    fs.copyFileSync(join(sortie,fichier),join(racine,assets,fichier))
  fs.writeFileSync(join(racine,'scenes/veille.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/opale.tres'),`[gd_resource type="Resource" format=3]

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
