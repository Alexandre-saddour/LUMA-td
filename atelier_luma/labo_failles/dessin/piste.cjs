const {ligne,forme,v,lumiere,flou} = require('../../commun/pinceaux.cjs')
const peindrePiste = require('../../commun/piste.cjs')

// Dans ce labo la faille est verticale au franchissement, et la piste
// horizontale. Les deux lèvres sont construites autour des mêmes virages.
function geometrie({gauche:g,droite:d,bas:y}) {
  const haut=`M217 442H351 C376 442 391 431 391 410V361
    C391 318 430 288 481 288H${g-64} C${g-14} 288 ${g+27} 319 ${g+27} 359
    V${y-49} C${g+27} ${y-30} ${g+40} ${y-21} ${g+62} ${y-21}
    H${d-62} C${d-41} ${y-21} ${d-27} ${y-30} ${d-27} ${y-49}
    V359 C${d-27} 319 ${d+12} 288 ${d+62} 288H1190
    C1241 288 1279 318 1279 360V410C1279 431 1295 442 1318 442H1414`
  const bas=`M1417 486H1315 C1263 486 1225 456 1225 410V360
    C1225 343 1212 332 1190 332H${d+62} C${d+41} 332 ${d+27} 343 ${d+27} 360
    V${y-49} C${d+27} ${y-5} ${d-13} ${y+22} ${d-62} ${y+22}
    H${g+62} C${g+13} ${y+22} ${g-27} ${y-5} ${g-27} ${y-49}
    V360 C${g-27} 343 ${g-41} 332 ${g-64} 332H480
    C458 332 446 342 446 360V410 C446 455 406 486 354 486H217`
  const trace=haut+'C1458 442 1458 486 1417 486'+bas.slice(bas.indexOf('H'))+'Z'
  const marques=[
    [279,464,0],[344,464,0],[374,462,-10],[400,452,-33],[415,431,-68],[418,379,-90],[418,355,-84],[430,332,-51],[452,317,-22],
    [g-29,317,27],[g-8,336,59],[g,360,87],[g,384,90],
    [g+12,y-24,52],[g+29,y-8,28],[g+57,y,3],
    [d-6,y-30,-61],[d,y-54,-90],[d,380,90],[d,356,96],
    [d+38,314,-20],[d+65,310,0],[1195,310,0],[1221,318,27],[1245,338,59],[1252,385,90],[1252,410,90],[1257,434,68],[1273,451,32],[1332,465,0],[1363,465,0]
  ]
  const fleches=[[313,464,0],[418,404,-90],[481,310,0],[g-57,310,0],[g,408,90],[g,y-48,90],
    [d-23,y-8,-36],[d,453,-90],[d+10,334,-47],[1135,310,0],[1252,360,90],[1302,463,12]]
  // Redistribuer les tirets dans les lignes droites, sans en superposer
  // aux flèches lorsque le virage remonte.
  function remplir(a,b,fixe,vertical=false,fleche=-1){
    const n=Math.max(1,Math.round((b-a)/(vertical?24.5:30.5)))
    for(let i=1;i<n;i++){
      const u=a+(b-a)*i/n
      const cible=i===fleche?fleches:marques
      cible.push(vertical?[fixe,u,90]:[u,fixe,0])
    }
  }
  remplir(481,g-57,310)
  remplir(408,y-48,g,true)
  remplir(g+65,d-23,y,false,2)
  remplir(380,453,d,true)
  remplir(453,y-54,d,true)
  remplir(d+65,1135,310)
  remplir(1135,1195,310)
  return {haut,bas,trace,marques,fleches}
}

function piste(plan){
  const {haut,bas,trace,marques,fleches}=geometrie(plan)
  const {gauche:g,droite:d,bas:y}=plan
  // Les reflets de la chaussée ne doivent pas rester sur le sol nu.
  // La chaussée reste inchangée. À l’intérieur du coude, une transition
  // douce relie la paroi en retrait au bord peint.
  lumiere(1293,430,33,13,'354c95',.48)
  lumiere(376,425,35,14,'384c94',.46)
  const refletEst='M1216 409C1217 447 1224 457 1268 486'
  flou(2.4,()=>ligne(refletEst,'98a6ee',5.1,.27))
  ligne(refletEst,v(423,469,'7a90e000','91a3ee','a1a8ef00'),1.39,.51)
  const refletOuest='M453 406Q456 466 381 489'
  flou(2,()=>ligne(refletOuest,'859ede',3.5,.19))
  ligne(refletOuest,v(422,486,'7a90e000','989cde','eab2ce00'),1.16,.65)
  // Les talus rentrent sous les bords aux deux extrémités.
  const ombre=`M251 454H349C380 454 393 436 393 410Q394 385 383 361
    C383 316 424 275 483 275L613 276 Q${g+18} 278 ${g+35} 347
    L${g+26} 363 L${g+18} ${y-49} Q${g+18} ${y} ${g+62} ${y} H${d-62} Q${d-15} ${y} ${d-15} ${y-49} L${d-37} 356
    C${d-37} 309 ${d+14} 274 ${d+68} 276 H1195
    C1245 276 1299 313 1290 360 Q1276 399 1278 412 Q1281 451 1323 452H1340`
  ligne(ombre,v(275,404,'152052','152052','15205200'),3,.75)
  ligne(ombre,v(272,398,'627cc7','253361','4453a1','ff786500'),1.1,.97)
  forme(ombre+'L1339 461 1254 451 1253 320 1172 307 1050 311 '+d+' 350 '+d+' '+y+' '+g+' '+y+' '+g+' 365 '+(g-43)+' 307 477 308 422 332 414 431 369 465 256 448Z',v(275,422,'1e2b63','394d91','24316b00'),.8)
  ligne(haut,'0f1948',12,.49)
  ligne(bas,'121948',9,.61)
  peindrePiste(trace,marques,fleches,()=>{
    forme(trace,v(290,596,'ff947c','fd8c7c','fe9b7f','ff8f78'),.47)
    lumiere(449,320,154,149,'ffbc8f',.62)
    lumiere(473,405,159,99,'fb785c',.48)
    lumiere(g,397,95,88,'ffb990',.74)
    lumiere(g,430,62,81,'ffb27b',.36)
    lumiere(g,y-71,99,66,'ff706a',.54)
    lumiere(d,401,144,88,'ff8878',.79)
    lumiere(d+58,308,113,68,'ffb789',.46)
    lumiere(d,y-24,83,68,'ffbb87',.73)
    lumiere(831,y,118,49,'ffc07d',.8,.23)
    lumiere(1260,352,123,91,'ff685d',.52)
    lumiere(1319,458,136,68,'ffb188',.78)
    lumiere(418,425,66,90,'ffb077',.34)
    lumiere(959,519,97,51,'fc8552',.14)
    lumiere(330,474,103,54,'ffa478',.59)
    flou(3.1,()=>ligne(haut,'be3045',5,.31))
    flou(3,()=>ligne(bas,'ff5631',5,.4))
  },()=>{
    ligne(bas,'ffda9d',2.4,.91)
    ligne(haut,'ffd09b',2.4,.94)
    ligne(trace,'ffc5a0',1.14,.91)
  },()=>{
    lumiere(1399,476,70,23,'ffac72',.57)
    lumiere(267,468,49,43,'be2760',.32)
  })
}
module.exports={geometrie,piste}
