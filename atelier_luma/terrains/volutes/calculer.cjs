// Planche commune pour le palais, les accessoires et les pièces animées.
// Un seul exemplaire de chaque motif, quel que soit le nombre d'instances.
const fs=require('node:fs')
const {join,resolve}=require('node:path')
const {execFileSync}=require('node:child_process')
const {cuire,poser,masque,groupe}=require('../pont/glace.cjs')
const {ciel}=require('./ciel.cjs')
const {neige}=require('./neige.cjs')
const {verifier}=require('./controle.cjs')
const fete=require('./fete.cjs'), renard=require('./renard.cjs')

const racine=resolve(__dirname,'../../..')
const sortie=join(racine,'build/volutes')
const assets='assets/atlas/glace/volutes'
const cadre=[83,167,1754,846]
const atlas={
  Palais:[[149,-14,518,320],fete.domaine],
  Foret:[[1454,0,350,354],fete.bois],
  Ilot:[[46,762,260,190],fete.banquette],
  Cristaux:[[-74,-88,143,109],()=>fete.cristaux(0,0,1)],
  Lampion:[[-90,-104,180,210],fete.lampion],
  Lueur:[[-36,-36,72,72],fete.lueur],
  Queue:[[-159,-123,185,158],renard.queue],
  Corps:[[-86,-70,175,88],renard.corps],
  Gauche:[[-32,-70,62,86],renard.oreille],
  Droite:[[-30,-70,62,86],()=>poser(0,0,-1,renard.oreille)],
  Museau:[[-81,-85,163,105],renard.museau],
  Regard:[[-40,-47,94,37],renard.regard],
  Repos:[[-42,-37,98,23],renard.repos]
}
const lanternes=[[1750,739,.92],[1683,811,.51],[1820,673,.35],[752,168,.38],
  [697,99,.58],[803,88,.26],[1163,771,.39]]
const affleurements=[[1700,635,.57],[1254,224,.78],[637,222,.53],
  [1533,710,.38],[1047,766,.38]]
const serie=(motif,points)=>points.map(([x,y,k],i)=>({nom:motif+(i+1),motif,x,y,k}))
const decor=[
  {nom:'Palais'},{nom:'Foret'},{nom:'Ilot'},...serie('Cristaux',affleurements),
  {nom:'Renard',x:190,y:840,k:.78,enfants:[
    {nom:'Queue',x:-18,y:-8,k:.899},{nom:'Corps'},
    {nom:'Tete',x:21,y:-47,a:-.07,enfants:[
      {nom:'Gauche',x:-37,y:-48,a:-.28},{nom:'Droite',x:33,y:-48,a:.29},
      {nom:'Museau'},{nom:'Regard'},{nom:'Repos',masque:true}
    ]}
  ]},
  {nom:'Lueur',x:276,y:766,k:.85},
  {nom:'Lampions',enfants:serie('Lampion',lanternes)}
]

function ranger(){
  let u=4,t=4,fin=0
  for(const piece of Object.values(atlas).sort((a,b)=>b[0][3]-a[0][3])){
    const [,,w,b]=piece[0]
    if(u+w>1020){u=4;t=fin+8}
    piece[2]=[u,t]
    u+=w+8
    fin=Math.max(fin,t+b)
  }
  return [0,0,1024,fin+4]
}
function peindre(plan){
  cuire(sortie,{
    aurore:[[0,0,1280,720],()=>poser(0,0,2/3,ciel)],
    large:[[0,0,512,720],()=>{
      masque([[0,0],[256,0],[256,720],[0,720]],()=>poser(256,0,2/3,ciel))
      masque([[256,0],[512,0],[512,720],[256,720]],()=>poser(-1024,0,2/3,ciel))
    }],
    relief:[cadre,neige],
    veillee:[ranger(),()=>{
      for(const [[x,y,w,b],dessin,[u,t]] of Object.values(atlas)){
        masque([[u,t],[u+w,t],[u+w,t+b],[u,t+b]],()=>poser(u-x,t-y,1,dessin))
      }
      groupe(c=>verifier(plan,c.canvas,atlas,decor))
    }]
  })
}

function scene(){
  const lignes=[
    '[gd_scene format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/veillee.gd" id="script"]',
    '[ext_resource type="Texture2D" path="res://'+assets+'/veillee.png" id="atlas"]','',
    '[node name="Veillee" type="Node2D"]','script = ExtResource("script")'
  ]
  function noeuds(liste,parent){
    for(const {nom,motif=nom,x=0,y=0,k=1,a=0,enfants,masque} of liste){
      const type=enfants?'Node2D':'Sprite2D'
      lignes.push('','[node name="'+nom+'" type="'+type+'" parent="'+parent+'"]')
      if(masque)lignes.push('visible = false')
      if(x||y)lignes.push('position = Vector2('+x+', '+y+')')
      if(a)lignes.push('rotation = '+a)
      const echelle=enfants?k:k/2
      if(echelle!==1)lignes.push('scale = Vector2('+echelle+', '+echelle+')')
      if(enfants){
        noeuds(enfants,parent==='.'?nom:parent+'/'+nom)
      }else{
        const [[dx,dy,w,b],,[u,t]]=atlas[motif]
        lignes.push('texture = ExtResource("atlas")','centered = false',
          'offset = Vector2('+2*dx+', '+2*dy+')','region_enabled = true',
          'region_rect = Rect2('+[u,t,w,b].map(n=>n*2).join(', ')+')','region_filter_clip_enabled = true')
      }
    }
  }
  noeuds(decor,'.')
  return lignes.join('\n')+'\n'
}

const releve=execFileSync('godot',['--headless','--path',racine,'--script',
  'res://atelier_luma/terrains/relever.gd','--','volutes'],{encoding:'utf8'})
const plan=JSON.parse(releve.trim().split('\n').at(-1))
peindre(plan)
if(!process.argv.includes('essai')){
  fs.mkdirSync(join(racine,assets),{recursive:true})
  for(const nom of ['aurore.png','large.png','relief.png','veillee.png']){
    fs.copyFileSync(join(sortie,nom),join(racine,assets,nom))
  }
  fs.writeFileSync(join(racine,'scenes/veillee.tscn'),scene())
  fs.writeFileSync(join(racine,'content/terrains/volutes.tres'),[
    '[gd_resource type="Resource" format=3]','',
    '[ext_resource type="Script" path="res://scripts/presentation/map/terrain/relief_precalcule.gd" id="relief"]',
    '[ext_resource type="Texture2D" path="res://'+assets+'/relief.png" id="sol"]','',
    '[resource]','script = ExtResource("relief")','image = ExtResource("sol")',
    'cadre = Rect2('+cadre.join(', ')+')','remplace_details = true','signature = '+plan.signature,''
  ].join('\n'))
}
