const {poser,forme,ligne,v,h,gradient,ovale,lumiere,masque,ruban}=require('../glace.cjs')
const {portail,fanion,tour,aile,antenne,verriere,entree}=require('../../../../labo_citadelle/dessin/chaines/acces.cjs')

// Les joints sont le fond bleu qui reste entre les blocs. Une ligne
// supplémentaire sur chaque arête donnerait des joints doubles.
function voussoir(s,x,y,largeur,hauteur,clair='61befa'){
  forme(s,v(y-hauteur,y+hauteur,'138ddd','36adf4','1baff2'))
  masque(s,()=>{
    lumiere(x,y,largeur,hauteur,clair,.97,.56)
    ligne(s,gradient(x-largeur,y-4,x+largeur,y+5,'006dc2','0b99da','3acbff'),1.8,.47)
  })
}

function tablier(gauche,droite){
  // Surface portante, visible aussi avec la piste masquée.
  poser(gauche,0,(droite-gauche)/170,()=>{
    forme('M0 439Q74 436 170 439V493H0Z',v(438,492,'c3e6ff','8fc7f9','57b8fd'))
    forme('M0 439C40 455 97 428 170 445V480Q118 469 89 480Q41 489 0 475Z',h(4,169,'c2dffe','c8f5ff','c3e8fa'))
    forme('M9 441Q56 435 98 439L42 455Z','fff3dc',.77)
    forme('M61 481Q94 450 131 448L106 478Z','83d0ff',.38)
    ligne('M4 482Q48 488 87 483Q133 479 170 483','c4f6ff',1.8)
    for(const x of [59,116])ligne([[x+2,440],[x-3,462],[x,490]],'74b9ed',1.7,.32)
  },1)
}

