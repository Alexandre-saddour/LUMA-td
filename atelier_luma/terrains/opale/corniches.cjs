const {forme,ligne,v,h,lumiere,masque,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {bande,ligneDouce}=require('./opale.cjs')

// Les replats sont taillés dans un même flanc. Profondeur du dessus et
// hauteur de roche visible diminuent toutes deux aux extrémités.
function consoleRocheuse(section,bas=false){
  const fond=section.map(([x,y,d])=>[x,y-d])
  const front=section.map(([x,y])=>[x,y])
  const pied=section.map(([x,y,,b])=>[x+(830-x)*b*.00085,y+b])
  const x0=front[0][0],x1=front.at(-1)[0]
  const f=bande(front,pied)
  forme(bande(fond,pied.map(([x,y])=>[x+4,y+7])),'0b0c50',.45)
  forme(f,h(x0,x1,'29329e','473da3','242587','362681','122875'))
  masque(f,()=>{
    for(let i=1;i<front.length;i++){
      const [x,y]=front[i-1],[a,b]=front[i],[u,w]=pied[i],[p,q]=pied[i-1]
      forme([[x-1,y-7],[a,b-6],[u,w+8],[p+6,q+12]],v(y-2,q+9,i%2?'9a93ff':'678af2','0b1961'),.58)
    }
  })
  const col=h(x0,x1,'678cdf','d7b6f1','b2beff','71c1ed','9987ec')
  forme(bande(fond,front),h(x0,x1,...(bas?['214295','278fce','6174de','447acc','1942a5']:
    ['403d9e','5a6ed4','796fd0','5c64c0','384794'])))
  forme(bande(section.map(([x,y,d])=>[x,y-Math.min(7,d*.35)]),front),col,.34)
  ligne(ligneDouce(front),col,2.4,.64)
}
// Hublots creusés dans la paroi. Leur recul est donné par l'épaisseur
// de la pierre au-dessus de la vitre.
function hublot(x,y,k){
  poser(x,y,k,()=>{
    forme('M-16 7V-2C-16 -23 16 -23 16 -2V7Q-2 12 -16 7Z',h(-16,16,'5151ce','7f77ef','31328d'))
    forme('M-13 6V-2C-13 -21 14 -21 14 -2V6Z','15135a')
    forme('M-10 5V-2C-10 -16 11 -16 11 -2V5Z',v(-10,6,'ff9610','ffec39','ffcb06'))
    ligne('M0 -12V6M-11 -2H11','b35b39',1.8)
    forme('M-17 5Q-4 4 17 5L14 10H-16Z',h(-17,15,'6655b7','ffad7d','7264df'))
    lumiere(0,-3,44,41,'ff9566',.4)
  })
}
function gradins(){
  consoleRocheuse([[228,526,0,0],[258,555,37,35],[280,547,36,26],[270,526,51,31],[307,512,48,29],[298,475,41,33],
    [346,462,63,26],[381,435,35,13],[430,400,0,0]])
  consoleRocheuse([[426,366,0,0],[465,389,39,12],[530,374,34,13],[593,363,35,16],[656,347,22,17],[686,314,0,0]])
  consoleRocheuse([[694,313,0,0],[712,344,30,9],[757,350,48,12],[796,345,35,11],
    [824,331,13,16],[897,351,42,12],[956,349,47,13],[990,326,12,17],[1002,301,0,0]])
  consoleRocheuse([[1039,304,0,0],[1061,344,23,15],[1101,357,47,11],[1178,363,36,14],[1223,343,15,28],
    [1248,367,31,16],[1299,373,38,19],[1322,362,0,0]])
  consoleRocheuse([[1309,338,0,0],[1327,375,19,17],[1369,388,37,22],[1401,386,21,24],
    [1438,399,45,38],[1491,391,29,39],[1516,371,0,0]])
  consoleRocheuse([[1562,419,0,0],[1576,480,26,38],[1608,509,44,52],[1665,501,61,23],[1681,468,0,0]])
  consoleRocheuse([[1544,407,0,0],[1580,421,21,30],[1621,415,0,0]])
  // Au retour, le sol de la rampe s'incline jusqu'au fond du cirque.
  lumiere(507,596,142,53,'f3ace8',.52)
  lumiere(1313,637,190,57,'94e4ff',.39)
  lumiere(703,647,144,63,'7abdfa',.62)
}
function rive(){
  consoleRocheuse([[422,517,0,0],[472,535,41,32],[533,522,53,35],[562,492,17,28],
    [594,473,25,42],[646,484,49,49],[696,467,24,40],[712,425,0,0]],true)
  consoleRocheuse([[1151,495,0,0],[1182,519,27,25],[1231,524,35,22],[1295,531,63,18],
    [1333,525,28,21],[1345,503,0,0]],true)
  consoleRocheuse([[510,561,0,0],[555,562,13,14],[684,544,46,22],[729,546,28,19],
    [779,558,54,11],[866,567,58,18],[937,553,53,18],[989,547,24,16],[1018,535,0,0]],true)
  hublot(950,470,1.09)
  hublot(991,470,.92)
  lumiere(804,542,178,42,'fff087',.75)
}
module.exports={gradins,rive}
