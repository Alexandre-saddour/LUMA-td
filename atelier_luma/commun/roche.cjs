const {patine,masque,forme,ligne,flou,h,v,lumiere,Path2D} = require('./pinceaux.cjs')

// Pour chaque arête, position du sommet puis du pied, ton du flanc,
// intensité du biseau. Le dernier point ferme la paroi contre le sol.
const basalte=[
  ['392965','242568','1d245f'],['302260','1d1e5c','1c225e'],
  ['4a317e','2c2d77','252970'],['292361','151d56','131d57'],
  ['3d307c','31337b','212768'],['412e71','252465','1c205b']
]
function massif(colonnes,arriere,peindre,ombre=.54,matiere={}) {
  const N=colonnes.length-1
  const pied=colonnes.map(([x,y,a,b])=>[a,b])
  const crete=colonnes.map(([x,y])=>[x,y])
  const mur=[...crete,...pied.slice().reverse()]
  const dessus=new Path2D('M'+crete.map(p=>p.join(' ')).join('L')+arriere+'Z')
  const s=Math.min(...crete.map(p=>p[1]))
  const b=Math.max(...pied.map(p=>p[1]))
  if(ombre>0) {
    flou(7,()=>ligne(pied,'091345',17,ombre))
    flou(2.1,()=>ligne(pied,'0b1142',4,ombre+.14))
  }
  const reflet=matiere.reflet ?? 1
  forme(mur,v(s,b,'302263','191d58'))
  for(let i=0;i<N;i++){
    const [x,y,a,d,k]=colonnes[i], [X,Y,A,D]=colonnes[i+1]
    const pan=[crete[i],crete[i+1],pied[i+1],pied[i]]
    const [chaud,moyen,froid]=(matiere.pans || basalte)[k]
    forme(pan,v(y-2,D,chaud,[.35,moyen],froid))
    masque(pan,()=>{
      forme(pan,h(x,X,'7861b429','57488b00','130d3d45'),reflet)
      ligne([crete[i],crete[i+1]],'ee549f',6,.12*reflet)
      lumiere(x+3,y+1,19,17,'ff477c',.19*reflet)
    })
    ligne([crete[i],pied[i]],'0d103e',1.13,.53*reflet)
    ligne([[x+.98,y],[a+.98,d-.5]],'9175ce',.7,.25*reflet)
    ligne([pied[i],pied[i+1]],'1a1849',.85,.56*reflet)
  }
  if(matiere.flanc) masque(mur,()=>matiere.flanc(crete,pied))
  forme(dessus,'7058af')
  masque(dessus,()=>{
    peindre(dessus)
    patine(crete[0][0],s-80,crete[N][0],b,61,matiere.grain ?? .132)
    forme(dessus,'8986ff',matiere.voile ?? .085)
  })
  forme(mur,'2940ba',matiere.voile ?? .109)
  if(matiere.arete) return matiere.arete(colonnes)
  for(let i=0;i<N;i++){
    const [x,y,,,k,heat=1]=colonnes[i], [X,Y]=colonnes[i+1]
    const haut=[[x,y],[X,Y]]
    const d=Math.hypot(X-x,Y-y), dx=(Y-y)/d,dy=-(X-x)/d
    const lueur=heat>.86?'ffbf79':heat>.53?'fe83b0':'ce72bf'
    const largeur=1.2+heat*2
    forme([...haut,[X+dx*largeur*.4,Y+dy*largeur*.4],[x+dx*largeur,y+dy*largeur]],lueur,.12+.12*heat)
    ligne(haut,h(x,X,'ff95a2',lueur,'fa6aaa'),1.8,.46+.32*heat)
    ligne(haut,h(x,X,'ffd1a9',lueur,'ffce91'),.85,.28+.64*heat)
    if (heat>.8) {
      lumiere(x,y,15,8,'ff732f',.52)
      ligne([[x,y],[x+(X-x)*.43,y+(Y-y)*.43]],'fff478',1.1,.94)
    }
  }
}
function veine(p) {
  for(const [w,t,a] of [[13,'ec132a',.67],[6,'ff240b',.9],[2.5,'ff500b',.98]]){
    flou(w,()=>ligne(p,t,w*1.1,a))
  }
  ligne(p,'ff4c28',3.5,.54)
  ligne(p,'ff980c',1.93)
  ligne(p,'fff79b',1.08)
}

module.exports={massif,veine}