function pontOuest(){
  // La pointe de la clé est à droite du chevron. Le bloc du pied gauche
  // s'élargit sous le joint oblique avant de s'enfoncer dans la rive.
  const s='M396 488H563L557 515L538 551L534 529Q529 524 524 518C504 503 478 503.2 457 513Q447 517 438 527C434 532 435 545 430 556Q426 566 409 569L394 586Z'
  forme(s,v(489,570,'0068b7','078ed6','00acee','04ceff'))
  masque(s,()=>{
    voussoir('M404 497L425 503C430 506 433 520 429 526C425 534 413 534 410 525Z',421,518,15,17,'51b7f9')
    voussoir('M429 509Q431 506 443 504Q449 503 452 499Q459 502 460 513L439 529Q431 527 431 522Z',445,515,17,17)
    voussoir('M461 498Q472 501 488 500L506 497L500 510L484 506Q468 510 464 509Z',484,505,24,7,'72c8fd')
    voussoir('M507 498L522 503L519 514L502 509Z',510,508,11,8,'7bd4fe')
    voussoir('M521 515Q521 505 526 507Q532 510 537 507Q550 504 550 512L549 524Q548 531 534 528Z',534,516,19,15,'5fbdfb')
    forme('M534 529L549 530L538 551Z',v(529,551,'39befd','51daff'))
    voussoir('M409 537C414 534 419 535 425 532Q434 529 434 536L430 559Q424 566 407 570Q401 562 409 537Z',420,547,19,27,'51bcfb')
    forme('M409 537Q413 535 425 532Q432 531 432 534Q425 540 410 547Z',v(532,545,'90cffb','59b9fb'),.54)
    forme('M411 539Q411 530 409 521L415 524L416 534L411 535L415 566L409 570Z',h(408,415,'007bdb','24a4ef','80d4f9'),.43)
    lumiere(425,510,14,9,'86cbfc',.48)
    lumiere(544,517,11,15,'6bc5fc',.64)
    forme('M420 565Q427 549 432 535L429 555Q427 561 420 565Z',h(421,433,'60faff','90dbff'),.61)
    ligne('M423 562Q429 551 431 540',v(540,562,'aeedff00','92ecff','53dfff'),1.35)
    forme('M407 540L410 529L419 530L412 536L414 567L407 565Z',v(530,569,'0396ef','3ca2f5','1bb2ff'),.38)
    ligne('M425 505Q431 509 430 523Q428 530 417 532',v(505,532,'0081d4','0584d9','0980d900'),2.1,.69)
    forme('M404 560L416 566L406 574Z','31aff1',.36)
    lumiere(480,499,100,10,'007cd3',.24,.32)
    forme('M462 505L502 500L500 508Q480 505 466 510Z',v(501,509,'209ee5','7ac5ff'),.93)
    forme('M454 502Q459 504 459 511Q470 509 468 509L463 507L464 502Z','1fabf0',.46)
    ligne('M461 509Q469 507 479 506','9fd6fc',1.8,.43)
  })
}
function pontEst(){
  // Ici l'arc prend naissance au milieu du flanc gauche. Le joint
  // horizontal du côté droit finit par un arrondi, sous le dernier bloc.
  const s='M1050 488H1228L1236 604L1212 569Q1198 566 1194 561L1186 549C1183 542 1185 534 1181 526C1169 512 1151 505.3 1133 505.3C1113 505.3 1101 511.5 1088 520.7Q1084 528 1079 532L1076.9 544L1075 558L1068 585L1050 523Z'
  forme(s,v(489,567,'0074c7','048ad9','099ce1','07cafd'))
  masque(s,()=>{
    forme('M1044 491L1063 500L1063 516L1074 531Q1081 543 1056 559H1044Z',v(499,563,'68acf0','8cbdfb','87bffe'))
    forme('M1060 503Q1064 521 1074 530L1082 533L1075 561L1071 567L1075 543Q1077 536 1063 522Z',v(504,552,'0065bb','1689e2','0cb8fc'))
    voussoir('M1062 504L1093 502L1097 514L1085 529Q1081 534 1075 531L1064 520Z',1084,515,22,18)
    forme('M1075 507L1093 504L1097 514L1088 521L1083 525Q1071 526 1075 519Z',gradient(1073,511,1092,525,'70bffd','6cc2fe','3fbcf6'),.85)
    forme('M1063 507L1078 504Q1074 511 1077 523L1083 526Q1075 528 1063 517Z',h(1063,1079,'068fe8','2f9ce9','57bdfa'),.78)
    forme('M1073 531Q1078 534 1081 532L1076 541Z',v(531,541,'1fa5e7','1cc6fa'))
    voussoir('M1095 503L1111 498Q1134 498 1160 499L1159 510L1132 506L1099 515Z',1125,505,42,8,'67bef9')
    voussoir('M1160 510Q1159 498 1169 497L1193 502L1190 524Q1190 532 1184 528Q1174 523 1160 510Z',1173,517,23,17,'5cbbfa')
    forme('M1160 511Q1169 506 1189 512L1191 525Q1187 529 1184 528Z',v(509,528,'61b5f6','5ccaef'),.53)
    voussoir('M1191 518C1192 507 1197 505 1209 508Q1217 509 1214 516L1214 527Q1210 536 1198 531Q1190 528 1191 518Z',1204,520,15,17,'51b6fa')
    forme('M1192 517Q1196 505 1202 509Q1195 522 1201 531Q1192 529 1192 517Z',h(1192,1200,'70cdfe','5bbcf9'),.93)
    // Retour de glace sous le dernier claveau. L'éclat vertical se perd
    // avant la base, contrairement à la facette oblique de l'autre pont.
    voussoir('M1190 537C1193 529 1202 536 1212 535L1218 552L1213 569Q1201 567 1194 562Z',1201,547,20,19,'59bffa')
    forme('M1190 538Q1192 531 1208 536Q1196 540 1195 545L1193 557Z',v(533,552,'a1d3fd','60c5fb'))
    lumiere(1192,527,8,7,'6acefc',.55)
    forme('M1181 525L1187 529Q1191 527 1190 518Q1191 530 1198 533L1190 536L1194 559L1184 544Z',v(527,554,'24abea','07cdfa'),.82)
    ligne('M1160 510Q1179 517 1187 528Q1192 528 1191 521','75d8f8',1.8,.19)
    lumiere(1198,530,16,5,'46bdff',.31)
    ligne('M1160 510L1161 503M1191 524Q1187 513 1196 506',v(502,524,'0073c9','038cdb','018ce900'),1.8,.58)
    forme('M1214 505L1222 504C1212 511 1218 528 1214 532L1209 533Q1215 519 1214 505Z',v(505,533,'0073c9','1997ea','11aff1'),.76)
    forme('M1198 530Q1201 535 1215 528L1215 543Q1211 536 1196 536Z',v(529,541,'00a2f6','0394e4','09b4ea'),.55)
    forme('M1203 568L1207 558L1217 551Q1217 562 1212 569Z','18a4ee',.42)
    ligne('M1190 536L1194 560',v(536,560,'d0effe55','e0fffe','8fffffcc'),2)
    lumiere(1138,499,106,11,'007fc9',.23,.41)
  })
}
function voutes(){
  tablier(397,562)
  tablier(1051,1224)
  pontOuest()
  pontEst()
}
// Chaque profil partage la crête entre la neige et la face de glace.
// Repère local de 60 × 26. Les retombées sont indépendantes du pied.
const profils=[
  ['M.3 13C2 4.5 14 .7 27 .6C40 .2 53 4 59.4 10',
   'C56 16 48 13.7 38 15C24 17 17 14.5 12 18Q6 17 0 14Z',
   'Q62 19 54 23.5Q52 26 21 25.8Q-1 26 .3 13Z'],
  ['M0 10C3 3 14 1 30 .7Q53 .3 60 10',
   'Q56 17 28 15Q13 14 0 11Z',
   'Q62 21 51 24Q30 25.5 9 23Q0 22 0 10Z'],
  ['M.2 11C3 3 17 1 29 .8Q52 .4 59.5 10',
   'C54 12 52 14 41 16Q34 16.3 23 15Q4 15.4 .2 11Z',
   'Q62 23 51 24.5Q37 27 9 24Q-2 23 .2 11Z'],
  ['M.7 10Q2 1 19 1L41 .4Q56 1 59.7 8.7',
   'C54 9.5 50 9.3 44 10.1C33 10.7 30 12.9 20 12.4Q1 12.5 .7 10Z',
   'C62 19 57 23 39 24.6C11 27.1 -.9 26 .7 10Z'],
  ['M.4 11Q7 .6 25 .5C39 -.5 54 1 59.5 10.6',
   'C58 13.1 47 11.6 36 12L13 12Q8 11 7 14Q3 13 .4 11Z',
   'Q61 21 54 23L20 25C3 26 -1 22 .4 11Z'],
  ['M.6 10Q7 1 24 .6C39 .4 56 .2 59.5 12',
   'Q57 15 52 11.2C38 12 23 11 7 10.5Q2 11 .6 10Z',
   'C64 26 46 27 21 24.4C4 22 -.3 19 .6 10Z']
]

