const {forme,ligne,v,h,masque,lumiere}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {ligneDouce,bande}=require('./opale.cjs')
const {flanc,courbe}=require('./paroi.cjs')
const {chutes,source}=require('./sources.cjs')
const {gradins,rive}=require('./corniches.cjs')

// x et y de la crête, puis x et y au pied. Les deux falaises se perdent
// dans le virage qui raccorde le palier haut au palier bas.
const caldeira=[
  [273,595,330,612],[244,564,323,586],[218,487,317,556],[247,442,328,489],[293,412,385,448],
  [343,390,397,445],[401,375,438,415],[489,342,496,410],[550,321,569,389],
  [610,320,643,371],[680,305,702,357],[770,299,783,355],[827,296,829,357],
  [888,297,886,354],[975,295,966,358],[1022,299,1023,354],[1087,296,1070,359],
  [1181,306,1149,362],[1235,310,1211,372],[1319,326,1284,382],[1383,333,1336,397],
  [1470,352,1403,435],[1510,369,1418,455],[1569,392,1449,480],[1621,415,1465,530],
  [1654,446,1489,552],[1674,483,1499,594],[1652,536,1517,610],[1592,601,1517,637]
]
const fond=[
  [465,577,526,606],[416,523,505,569],[446,484,540,549],[517,457,573,539],
  [571,445,612,543],[636,434,675,537],[702,424,722,522],[735,425,756,509],
  [804,418,802,509],[862,419,867,511],[928,418,927,522],[998,422,984,537],
  [1058,428,1033,543],[1113,432,1087,542],[1173,438,1142,539],[1233,450,1192,527],
  [1282,469,1238,544],[1329,490,1285,550],[1330,536,1297,567]
]

// La rampe reçoit l'ombre de la couronne devant le joueur. La crête
// proche rejoint les deux extrémités de la paroi sous le virage extérieur.
const avancee=[[273,595],[308,581],[352,586],[416,608],[469,590],[526,563],
  [567,564],[612,603],[695,617],[753,617],[833,648],[917,640],[969,640],
  [1063,661],[1146,639],[1197,642],[1252,652],[1342,623],[1398,607],
  [1452,577],[1512,590],[1547,604],[1592,601]]
const dehors=[[273,595],[329,639],[438,628],[626,699],[807,724],[962,739],
  [1166,727],[1318,706],[1474,666],[1592,601]]
function rebord(){
  const crete=avancee.map(([x,y],i)=>[x,y+8+4*Math.sin(i*1.41)])
  const lueur=h(264,1628,'7a7eff','aeb7ff','faade8','9ef7ff','d49afa','ffdae0','a3cdff')
  const s=bande(avancee,dehors)
  forme(s,h(264,1628,'495dd4','6d70ce','646bce','6a60c0','7587d9'))
  masque(s,()=>{
    for(const [x,y,col] of [[509,646,'ffb3da'],[761,677,'fdacf9'],[951,686,'64d9fa'],[1173,664,'a6dbff'],[1356,675,'ffd4d9']])
      lumiere(x,y,155,64,col,.36)
    forme(bande(avancee,crete),lueur,.35)
  })
  ligne(ligneDouce(avancee),lueur,3,.72)
}
function palier(){
  const s=bande(courbe(caldeira,0),dehors)
  forme(s,v(295,721,'202979','3148a3','4654bd','4658ce','293cae','342a86'))
  masque(s,()=>{
    lumiere(411,589,256,140,'b880f9',.64)
    lumiere(916,626,601,110,'129ddb',.77)
    lumiere(1484,550,238,153,'27cdea',.51)
  })
  flanc(caldeira)
  masque(s,gradins)
}
function bassin(){
  // La crête interne s'efface à mesure que le sentier atteint la serre.
  const riveBasse=[[465,577],[542,568],[620,566],[698,555],[769,564],[835,571],
    [972,597],[1114,602],[1244,582],[1330,536]]
  const s=bande(courbe(fond,0),riveBasse)
  forme(s,v(440,628,'11176a','0c1769','1546b1','168cc4','1256c3','10318c'))
  masque(s,()=>{
    lumiere(901,532,435,72,'009cee',.86)
    lumiere(1037,550,262,54,'49dfff',.36)
  })
  flanc(fond,true)
  masque(s,()=>{
    lumiere(1335,538,116,43,'161262',.57)
    lumiere(455,529,95,71,'182772',.52)
    rive()
  })
  // Sous le contre-jour, le petit talus à gauche se fond dans l'ombre.
  const r=[[403,526],[456,559],[554,568],[620,566],...riveBasse.slice(3)]
  const talus=bande(r,[[403,526],[478,609],[590,673],[900,706],[1188,683],[1330,632],[1384,571],[1384,507]])
  masque(talus,()=>{
    lumiere(573,577,246,131,'7380e2',.97)
    lumiere(768,588,159,75,'5364cd',.75)
    lumiere(1080,655,400,70,'080951',.68)
  })
  ligne(ligneDouce(r),h(499,886,'8ca1ff00','85bbff','97ffff','c4b5ff','ffdaef','adcbff00'),2.7,.77)
}
function cratere(){
  palier()
  bassin()
  const interieur=bande(courbe(caldeira,0),avancee)
  masque(interieur,()=>{
    for(const [x,y] of avancee)lumiere(x,y-5,106,38,'080957',.56)
    const ombre=avancee.map(([x,y],i)=>[x,y-12-5*Math.cos(i)])
    forme(bande(ombre,avancee),'141755',.28)
  })
  rebord()
  for(const chute of chutes)source(chute)
}
module.exports=cratere
