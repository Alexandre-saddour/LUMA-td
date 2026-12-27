// Les rectangles sont exprimés dans le repère du décor, avant mise en atlas.
// Les sujets mobiles utilisent un rectangle local et leur point de pivot.
const {forme,v,h,gradient,ligne,ovale,poser,galet,lotier}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {terrasseSansBanc,lunette}=require('../../labo_observatoire/dessin/terrasse.cjs')
const {palme,buisson,bouquet,fleur}=require('../jardin/flore.cjs')
const {feuillage,rameau,premierPlan,liane}=require('./fleurs.cjs')
const {village}=require('./hameau.cjs')
const {axe,tambour,devant,rayons,boutique}=require('./moulin.cjs')
const {ponton,pecheur}=require('./ponton.cjs')

function observatoire(){
  buisson(1648,205,1.23)
  palme(1756,258,.8,1)
  buisson(1734,266,1.05,-1,2)
  poser(1620,239,.84,()=>poser(-460,-151,1,terrasseSansBanc))
  buisson(1575,263,.54,1,2)
  bouquet(1525,256,.69,-1)
  bouquet(1741,287,.92)
  bouquet(1799,302,.73,-1)
  liane(1718,282,.43)
  buisson(1584,273,.44)
  buisson(1815,326,.74)
}

function col(){
  palme(909,594,.45)
  buisson(1005,603,.91,-1)
  buisson(929,611,1.02,1,2)
  bouquet(907,624,1.13)
  buisson(1010,616,.57)
  liane(874,620,.52,-1)
  fleur(957,592,.81,true,-.12)
  fleur(992,606,.39,false,.2)
  galet(1044,620,.35)
}
function terrasses(){
  palme(624,263,.39)
  buisson(593,256,.59,-1,2)
  liane(405,252,.38)
  bouquet(387,256,.61,-1,false)
  buisson(233,299,.38)
  liane(234,293,.45,-1)
  buisson(765,243,.46)
  palme(770,240,.29)
  buisson(930,249,.42,1,2)
  buisson(1120,233,.57)
  palme(1144,241,.34,-1)
  fleur(1150,227,.31,false)
  buisson(1305,257,.51,1,2)
}
function bassins(){
  galet(291,427,.53)
  buisson(307,423,.47,1,2)
  buisson(270,437,.41)
  fleur(275,418,.35,false)
  poser(376,516,.63,lotier)
  poser(107,312,.55,lotier)
  galet(1615,447,.61)
  buisson(1611,438,.53,-1)
  buisson(1640,457,.49,1,2)
  bouquet(1631,440,.47,-1,false)
  poser(1547,514,.61,lotier)
  poser(1589,518,.25,lotier)
}
function sud(){
  galet(357,771,.53)
  buisson(410,784,.66,-1,2)
  galet(431,796,.45)
  buisson(458,796,.51)
  palme(652,807,.44,-1)
  buisson(691,811,.43)
  galet(631,815,.46)
  ponton()
  buisson(820,802,.3)
  galet(852,802,.43)
}
function rive(){
  buisson(127,642,.66)
  bouquet(187,642,.55,-1)
  buisson(81,615,.53,-1,2)
  liane(127,624,.89,-1)
  liane(151,626,.51)
  galet(528,742,.61)
  bouquet(508,738,.54,1,false)
}
function est(){
  bouquet(1840,530,.58)
  palme(1876,532,.56,-1)
  buisson(1886,566,.65,-1,2)
  liane(1876,558,.96)
  liane(1805,605,.51)
  bouquet(1755,618,.42,-1,false)
}
function flancs(){
  buisson(461,394,.53)
  galet(492,402,.38)
  bouquet(509,405,.51,-1,false)
  galet(1429,401,.63)
  palme(1408,401,.36,-1)
  buisson(1379,391,.39,1,2)
  galet(462,601,.43)
  buisson(458,598,.48)
  fleur(463,583,.39,true)
  buisson(1454,612,.65,1,2)
  bouquet(1480,608,.43,1,false)
}
function lacets(){
  galet(-55,532,1.26)
  buisson(-109,538,1.13,-1)
  palme(-50,552,.82)
  bouquet(-24,556,.78,-1,false)
  buisson(102,527,.41)
  palme(78,521,.45,-1)
  bouquet(74,552,.51)
  palme(1829,404,.28)
  galet(1822,403,.39)
  palme(1957,416,.78,-1)
  buisson(1987,420,.82,1,2)
  bouquet(1929,416,.84,-1,false)
  liane(1345,732,.73)
  buisson(1351,734,.46,1,2)
  bouquet(1345,738,.41)
  galet(1390,708,.34)
}

function papier(rose=false){
  const [blanc,clair,centre,fonce,nuit]=rose?['fffafd','ffbde6','ff75bb','f13a8e','b82973']:['ffffd1','fff781','ffcf10','ff9700','d35600']
  ovale(0,1,43,6,'0058a9',.66)
  ovale(0,5,26,2,centre,.5)
  forme('M-42 -29L-16 -23L3 -43L21 -25L43 -31L27 -2L-19 -1Z',v(-43,0,clair,centre,fonce))
  forme('M-41 -28L-1 -14L-18 -1Z',gradient(-39,-30,-24,-5,clair,centre))
  forme('M-22 -18L3 -43L7 -13Z',h(-24,4,fonce,clair))
  forme('M4 -43L30 -20L6 -11Z',h(3,27,centre,fonce,nuit))
  forme('M-19 1L-2 -15L43 -31L27 0Z',gradient(1,-21,23,-2,clair,centre,fonce))
  forme('M-2 -15L28 -2L-19 -2Z',v(-14,0,fonce,centre))
  ligne('M-42 -29L-2 -15L43 -31M-17 -21L3 -43L23 -24M3 -43L6 -19M-1 -15L26 -3',blanc,1.65)
  ligne('M-20 -2H27',clair,1.4)
}

const atlas=[
  ['Ramure',[1260,-54,970,308],rameau],
  ['Source',[-230,-115,833,400],feuillage],
  ['Tambour',[176,48,237,254],tambour],
  ['Roue',[-98,-98,196,196],rayons,[...axe,1]],
  ['Moyeu',[192,63,366,244],devant],
  ['Boutique',[59,45,629,253],boutique],
  ['Observatoire',[1410,123,500,237],observatoire],
  ['Lunette',[-11,-20,102,40],lunette,[1620+23*.84,239-84*.84,.84]],
  ['Coteaux',[185,151,1177,223],terrasses],
  ['Jardin',[797,484,305,239],col],
  ['Village',[1234,624,758,263],village],
  ['Voute',[14,546,577,221],rive],
  ['Treille',[1694,422,287,278],est],
  ['LotusOuest',[54,268,391,276],bassins],
  ['LotusEst',[1491,362,239,181],bassins],
  ['PointeOuest',[397,321,183,299],flancs],
  ['PointeEst',[1327,330,210,302],flancs],
  ['Feuilles',[-216,411,358,176],lacets],
  ['Galets',[1746,295,316,144],lacets],
  ['TreilleBasse',[1268,669,154,165],lacets],
  ['Ponton',[301,713,612,162],sud],
  ['Barque',[-50,-51,100,66],()=>papier(),[744,826,.74]],
  ['BateauRose',[-50,-51,100,66],()=>papier(true),[837,838,.83]],
  ['Bateau',[-50,-51,100,66],()=>papier(),[930,848,.89]],
  ...pecheur,
  ['PalmesOuest',[-348,686,945,452],premierPlan],
  ['PalmesEst',[1274,630,980,508],premierPlan]
]
module.exports={atlas}