function chaperon(x,y,l,b,i){
  const arriere=i<3
  const [sommet,levre,base]=profils[i]
  const contour=sommet+base
  poser(x,y,l/60,()=>{
    // L'ombre va sur la piste à l'arrière et sur les voussoirs à l'avant.
    poser(0,arriere?1.1:1.35,1,()=>{
      ligne(contour,arriere?'0c8bed':'0068c3',2.1,arriere?.22:.44)
      forme(contour,arriere?'0386f2':'0379c1',arriere?.19:.51)
    })
    forme(contour,arriere?v(9,26,'b0d7fa','8ad3fe','9ae4fe'):v(10,26,'7ec1f7','7ec6fa','72bdf8'))
    masque(contour,()=>{
      if(i===0||i===3){
        forme('M-3 9H12Q3 22 8 26L-4 23Z',v(10,23,'ebefff','99d5fb'),.65)
        forme('M30 27L61 13V25Z',v(13,25,'c3e4ff','60b9fa'),.58)
      }else if(i===1||i===4){
        lumiere(6,12,10,7,'eff3ff',.4)
        lumiere(34,24,32,8,arriere?'9efffc':'9bdafe',.43)
      }else{
        forme('M42 25Q59 20 63 13V26Z','31aff8',.52)
        forme('M47 11L59 5L62 13L56 17Z',h(49,60,'b1d6fd','d3ebff'),.84)
        lumiere(8,12,15,12,'d0e7fd',.51)
      }
      ligne(contour,v(10,25,'d7f0ff','64bcf6',arriere?'90e6fb':'51b4fa'),1.64,.34)
    })
    const neige=sommet+levre
    forme(neige,gradient(0,7,40,13,'fffcf2','fbefeb',arriere?'eae7f7':'e5edfc'))
    masque(neige,()=>{
      forme('M0 16Q17 4 24 6Q43 1 62 8V18Z',v(3,14,'dedff4','e7ecfa','f7f3f9'),arriere?.44:.64)
      if(i===4||i===1)lumiere(34,10,25,11,'e2f1ff',.57)
      if(i===3||i===0)lumiere(24,12,17,5,'fff4f1',.62)
      if(i===5||i===2)lumiere(48,9,14,9,'fff6f0',.46)
      ligne(sommet,v(0,11,'fffef9','fdfdff','fcfbff'),3.1,.94)
      ligne(neige,'fffefb',1.45,.42)
    })
  },b/26)
}
function couronnements(){
  const jointsArriere=[455,508,1110,1161]
  for(const [x,y,w] of [[406,445,157],[1051,444,169]]){
    lumiere(x+.5*w,y+2,w*.56,6,'0387f5',.44,.55)
    lumiere(x+.5*w,490,w*.62,10,'107bc9',.36,.49)
    // La lèvre claire vient mourir entre les blocs, derrière la neige.
    const u=x+6, fin=x+w-11
    forme('M'+u+' 484Q'+(u+3)+' 479 '+(u+18)+' 479H'+(fin-17)+'Q'+fin+' 479 '+fin+' 485L'+fin+' 489H'+u+'Z',v(479,489,'ceeffd','c1f3fc','78c6f9'))
    lumiere(x+.5*w,444,w*.49,3.8,'baffff',.73,.65)
    lumiere(x+.16*w,y+2,29,4,'0084fd',.43,.49)
    lumiere(x+.84*w,y+3,33,5,'0586ed',.48,.46)
  }
  for(const x of jointsArriere)
    forme([[x-5,432],[x+5,432],[x+5,440.4],[x-5,440.4]],v(432,441,'0374d0','0069d7','71b1f8'))
  lumiere(411,499,41,11,'0873d7',.36,.4)
  lumiere(551,502,26,10,'0484d9',.43,.44)
  lumiere(1073,499,40,13,'006de3',.37,.52)
  lumiere(1217,498,29,11,'0476db',.46,.44)
  for(const pierre of [
    [405.6,425.3,50.7,20.45,0],[455.5,426.35,52.45,19.2,1],[506.5,426.35,57.8,19.5,2],
    [1050.9,424.55,59.7,20.7,0],[1109.85,426.5,52.4,18.05,1],[1161.25,425.76,60.4,20.2,2],
    [396.25,480.45,56.65,26.1,3],[452,480.1,54.7,22.64,4],[506.25,479.35,58.55,27.1,5],
    [1050.05,479.35,59.75,25.9,3],[1109.5,479.28,60.65,22.9,4],[1170,479.35,60.2,27.1,5]
  ])chaperon(...pierre)
  for(const x of jointsArriere)
    forme([[x-1,440],[x,433],[x+2.6,440]],h(x-1,x+2,'88cdf8','117edf','53b0f4'),.70)
}

