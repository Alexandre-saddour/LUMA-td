// La forêt de givre. Repère du grand sapin, cime (0,0), pied (0,293).
// Chaque étage garde un dessin propre même quand la neige couvre ses rameaux.
const {poser,forme,ligne,lumiere,gradient,v,h,masque,serie}=require('./glace.cjs')

function rameau(s,x,y,u,t,reflet=false){
  const couleur=reflet
    ?gradient(x,y,u,t,'003163','034e75','03658b','08778b')
    :gradient(x,y,u,t,'002851','013e76','02568e','02679c')
  forme(s,couleur)
  masque(s,()=>{
    // Le reflet rasant ne touche que les extrémités exposées au couchant.
    if(reflet) lumiere(u-5,t-14,21,24,'a7ce77',.43)
    lumiere(u,t-2,46,13,'0289a1',.21)
    ligne(s,v(y,t,'002c5700','002957','00346a'),3,.13)
  })
}
function bonnet(s,haut,bas,gauche,reflet,liseré){
  // L'ombre glisse sur les aiguilles juste sous la retombée du bonnet.
  poser(0,2,1,()=>forme(s,'00295a',.24))
  forme(s,v(haut,bas,'d6dcfa','a7c7f5','bed6fc','a7ccfb'))
  masque(s,()=>{
    lumiere(gauche+29,bas-29,81,62,'ffe1dc',.68)
    lumiere(63,haut+19,68,31,'dae3ff',.8)
    lumiere(44,bas-17,47,22,'98c7f9',.48)
    forme(reflet,gradient(gauche,bas-30,4,haut+35,'fff8d5','ffedd7','ffe5d9','e9eaff'))
    forme(liseré,v(haut,bas,'fffcf0','fff4e8','f8f6ff'),.86)
    ligne(s,v(haut,bas,'fffbe3','ffece4','f2f6ff','daebff'),2.6,.47)
  })
}

function branchesBasses(){
  forme('M-90 231Q-51 176 -15 157Q57 164 93 227L55 256L-35 257Z','003562')
  rameau('M29 170C49 195 82 206 108 243C130 278 74 264 50 237Q33 226 29 170Z',25,172,99,259)
  rameau('M37 181Q72 197 99 230Q75 225 48 212Z',30,179,93,226)
  rameau('M-41 175C-66 207 -105 221 -115 253C-122 273 -84 261 -60 238Z',-41,177,-115,251,true)
  rameau('M-20 174C-36 213 -77 213 -91 260C-99 288 -42 270 -16 247Q12 216 12 183Z',-20,198,-80,277)
  forme('M-57 218Q-81 225 -91 258Q-91 270 -87 271Q-75 239 -57 218Z',gradient(-81,243,-73,271,'77c58a','04899e'),.44)
  rameau('M-8 180C-5 217 -33 240 -24 266C-15 290 15 267 15 237L15 187Z',-6,184,-8,275)
  rameau('M13 186C-9 216 14 259 44 271C82 287 65 235 47 217Q38 202 13 186Z',10,195,51,272)
  bonnet('M-121 226C-127 207 -85 176 -52 160C-27 145 -8 146 16 153C40 160 87 169 111 194C131 215 122 227 85 213C90 227 70 232 46 214C17 191 16 235 -23 241C-42 244 -50 235 -52 226C-55 211 -74 233 -86 235C-94 236 -99 232 -93 224C-105 230 -117 233 -121 226Z',152,241,-122,
    'M-130 207L-46 127L15 145C-13 169 -32 168 -45 182C-72 190 -92 226 -98 245L-91 214L-130 235Z',
    'M38 163C87 177 126 197 121 219Q107 197 78 184Z')
  forme('M-51 227Q-34 183 -5 172C-24 199 -44 199 -51 227Z',v(176,228,'ffffff00','e3edff'),.37)
}
function branchesHautes(){
  forme('M-71 148Q-56 116 -5 85L62 136L33 161Q6 156 -9 167Z','003461')
  rameau('M5 95Q50 93 73 125C92 148 45 150 28 135Z',0,97,68,142)
  rameau('M-6 115C6 163 41 164 69 179C97 188 70 133 20 112Z',-4,106,65,182)
  rameau('M11 108C24 130 44 131 44 161C28 157 2 153 3 126Z',3,113,36,162)
  rameau('M-25 100Q-65 129 -88 167C-101 189 -52 157 -32 141Z',-25,97,-82,172,true)
  rameau('M-11 110Q-49 124 -73 176C-82 199 -44 185 -28 169Z',-18,122,-69,182,true)
  rameau('M-2 113C-13 144 -48 171 -38 187Q-27 203 -5 180Q11 167 15 126Z',-6,124,-29,193)
  bonnet('M-89 143C-86 125 -59 102 -28 97Q-7 81 20 88C44 91 86 110 78 124C73 134 54 124 48 124C49 136 32 132 22 126C5 116 6 140 -22 150C-37 156 -50 154 -45 140C-57 145 -89 158 -89 143Z',86,154,-89,
    'M-88 159L-95 115L-14 76L22 87C9 94 -7 98 -24 121C-34 134 -40 131 -45 146L-45 140Z',
    'M10 80C35 88 68 111 79 124L84 111Z')
}
function cime(){
  forme('M-34 75L-4 40Q23 50 42 100Q16 84 -12 97Z','014878')
  rameau('M-7 41Q-41 75 -61 99C-75 119 -47 106 -37 96Q-22 81 -7 41Z',-5,56,-61,103,true)
  rameau('M-1 48Q-39 73 -48 105C-53 126 -21 111 -11 91Z',0,51,-45,109,true)
  rameau('M-3 49C21 79 31 97 55 94C78 92 33 67 21 47Z',2,45,56,93)
  rameau('M-5 46Q2 79 42 96Q30 72 26 56Z',0,57,38,103)
  rameau('M3 42Q-8 71 -17 94C-23 120 18 105 13 73Z',-6,54,1,112)
  bonnet('M-72 86C-75 74 -54 67 -43 53C-17 25 -17 0 0 0C11 -1 16 17 26 28C34 39 53 47 51 59Q49 67 33 61C34 69 23 67 11 57C0 49 1 61 -10 73Q-18 83 -30 81Q-35 80 -33 75C-45 86 -68 97 -72 86Z',0,91,-72,
    'M-78 93V-5H22C-1 5 -6 15 2 34Q-1 32 -21 55C-2 48 -22 73 -37 84L-32 73Q-50 86 -78 93Z',
    'M-72 81C-48 61 -33 46 -20 20Q0 -17 18 15Q4 -1 -5 10C-18 23 -18 50 -72 81ZM16 14Q27 44 54 59V30Z')
}

