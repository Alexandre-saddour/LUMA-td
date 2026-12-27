const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile}=require('../pont/glace.cjs')
const {bloc}=require('../../labo_etudes/glace/dessin/glace.cjs')
const {sapin}=require('../../labo_etudes/glace/dessin/sapins.cjs')

function pin(x,y,w,b){
  ovale(x+7,y-1,w*.52,w*.074,'2852b4',.43)
  lumiere(x+3,y-3,w*.72,w*.18,'6758c9',.61)
  sapin(x,y-b,w,b)
}
function foret(){
  forme('M204 313Q253 267 368 255C404 261 448 270 499 260C441 291 383 289 305 298Q259 300 204 313Z',h(298,442,'22458f','6084df','aaaefa00'),.63)
  pin(422,264,69,105)
  pin(279,291,66,103)
  pin(348,276,132,161)
  pin(250,308,54,76)
  pin(395,284,72,93)
  bloc(295,302,.44)
  bloc(277,304,.18)
  forme('M200 333C257 288 255 323 316 283Q353 266 386 279C338 276 332 304 286 311Q241 315 200 333Z',
    h(205,376,'f8fdff','bcddff','ffe9de'))
  forme('M332 297Q367 278 416 283Q404 285 391 288Z','f5fbff',.81)
}
function bois(){
  pin(1616,257,101,137)
  pin(1558,247,69,103)
  pin(1678,279,78,111)
  pin(1623,278,86,99)
  pin(1715,305,65,75)
  bloc(1583,280,.45)
  bloc(1563,282,.23)
  forme('M1553 278Q1607 262 1670 282C1709 306 1713 286 1750 322Q1720 306 1673 298Q1628 276 1553 278Z',
    h(1544,1720,'d7f0ff','fff2e3','ffffff'))
}
function cristal(x,y,l,b,angle){
  poser(x,y,l/52,()=>{
    const contour='M-17 1L-26 -63L1 -102L25 -68L19 -7L2 4Z'
    forme(contour,v(-102,3,'e6fcff','24e0ff','198def','5064d9'))
    masque(contour,()=>{
      forme('M1 -102L-3 -46L-20 -2L-30 -64Z',h(-27,-3,'fff8e2','7cfbff','1587fb'))
      forme('M1 -101L-4 -46L27 -70Z',v(-99,-46,'ffffff','9ceffd','17c5ff'))
      forme('M-25 -65L-4 -46L-13 12Z',gradient(-15,-53,-20,-9,'6be9ff','6351ce','132eac'))
      forme('M-3 -46L21 -19L27 -70Z',v(-67,-20,'6562d6','2254c4','04c4ef'))
      forme('M-3 -46L-10 10L20 -21Z',v(-48,3,'65fff5','0ec8fe','5970cb'))
      forme('M1 -102L-25 -63L-17 -57Z','fffede',.92)
      ligne('M-25 -63L-3 -46L25 -68M1 -102L-3 -46L-9 -4',v(-100,-8,'ffffff','f0ffff','3fedff00'),2.1)
    })
    ligne(contour,v(-100,0,'ffffff','afffff','92caff00'),1.8)
  },b/102,angle)
}
function bouquet(x,y,k){
  poser(x,y,k,()=>{
    lumiere(10,0,85,23,'3954c9',.57)
    cristal(9,-3,25,64,.58)
    cristal(-11,-1,42,99,-.12)
    cristal(-32,2,31,49,-.69)
    cristal(25,2,30,39,.79)
    cristal(1,1,24,49,.16)
    lumiere(2,-4,52,21,'41fffc',.75)
    forme('M-87 5Q-67 -2 -51 -1Q-44 -11 -28 -6Q-12 0 7 -8Q14 -11 36 -4Q64 2 78 8Q18 20 -14 11Q-30 6 -87 5Z',v(-9,12,'fff4de','f4ffff','9cc8ff'))
    forme('M-61 7Q-12 10 5 4Q15 0 55 6Q33 5 7 11Q-12 16 -61 7Z','7b9ff6',.59)
    etoile(-12,-54,5)
  })
}
function orgues(){
  bloc(839,227,.63)
  bloc(775,226,.44)
  bouquet(807,222,.76)
  bouquet(872,233,.43)
  bloc(764,229,.23)
}
function eperon(){
  bouquet(271,596,.44)
}
function cote(){
  pin(1712,618,87,107)
  pin(1772,590,66,79)
  pin(1663,650,64,78)
  forme('M1613 675C1661 654 1663 656 1718 632Q1714 655 1676 662Q1634 681 1613 675Z',h(1585,1710,'ffffff00','eaf2ff','fff0d9'))
  bloc(1642,704,.36)
  bouquet(1612,707,.58)
  bloc(1657,703,.21)
}
module.exports={foret,bois,orgues,eperon,cote}