function sapin(x,y,w,b){
  // Repère du sapin arrière. Profil continu au couchant, cassé à droite.
  poser(x,y,w/99,()=>{
    forme('M-9 87H11V114L-10 119Z',h(-9,11,'024281','003469','054479'))
    forme('M-40 96L-30 65L-7 32Q8 31 18 42L47 91L33 103L-29 102Z',v(43,106,'00244e','014777','003965'))
    forme('M-13 59Q-27 79 -45 94C-63 116 -22 106 -7 95L6 62Z',gradient(-8,72,-44,108,'003059','015585','047e96'))
    forme('M-1 67Q-19 87 -31 101Q-33 113 -6 106L12 87L19 64Z',gradient(1,63,-11,110,'002f59','014c82','016390'))
    forme('M18 57C17 85 51 84 47 102C42 106 23 104 9 91Z',h(8,47,'00446f','015884','04718c'))
    forme('M-3 62Q-4 108 16 107Q39 108 22 80L12 66Z',v(68,107,'003661','005182','015d8d'))
    function bonnet(s,haut,bas,rayon){
      poser(0,2,1,()=>forme(s,'002a5b',.42))
      forme(s,gradient(-13,haut,-3,bas,'dbe7fd','a6ceff','b9dafe','91c2f9'))
      masque(s,()=>{
        lumiere(17,haut+19,30,26,'d7e8ff',.61)
        forme(rayon,h(-35,3,'fff9da','fff1db','fff6f5'))
        ligne(s,v(haut,bas,'fff9f3','eef4ff','cae7ff','76adf7'),3.1,.96)
      })
    }
    bonnet('M-45 78C-48 69 -29 59 -15 52Q-4 43 2 45C14 47 47 59 50 72C51 80 38 79 31 74C27 86 13 78 7 73C-8 64 -11 82 -28 81Q-43 84 -45 78Z',45,82,
      'M-51 88V36H14C-8 51 -18 50 -30 67Q-39 79 -51 88Z')
    forme('M-30 90Q-13 68 0 74Q-12 81 -19 101Z',v(79,106,'002e58','106493'),.37)
    forme('M4 78Q12 92 25 96L19 82Z',v(77,101,'003867','196090'),.6)
    forme('M-4 33L-23 45Q-36 58 -27 58Q-22 57 -20 56C-24 67 -8 52 -2 48C12 36 36 68 23 47L12 32Z',h(-29,24,'067188','064575','00315b','005086'))
    forme('M-10 48Q3 30 13 48L12 52Q3 47 -10 54Z',v(37,54,'00284c','03507c'))
    bonnet('M-34 40C-33 34 -24 31 -16 19C-10 10 -9 0 -1 0C8 -1 7 11 19 21C24 26 34 31 31 38C28 43 23 38 18 38Q7 38 2 32C-5 24 -8 41 -21 40Q-35 47 -34 40Z',0,43,
      'M-39 48V-5H9C-8 0 3 14 -14 24C-21 34 -33 42 -39 48Z')
  },b/119)
}
function pins(){
  forme('M78 324Q112 300 164 299L221 292L180 309L123 334Q65 341 78 324Z',h(82,179,'589bf5','94bafb','a3c6ff'),.78)
  ovale(180,293,39,9,'4585df',.44)
  ovale(251,315,47,12,'5597ee',.39)
  ovale(252,314,35,10,'226ad6',.26)
  ovale(119,321,37,8,'205dbb',.5)
  forme('M1296 255Q1305 237 1344 226L1411 208L1418 219L1356 245Q1310 259 1296 255Z','487ed6',.62)
  // Les deux sapins éloignés passent derrière la même congère.
  masque('M1280 252C1328 255 1351 243 1387 226Q1427 214 1461 216V120H1280Z',()=>{
    sapin(1405,145,85,91)
    sapin(1336,165,80,87)
  })
  sapin(178,184,99,117)
  sapin(118,239,80,92)
  sapin(252,241,78,82)
}

