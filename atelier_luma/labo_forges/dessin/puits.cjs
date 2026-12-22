// Un seul profil par excavation. La paroi, les caches du métal et les
// ombres de contact suivent exactement les mêmes ruptures de la corniche.
const {forme,ligne,v,h,gradient,ovale,lumiere,patine,masque,flou}=require('../../commun/pinceaux.cjs')

const front=[[362,594],[370,580],[383,562],[404,546],[435,538],[466,524],[495,523],[523,514],[548,510],[530,525],[504,549],[530,570],[563,578],[594,588],[631,591],[661,596],[693,604],[718,613],[742,618],[763,623],[789,616],[821,611],[856,613],[890,620],[915,612],[944,608],[981,601],[1005,590],[1049,585],[1086,580],[1124,568],[1147,553],[1155,542],[1138,536],[1117,516],[1147,520],[1172,518],[1200,536],[1239,549],[1267,566],[1281,607]]
const arete=[[317,621],[361,635],[393,644],[415,655],[455,662],[482,677],[516,685],[550,691],[583,707],[612,706],[633,709],[656,717],[685,745],[714,741],[730,741],[749,747],[774,737],[805,727],[849,728],[882,734],[910,738],[936,745],[952,735],[977,715],[1007,707],[1037,706],[1056,696],[1085,682],[1103,681],[1138,674],[1155,674],[1175,664],[1200,650],[1234,643],[1250,620],[1284,609],[1336,582]]
const grande=[...front,[1276,634],[1160,706],[900,769],[719,769],[474,704],[368,627]]
const coeur=[[720,412],[721,395],[730,386],[741,367],[759,360],[782,356],[809,349],[835,346],[857,347],[873,354],[891,356],[918,363],[929,378],[944,391],[949,406]]
const creuset=[...coeur,[947,452],[927,470],[880,480],[831,478],[800,473],[757,474],[737,468],[721,454]]
const bordTreuil=[[446,466],[453,450],[470,435],[490,426],[514,420],[536,416],[565,416],[591,422],[609,431],[619,441],[622,452]]
const miroir=p=>p.map(([x,y])=>[1671-x,y])
const ouest=[...bordTreuil,[610,460],[590,467],[561,475],[530,479],[506,480],[475,477],[457,473]]
const ouvertures={occident:grande,orient:grande,renvoi:grande,treuil_ouest:ouest,treuil_est:miroir(ouest),brasier:creuset}

function paroi(bord,profondeur,tableau){
  const bas=bord.map(([x,y],i)=>[x+(i%3-1)*3,y+profondeur*(1+.1*Math.sin(i*1.72))])
  forme(bord.concat(bas.slice().reverse()),'30132e')
  for(let i=1;i<bord.length;i++){
    const [x,y]=bord[i-1],[u,w]=bord[i],p=[bord[i-1],bord[i],bas[i],bas[i-1]]
    const a=tableau[(7*i+i%3)%tableau.length]
    forme(p,gradient(x,y,x+1,y+profondeur,'110b28',a,'75162c','ff5323'),.94)
    forme(p,h(x,u,'100d30aa','0e0a2300','ff92502c'))
    ligne([bord[i-1],bas[i-1]],'180b25',1,.4)
    if(i%4===0)ligne([bas[i],[(u+bas[i][0])/2,w+profondeur*.6]],'ff6c30',.85,.64)
  }
}
function flammes(x,y,r){
  lumiere(x,y,r*1.26,r*.8,'fb3916',.81)
  lumiere(x-3,y,r,.6*r,'ff8011',.83)
  lumiere(x+3,y,r*.58,.35*r,'ffc318',.96,.28)
  lumiere(x-6,y,r*.32,.24*r,'fff790',1,.33)
}
function grandeFosse(){
  forme(grande,v(548,725,'180e3a','360f31','701731','ec401a','ffbc24'))
  masque(grande,()=>{
    paroi(front,125,['1d1329','441029','2a1025','22102a','35102e'])
    for(const [x,y,r] of [[439,692,119],[574,784,155],[805,748,118],[1011,796,167],[1171,737,159]])flammes(x,y,r)
    // Les grands volants masquent la source. Il reste un croissant de
    // lumière sous chaque moyeu et un rayon de jour entre les dents.
    lumiere(586,676,178,78,'170d2a',.91,.54)
    lumiere(1026,687,166,86,'240d23',.92,.58)
    lumiere(794,688,66,55,'541226',.97)
    flammes(585,751,122)
    flammes(794,732,93)
    flammes(992,742,119)
    lumiere(598,717,106,38,'ff6523',.95,.15)
    lumiere(620,724,84,21,'ffc313',.97)
    lumiere(1004,716,90,42,'ff6d13',.94)
    lumiere(984,735,64,42,'ffda19',.92)
    lumiere(804,703,60,30,'ff7715',.8)
    lumiere(790,728,39,39,'ffd81e',1)
    lumiere(467,648,43,34,'ff741b',.78)
    lumiere(1173,651,55,36,'ff8121',.77)
    lumiere(450,650,55,49,'f5501e',.51)
    lumiere(1193,651,66,52,'f34315',.51)
    lumiere(647,634,150,97,'130b30',.44)
    lumiere(538,570,235,91,'170d2c',.76)
    lumiere(1097,561,134,85,'210d2b',.73)
    flou(8,()=>ligne(front,'080920',27,.71))
    patine(366,556,1289,751,12,.019)
  })
}
function trou(bord,ouverture,centre,horiz,vertical){
  forme(ouverture,v(vertical-52,vertical+28,'180c2b','360d28','e43616'))
  masque(ouverture,()=>{
    paroi(bord,centre?52:41,['45162c','31112a','290f27','691528','391535'])
    flammes(horiz,vertical+32,centre?119:60)
    flou(6,()=>ligne(bord,'0c0823',16,.84))
    ligne(bord,'6b2248',1.8,.78)
    lumiere(horiz,vertical-15,centre?141:85,centre?52:39,'160922',.92,.6)
    if(centre){
      ovale(horiz,vertical,102,40,'1e102e',.58)
      lumiere(horiz,vertical+10,80,40,'ff450a',.91)
    }
  })
}
function puits(){
  grandeFosse()
  trou(coeur,creuset,true,835,429)
  trou(bordTreuil,ouest,false,529,469)
  trou(miroir(bordTreuil),miroir(ouest),false,1144,469)
  require('./encoches.cjs')({coeur,bordTreuil,creuset,ouest})
}

