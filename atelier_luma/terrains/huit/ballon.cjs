// L’origine commune se trouve sur la lice supérieure de la nacelle.
// Les attaches et les cordes font partie de l'enveloppe, le pilote
// passe devant elles et derrière le rebord de la nacelle.
const {forme,v,h,gradient,ligne,ovale,lumiere,poser,masque,casque}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function fuseaux(){
  const soie='M-38 -63C-115 -145 -13 -193 42 -150C83 -118 55 -80 35 -57Q6 -50 -32 -56Z'
  forme(soie,h(-62,58,'ff4f81','ff7763','ff9546','ff4469','cd3277'))
  masque(soie,()=>{
    forme('M-29 -52Q-94 -168 1 -170C-28 -159 -30 -93 -14 -51Z',v(-160,-50,'fffced','ffe3ae','ffa075'))
    forme('M1 -169C55 -160 58 -117 24 -47L9 -47C22 -82 28 -156 1 -169Z',h(8,47,'fff6d2','ffcb85','ee795b'))
    forme('M26 -165Q94 -112 29 -50L57 -54L85 -133Z',v(-160,-67,'ffdea0','ffe4aa','f9926e'))
    lumiere(-28,-148,65,57,'fff1ac',.54)
    forme('M-63 -118C-23 -71 41 -85 71 -117L71 -31H-60Z',v(-112,-49,'c00f4a00','b71557'),.53)
    ligne('M-63 -113Q-51 -94 -39 -109Q-31 -86 -19 -101Q-5 -81 18 -101Q25 -87 41 -106Q52 -94 66 -116','fff3bb',2.2)
    for(const [x,y] of [[-39,-107],[-19,-100],[18,-100],[41,-105]])ovale(x,y,2.7,2.8,'ffde52')
    ligne(soie,'ffeaac',3,.63)
  })
  // Médaillon doré en forme d’étoile cousu entre deux coutures.
  poser(-2,-128,1,()=>{
    forme('M0 -19L6 -6L20 -3L10 6L12 20L0 13L-13 20L-11 6L-20 -3L-6 -6Z','c23b56',.63)
    forme('M0 -20L6 -8L20 -5L10 4L12 17L0 11L-13 17L-11 4L-20 -5L-6 -8Z',v(-20,17,'fffddd','fff49b','ffc22d'))
    forme('M0 -20V0L-20 -5L-6 -8Z','fffdef')
  })
  ligne('M-36 -61Q-3 -53 36 -61','713574',9)
  ligne('M-36 -64Q-3 -56 36 -64','ffb429',6)
  ligne('M-36 -66Q-3 -58 36 -66','fff6b8',1.8)
}
function ballon(){
  for(const s of [-1,1]){
    ligne([[s*32,-62],[s*31,3]],'88355a',3.3)
    ligne([[s*31,-62],[s*30,3]],'ffca66',1.45)
    ligne([[s*16,-60],[s*19,3]],'6a2660',2.4)
  }
  // Le sommet reste sous le bord du cadrage large, même en haut du vol.
  poser(0,-62,.87,()=>poser(0,62,1,fuseaux),.74)
  ovale(0,0,35,7,'763057')
  forme('M-16 0C-17 -31 17 -31 18 2Z',h(-16,18,'cdc5ff','ffffff','fff3d4'))
  ligne('M-14 -14Q1 -10 14 -14','02cfd2',5.7)
  ligne('M7 -13L18 1','edeaff',11)
}
function tete(){
  casque()
  ligne('M7 -4L24 -10','2934bc',4.5)
  ovale(20,-3,6.6,8.2,'ffae15')
  ovale(21,-4,4.3,5.6,'fff475')
  forme('M-18 6Q-10 15 -3 5Q-10 11 -18 6Z','87e6ff')
}
function salut(){
  ligne('M0 0L-11 -7L-16 -23','b3aff2',12)
  ligne('M0 -1L-10 -8L-15 -24','fff7e6',9.4)
  ligne('M-15 -22L-18 -29',v(-30,-20,'0075fd','1325a6'),13)
  ligne('M-16 -26L-11 -28','024ddb',5)
  ligne('M-21 -31L-20 -32','91eaff',2.7)
}
function nacelle(){
  const caisse='M-35 0L35 0L27 25Q-1 35 -27 25Z'
  forme(caisse,h(-32,33,'8e3b24','df661a','f08a2a','bb5520','793255'))
  masque(caisse,()=>{
    for(let i=0;i<5;i++){
      const y=i*6
      ligne([[-37,y],[-18,y+3],[0,y+4],[16,y+3],[38,y]],'ffbb51',2,.82)
    }
    ligne('M-29 5L-22 28M25 4L21 29','7e2a35',3)
    forme('M-14 3L12 4L9 16L-2 23L-13 16Z','1434ad')
    forme('M-2 6L0 11L6 12L2 15L3 20L-2 17L-7 20L-6 15L-10 12L-5 11Z','ffe361')
  })
  ligne('M-34 2Q-4 9 34 2','9c4058',8.5)
  ligne('M-34 -1Q-4 6 34 -1','ffb11a',7.4)
  ligne('M-34 -4Q-4 3 34 -4','ffeb8f',2.3)
  for(const s of [-1,1]){
    ligne([[s*31,2],[s*31,9]],'3642ae',2)
    ovale(s*31,15,5.2,8,v(8,23,'ffeeca','ffb476','f59259'))
  }
  ovale(15,1,6.2,6,'0b36bc')
  ovale(14,-1,5,4,'1166ed')
}

// Motif, cadre de texture local, dessin, pivot dans le repère du ballon.
const pilote=[
  ['Ballon',[-65,-148,130,160],ballon,[0,0,1]],
  ['Bras',[-34,-41,45,56],salut,[-10,-9,.82]],
  ['Casque',[-30,-30,60,60],tete,[0,-31,.8]],
  ['Nacelle',[-43,-10,86,46],nacelle,[0,0,1]]
]
module.exports={pilote}
