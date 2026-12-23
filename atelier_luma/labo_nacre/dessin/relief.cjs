const {forme,ligne,v,h,gradient,ovale,lumiere,masque,groupe}=require('../../commun/pinceaux.cjs')

// Galets taillés en trois valeurs, éclairés depuis le haut gauche.
function galet(x,y,w,b,miroir=1){
  groupe(c=>{
    c.translate(x,y)
    c.scale(w/100*miroir,b/60)
    ovale(6,-6,57,9,'152baf',.73)
    const p='M-50 -4Q-33 -61 11 -60C35 -60 49 -35 51 -5Q32 3 -2 1Q-42 1 -50 -4Z'
    forme(p,gradient(-42,-55,19,3,'cec5fe','a19bf6','6a6ee2'))
    masque(p,()=>{
      forme('M-42 6C-18 -14 -31 -39 7 -57L44 -68 70 15Z',v(-55,-7,'b3abfd','8c8cf2'))
      forme('M-7 6C-3 -31 17 -38 35 -45Q49 -52 55 -16L52 3Z',h(-6,56,'5c61db','3b48c7'))
      forme('M-42 -23Q-18 -44 9 -32Q-9 -24 -15 5L-63 7Z','7473df',.27)
      forme('M35 -46Q25 -32 32 0H63L57 -48Z','363dbe',.15)
      lumiere(-27,-50,41,24,'eee1ff',.4)
    })
  })
}
function cratere(x,y,w,b,k=1){
  groupe(c=>{
    c.translate(x,y)
    c.scale(w/100,b/50)
    const p=`M-49 -4 Q-47 -21 -15 -25 Q33 -29 48 -8 L${51+k*16} ${8+18*k} Q${65+k*12} ${22+16*k} 31 ${26+15*k} Q-25 ${34+16*k} ${-(56+k*12)} ${17+19*k} Q-78 ${13+12*k} -49 -4Z`
    forme(p,h(-55,64,'d0c2ff','a39af9','817fef','525bd6'))
    masque(p,()=>{
      forme('M4 13L-23 60H50L29 14Z',v(16,54,'928deb','5660d6'),.53)
      forme('M37 1L58 29 78 19 52 -6Z','414fc8',.48)
      lumiere(-46,10,49,32,'e1cfff',.46)
    })
    ovale(0,0,50,25,v(-22,21,'d1c2ff','dbd2ff','b6acf8'))
    ovale(0,-1,36.9,17.7,h(-33,34,'303ec6','444dcd','5156cc'))
    forme('M-18 14Q-1 0 15 1Q26 1 32 8C22 16 1 20 -18 14',v(0,18,'5c62da','6768dc'))
    ligne('M-37 0C-37 -15 -1 -26 26 -13Q37 -9 37 -1','f8e5ff',1,.56)
  })
}
const falaise='M200 274L226 218Q286 176 410 167L737 159Q781 162 784 184Q789 238 808 252C754 293 685 267 633 276C544 288 441 275 348 272Q247 285 200 274Z'
const corniche='M225 219Q229 206 290 194Q331 183 393 179C415 142 530 155 598 156Q743 146 774 167C823 201 635 196 572 195C505 193 451 206 397 209C321 214 224 246 225 219Z'

function haut(){
  // La maison et le banc partagent une même table, surélevée à l'arrière.
  forme(falaise,h(210,801,'5964d7','4953cd','3c4ac9','2636ab'))
  forme(corniche,gradient(397,158,400,226,'b6b1fb','9e98f3','b7abfb'))
  forme('M449 161C502 148 556 162 644 155Q740 149 773 166C813 190 671 196 604 195C539 193 485 188 449 176Z',v(150,198,'978ef1','bab1fa','cdc4fd'))
  lumiere(566,178,134,25,'f5d6e8',.84)
  lumiere(306,207,75,17,'e6d3ff',.51)
  ovale(274,210,13,5,'787ee5',.32)
  ovale(175,262,18.5,6.6,v(255,268,'3842c1','505cdc'))
  galet(874,187,101,63)

  // À droite, la berge part de la crête et s'abaisse en deux paliers.
  forme(`M872 214Q916 202 1035 201L1208 193 1410 221 1501 245Q1398 273 1326 335Q1300 370 1189 325Q1138 301 1048 288Q1009 284 983 268L864 262 850 244Z`,gradient(891,199,1273,328,'6166da','3446c7','3544c1','3e4bce'))
  forme('M872 215Q881 199 979 197C1078 196 1088 172 1175 181L1301 190Q1347 214 1410 224C1456 235 1517 222 1558 243C1467 237 1462 283 1377 296C1310 308 1265 299 1275 280C1278 256 1206 255 1153 234C1080 206 978 239 890 224Q874 221 872 215Z',gradient(957,204,1203,282,'bfb5fc','a8a4fa','8187f1'))
  forme('M1015 211Q1120 175 1198 190L1260 216C1284 244 1377 252 1441 233Q1430 253 1375 269C1308 284 1215 248 1169 236Q1089 210 1015 211Z',h(1026,1302,'a89ffa','999af7','8087f1'),.58)
  cratere(1247,179,138.4,52,1.03)
  forme('M1155 209Q1163 230 1231 226Q1240 217 1218 209Z','bdb4fc',.61)
  ovale(1294.5,234,24.5,7.3,'3949ca')
  galet(982,203,70,45)
  galet(1229,221,24,14)
  galet(1196,481,101,56)
  galet(671,523,106,62)
  galet(56,421,55,25)
  galet(73,413,44,33)
  cratere(210,485,101,44,.68)
  cratere(421,573,72,32,.78)
  cratere(1399,514,86,39,.33)
  ovale(1138,540,19,6.3,'394bcd')
  ovale(537,316,15,5.3,'465ad3',.48)
  ovale(260,544,16,6.3,'767be3',.54)
  galet(1517,652,74,42)
  galet(1253,712,54,23)
}
module.exports={haut,galet,cratere,falaise,corniche}