const kx=1672/855,ky=941/481
function losanges(p){
  // Pas régulier le long de la courbe dans le repère du plan. Suspendre
  // le semis aux chevrons et aux deux seuils.
  let a,b,deja=0
  function avancer(x,y){
    if(a!==undefined){
      deja+=Math.hypot(x-a,y-b)
      if(deja>=11.4){
        deja-=11.4
        const distance=Math.min(...p.fleches.map(([u,t])=>Math.hypot(x-u,y-t)))
        if(x>78&&x<749&&distance>11){
          // La lumière diffuse du tablier estompe les marques près des flèches.
          const k=Math.min(1,.54+distance/115)
          const intensite=Math.min(.48,(distance-10)*.008)
          forme([[x-1.6*k,y],[x,y-1.38*k],[x+1.6*k,y],[x,y+1.38*k]],'aff2ff',intensite)
        }
      }
    }
    a=x;b=y
  }
  for(const [_,type,coords] of p.piste.matchAll(/([MLC])([^MLC]+)/g)){
    const c=coords.trim().split(/[ ,]+/).map(Number)
    if(type==='M'){avancer(...c);continue}
    const x=a,y=b
    for(let i=1;i<=200;i++){
      const t=i/200,u=1-t
      const val=(v,n)=>type==='L'?v*u+c[n]*t:v*u*u*u+3*c[n]*u*u*t+3*c[n+2]*u*t*t+c[n+4]*t*t*t
      avancer(val(x,0),val(y,1))
    }
  }
}
function piste(p){
  poser(0,0,kx,()=>{
    ruban(p,[[3.15,5.25,'4ba6f9',.66],[.55,5.3,'99ddff'],[.52,4.7,'c6ffff'],[.55,-.9,k=>v(165/k,304/k,'1aa5fe','22a6fe','24aaff')]])
    losanges(p)
    for(const [x,y,a] of p.fleches)poser(x,y,1,()=>{
      forme('M-3.65 -3.45L-1.60 -5.7L4.15 -.60L-1.50 4.32L-3.52 2.42L-.04 -.54Z','fffefe')
    },1,a*Math.PI/180)
  },ky)
}

