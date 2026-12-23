const {forme,ligne,gradient,v,h,lumiere,ovale,masque,groupe}=require('../../commun/pinceaux.cjs')
const {ruban,amont,marquage}=require('../../commun/ruban_nacre.cjs')

// Le soleil rasant repousse les ombres vers la droite. La lumière accroche
// le bord supérieur, quelques petites inclusions longent les deux côtés.
function piste(){
  groupe(c=>{
    c.translate(-.3,-1.45)
    groupe(c=>{
      c.translate(14.3,15.8)
      forme(ruban,v(211,635,'3064de','3265e3','3666e2'),.88)
    })
    groupe(c=>{
      c.translate(6,10)
      forme(ruban,'2b5ad5')
    })
    groupe(c=>{
      c.translate(0,8.5)
      forme(ruban,v(228,640,'353aa6','323caf','393ba2'))
      c.translate(.1,-4)
      forme(ruban,'3742ae')
    })
    forme(ruban,gradient(302,310,424,639,'dbbfe8','d6c3ef','c9c1f3','d3c3f1','dcc3ea'))
    masque(ruban,()=>{
      lumiere(704,340,371,245,'c7c1f5',.89)
      lumiere(857,576,286,102,'efc9db',.26)
      lumiere(1123,265,215,232,'cdc7f9',.85)
      lumiere(1181,406,129,160,'c8c0f1',.58)
      lumiere(1245,511,154,166,'d4c3f5',.53)
      lumiere(184,398,112,91,'ffd3a0',.79)
      lumiere(197,405,69,30,'ffa66c',.48)
      ligne(ruban,v(201,620,'9588d4','b487d1','9380c7'),2.1,.56)
      ligne(amont,h(177,1450,'fff4cf','fff6ed','fbe9ff','fffaf1'),1.8,.66)
      ligne('M457 513C448 449 515 387 604 387H723C781 387 817 358 817 323','eee4ff',1.45,.64)
      ligne('M1005 497V355C1005 282 1063 230 1135 230','e4e6ff',1.5,.84)
      let graine=432
      const r=()=>{graine=(Math.imul(graine,1664525)+1013904223)>>>0;return graine/4294967296}
      for(let i=0;i<630;i++){
        const x=259+r()*1042,y=207+r()*411
        ovale(x,y,.76+r()*2.9,.55+r()*.96,r()<.77?'8662c7':'fff7ff',.034+r()*.12)
      }
    })
    marquage()
  })
}
function ombre(){
  ovale(9,21,59,27,'205dd7',.84)
  ovale(4,17,51,23,'143589',.84)
  ovale(1,14,47,19,'112685',.78)
}
function entree(){
  ovale(158,432,90,33,'1743bb',.76)
  ovale(145,432,74,25,'0f2c83',.46)
  lumiere(159,369,106,119,'ffc4a4',.51,.22)
  lumiere(205,397,100,55,'ffb977',.48)
}
function sortie(){
  ovale(1500,444,130,44,'1946ba',.76)
  ovale(1496,458,112,23,'142e8b',.83)
  forme('M1397 436H1469L1466 467Q1438 502 1389 480L1375 478Z','254daf',.68)
  forme('M1390 433H1467V466C1442 508 1405 480 1383 480L1370 479Z','393aa6')
  forme('M1379 431H1467V462Q1448 499 1393 473Q1384 470 1360 469Z',v(429,484,'d3c4f1','d9c2ee','cbace2'))
  lumiere(1369,437,68,31,'704baf',.51)
  lumiere(1404,439,94,44,'fffacb',.46)
  ovale(1399,334,27,15,'17399c',.52)
}
module.exports={piste,ombre,entree,sortie}