// Lumière dans le repère du terrain. Les teintes et la perspective changent
// d'une fenêtre à l'autre, même en partageant le même disque de métal.
function eclairage({nom,cadre:[x,y,w,b]}){
  const fond=ouvertures[nom]
  masque(fond,()=>{
    if(nom==='occident'){
      forme(fond,h(428,795,'171332','202263','362d82','524597','64346c'))
      lumiere(691,638,146,101,'ada0f3',.21)
      lumiere(508,681,80,52,'472a63',.52)
      lumiere(615,748,129,65,'ff5131',.87)
      ovale(574,773,100,81,'fc6424')
      ovale(574,773,91,73,'862041')
      lumiere(594,693,96,26,'ff8617',.96,.28)
      lumiere(752,766,73,71,'ff7744',.58)
    }else if(nom==='orient'){
      forme(fond,h(852,1190,'b53825','df6531','b94a2e','8e3627','4a192b'))
      lumiere(941,658,71,41,'ffb746',.39)
      lumiere(1042,685,82,53,'6f1c34',.67)
      lumiere(978,747,181,64,'ff781f',.73)
      ovale(1033,781,100,81,'ff8523')
      ovale(1033,781,90,72,'872538')
      lumiere(1006,715,81,27,'ffba2d',1,.32)
      lumiere(1123,631,80,79,'331630',.6)
    }else if(nom==='renvoi'){
      forme(fond,h(709,887,'2d0c29','66122d','7e1d18','d65411','b52a14'))
      lumiere(850,683,52,44,'ffb61b',.83)
      lumiere(794,724,62,47,'ff7308',.98,.49)
      lumiere(800,716,59,39,'ffc511',.95,.36)
    }else if(nom==='brasier'){
      forme(fond,v(377,479,'752b41','783448','9c3e3a','d95221'))
      lumiere(838,465,99,33,'ff6726',.81)
      lumiere(804,394,59,18,'af5044',.56)
      lumiere(775,429,22,44,'471633',.61)
      lumiere(932,449,38,44,'6f1c34',.77)
    }else{
      const est=nom==='treuil_est'
      forme(fond,h(est?1178:493,est?1046:625,'ff8910','cd3914','35112b'))
      lumiere(est?1172:499,473,67,42,'ffa709',.97,.25)
      lumiere(est?1147:524,436,44,27,'ee4014',.7)
    }
    const l=nom==='brasier'?5:nom.startsWith('treuil')?4:8
    flou(l,()=>ligne(fond,'190d2c',l*3.1,.7))
    patine(x,y,x+w,y+b,7,.046)
  })
}

module.exports={puits,eclairage,grande,front,arete,coeur}