function spirale(){
  ovale(-9,-5,59,15,'559bef',.56)
  ovale(-11,-3,47,14,'3a69c5',.5)
  lumiere(13,-52,65,84,'ffd374',.85)
  poser(19,-9,-.812,portail,.956,.075)
  lumiere(-2,1,69,20,'6992ff',.69,.36)
  lumiere(17,-48,42,57,'ff85bd',.14,.28)
  lumiere(38,-26,45,38,'fff295',.38)
  lumiere(-22,-55,19,66,'86aefe',.46)
  // Reprendre l’éclat de la spirale sur les joints des pavés de glace.
  forme('M-29 -44L-15 -39L-7 -26L-4 -28L8 -14L-4 -19L-15 -33L-33 -36Z','ffa07c',.58)
  forme('M-14 -104Q13 -133 34 -113Q17 -119 5 -103Z',h(-14,38,'ed9fa9','ffc250','ffdeb0'))
  ligne('M-25 -78L-11 -75L-5 -81M-31 -66L-20 -66Q-14 -65 -13 -61M-37 -21L-20 -18L-4 -24M-16 -96L0 -93L8 -106M-14 -43L-11 -43','ffa885',1.8,.85)
  forme('M-22 -13L-8 -21L14 -15L4 -7L9 8L-26 3Z',v(-22,8,'ef92d2','7483eb','3c56cf'))
  forme('M-14 -5L-6 -12L9 -11Q24 -10 28 -3L19 0Q-1 0 -14 -5Z',h(-9,33,'f9a4d6','ffb07d','ffd589'))
  forme('M-16 -5L8 0L26 -4L25 5Q15 12 3 12L-17 8Z',h(-16,23,'524fd1','8076ef','7950c9'))
  ligne('M2 -91Q28 -129 48 -96M-3 -83C-15 -25 22 3 48 -43M9 -74Q33 -116 42 -87M9 -39Q19 -21 29 -41M15 -65Q29 -85 28 -65','fff0b0',1.8,.83)
  for(const [x,y] of [[6,-102],[32,-90],[-4,-79],[34,-53],[16,-50],[44,-76],[-3,-51],[6,-36],[15,-24]]){
    lumiere(x,y,6,6,'fff982',.89)
    ovale(x,y,1.3,1.8,'fffff1')
  }
  lumiere(36,-66,30,51,'ffcd55',.25)
  lumiere(-34,-20,38,32,'5771fd',.43)
}
function village(){
  masque('M-74 -68H170V8L48 13L20 0L-84 -12Z',()=>{
    ovale(37,-16,95,30,'4189de',.38)
    ovale(43,-11,82,22,'4c78c8',.48)
  })
  forme('M-51 -23L-18 -62L73 -68L112 -25L76 0H-1Z','256b73')
  poser(68,-140,.92,()=>poser(-348,-563,1,fanion))
  poser(97,-90,.93,()=>poser(-392,-616,1,tour))
  aile(-28,-28,.83)
  poser(-29,-98,.84,()=>poser(-249,-607,1,antenne))
  poser(37,-126,.8,()=>poser(-315.5,-574.5,1,verriere))
  aile(79,-6,.90)
  poser(0,0,-.8,()=>poser(-331,-726,1,entree),.8)
  lumiere(5,-9,45,35,'fff39a',.54)
  lumiere(63,-51,48,38,'10e7fb',.23)
  ligne('M-28 -16Q-29 -57 14 -37Q28 -30 29 -3M-12 -69Q-3 -103 26 -105M50 -106Q83 -94 83 -59M-42 -86Q-32 -81 -12 -109M70 -135Q82 -142 112 -135L123 -137','fffeed',1.5)
  ligne('M-27 -70L-16 -66M28 -112Q38 -108 50 -112M79 -58Q81 -54 88 -56M-29 -66L-35 -69','6affff',1.9)
  for(const [x,y,w] of [[-25,-83,3],[-38,-88,2],[5,-83,3],[16,-94,4],[33,-126,2],[32,-128,3],[65,-142,2],[72,-87,2],[11,-59,3],[44,-47,2],[70,-41,2],[67,-16,3],[86,-19,2],[-29,-43,3],[38,-62,1.5]]){
    lumiere(x,y,3*w,3*w,'fffda2',.67)
    ovale(x,y,w*.78,w,'fffef3')
  }
  for(const [x,y,s] of [[-14,-46,6],[12,-53,7],[20,-51,9],[51,-51,12],[57,-56,6],[79,-51,5],[109,-44,7]]){
    forme([[x-s,y],[x,y-s],[x+s,y],[x,y+s*.43]],v(y-s,y+s,'79f05e','188a71'))
  }
  lumiere(1,-8,17,24,'fff79b',.82,.33)
  lumiere(-27,-103,21,17,'ffea8b',.46)
  for(const [x,y,w,b] of [[43,3,14,9],[56,0,12,8],[37,8,7,5],[-42,-17,13,6],[-29,-15,9,7],[105,-35,7,5]]){
    poser(x,y,w,()=>{
      forme('M-1 .6Q-.93 -.52 -.04 -1Q.79 -.94 1 .68L.45 1H-.91Z',h(-1,1,'fff1d2','c1dcfd','7db7f7'))
      forme('M-1 .65L0 -1L.44 -.63L.09 .78Z','ffe3cf',.73)
    },b)
  }
}
module.exports={pins,voutes,couronnements,piste,spirale,village}