function sapin(x,y,largeur,taille,petit=false){
  const k=largeur/244
  poser(x,y,k,()=>{
    forme('M-22 220H27V282Q5 286 -12 293Q-25 290 -24 277Z',gradient(-18,285,13,249,'064884','01376e','002352'))
    branchesBasses()
    if(petit) poser(0,0,1.08,cime,1.68)
    else { branchesHautes(); cime() }
  },taille/293)
}

// La même crête coupe le bas des arbres et reçoit la lumière sur son versant.
const crete='M902 220C982 211 1042 263 1117 246Q1113 263 1122 261C1209 222 1244 212 1302 218C1362 222 1359 192 1424 174Q1507 151 1559 159'
function bois(){
  masque(crete+'V0H902Z',()=>{
    for (const [x,y,k] of [[978,171,.47],[1443,135,.4],[1388,111,.53]]){
      poser(x,y,k,()=>{
        forme('M-10 14L-38 62L-27 57L-58 108L-41 103L-76 169H80L45 101L62 108L30 58L36 66L10 15Z',v(10,160,'3984d8','1661ae'))
        for(let i=2;i>=0;i--)poser(0,i*47,1+.54*i,()=>{
          forme('M-33 58C-27 47 -14 28 -7 7Q0 -7 6 7Q15 35 32 57Q41 72 8 51Q2 42 -6 51Q-40 75 -33 58Z',h(-35,35,'ffe6d9','abcafd','77b4fc'),x===1443?.48:.93)
        })
      })
    }
    serie(sapin,[[1050,125,108,144],[1318,97,111,135],[1118,93,136,172],[1216,52,162,210]])
  })
}
function premierPlan(){
  // Les ombres se rencontrent, les pieds des petits arbres restent distincts.
  forme('M59 711Q113 666 264 692C376 690 417 731 476 753Q502 766 419 768L367 789Q225 795 128 730Z',gradient(210,686,245,783,'397eef','64a0fc','adcafb'),.8)
  forme('M126 725Q159 701 217 704C298 702 309 728 383 728C332 733 287 730 251 749Q198 728 126 725Z',h(147,362,'327eea','4c93f6','90bafb'))
  forme('M323 739Q350 717 382 728L433 752Q398 761 323 739Z',h(350,430,'3986ef','75affb'))
  forme('M225 781Q268 765 339 782Q308 801 266 791Z',h(242,332,'80acfa','4189f1','88b4fa'))
  serie(sapin,[[267,530,121,153],[364,600,130,148],[152,440,244,293],[276,669,117,123,true]])
  forme('M1474 702Q1518 669 1570 689C1598 702 1539 703 1529 710Q1501 722 1474 702Z',v(683,714,'3381ed','8ac1fd'))
  sapin(1525,584,100,111,true)
  forme('M1478 703Q1499 676 1531 694Q1499 710 1478 703Z',h(1478,1525,'fff1e0','d9e3ff','a6cdfd'))
}
module.exports={sapin,bois,premierPlan,crete}
