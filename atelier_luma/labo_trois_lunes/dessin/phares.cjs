const {forme,ligne,v,h,gradient,ovale,lumiere,poser,porte,casque}=require('./nacre.cjs')

function phare(){
  // Fût de l'antenne, masqué au pied par le toit.
  ovale(41,-18,57,8,'274a9a',.61)
  forme('M53 -23L56 -84H72L80 -24Z',h(54,81,'ffeede','ead3ce','be9ebd'))
  forme('M56 -72L70 -56L73 -84H55Z','826bb7')
  ovale(64,-80,13,7,'1448c8')
  ovale(64,-89,32,8,'ffe2cb')
  ovale(64,-91,32,7,'fff5e3')
  ovale(64,-92,26,4,'102980')
  forme('M59 -89L62 -116L66 -116L68 -89Z','ffe7de')
  orbe(64,-118,12.5)
  forme('M-71 0V-38Q-52 -88 -11 -52L51 -43V-6L-16 2Z',h(-71,51,'ffe4d5','fce9d9','dbc0de','b097ca'))
  for(const x of [3,31]){
    forme(`M${x-9} -14v-10c0 -17 20 -17 20 -2v10Z`,'842e68')
    ovale(x,-23,8,9,'ffcb00')
    forme([[x-8,-22],[x+8,-22],[x+8,-15],[x-8,-14]],'ffd600')
  }
  forme('M-82 -40Q-76 -84 -43 -81L8 -83Q49 -83 58 -41L-12 -37Z',v(-83,-38,'1794fc','0060ff','0036bd'))
  forme('M-82 -40C-70 -94 -26 -92 -12 -37L-21 -37Q-42 -81 -72 -39Z','012382')
  forme('M-74 -39C-68 -72 -36 -90 -19 -37L-15 -1L-21 -2V-24Q-46 -86 -68 -33Z','e2becf')
  forme('M-48 -81Q-22 -80 -12 -37L56 -41V-48L-15 -45Q-25 -78 -48 -81Z','0239c7')
  ligne('M-80 -43Q-72 -78 -47 -80L9 -82','59d1ff',3)
  ligne('M-24 -70L35 -75','218cfb',2.4)
  ligne('M-18 -60L46 -65','013bbb',1.45)
  forme('M-71 -5V-39C-64 -81 -26 -82 -19 -37V1Z',h(-71,-19,'f7e1d6','fff7e2','fce5d2'))
  forme('M-71 -39C-64 -82 -26 -82 -19 -37Q-50 -86 -67 -34V-5H-71Z','d9b8cb')
  forme('M-59 -4V-29C-59 -56 -28 -55 -30 -29V-1Z',h(-59,-30,'d98256','99305b','411869'))
  forme('M-55 -4V-28C-55 -51 -32 -51 -32 -28V-1Z',h(-55,-32,'ffac00','ffec07','ffc600'))
  ligne('M-44 -45V-3M-55 -31H-32','e38808',1.45)
  lumiere(-42,-16,21,24,'fff343',.36)
}
function orbe(x,y,r){
  ovale(x,y,r,r,h(x-r,x+r,'ffed00','ffac00'))
  ovale(x-2,y-2,r*.76,r*.78,'ffda00')
  poser(x-r*.37,y-r*.39,r*.27,()=>ovale(0,0,.8,1.26,'ffffc5'),r*.27,.54)
}
function entree(){
  ovale(3,-1,42,6,'f1cfdd')
  porte(0,0,1)
  orbe(0,-65,9.3)
}
function voilier(){
  forme('M-39 4L40 2Q35 21 21 21Q-31 24 -39 4Z',v(3,23,'1748be','041759'))
  ligne('M-37 3Q9 6 38 1','ffb737',4)
  ligne('M-10 2Q17 -53 10 -73','fbd5cf',2)
  forme('M10 -71Q22 -77 33 -70Q40 -65 51 -66Q36 -60 24 -62L12 -58Z',v(-72,-60,'fff200','ffbc00'))
  forme('M-9 0C15 -11 27 -33 10 -55C41 -43 60 -19 44 -3Q37 -7 -9 0Z',h(-8,51,'fff6e2','fff5e2','ffdbc5'))
  forme('M10 -55Q30 -35 15 -18Q24 -35 10 -55Z','f5c2c0')
  for(const x of [-16,0,17])orbe(x,10,4.4)
}
function potager(){
  forme('M-129 -11Q-132 -29 -84 -29L95 -36C136 -33 139 -10 87 -9L-84 -1Q-125 2 -129 -11Z',h(-129,113,'77507f','633d76','704b7e'))
  for(let i=0;i<3;i++)poser(-81+i*55,-11-3*i,1,()=>{
    ovale(4,-4,25,5,'3a2357',.69)
    for(const s of [-1,1])poser(0,0,s,()=>forme('M1 -3Q-19 -1 -21 -24Q0 -24 1 -3Z',v(-24,-4,'a2db04','188631')),1)
    forme('M-1 -9Q-18 -28 -1 -46Q17 -33 -1 -9Z','59bd20')
    forme('M-1 -47C-22 -27 13 -12 8 -34Q6 -42 -1 -47Z',v(-46,-25,'ffe61f','ffcb00'))
    ovale(-4,-38,3,6,'fff487')
    ligne('M-15 -18L-5 -9','9ad61c',2)
  })
}
function arrosoir(){
  ovale(4,-2,36,6,'074f73',.72)
  ligne('M16 -33C36 -48 39 -12 18 -12','78534f',5)
  forme('M-14 -12L-33 -29L-29 -34L-11 -24Z','ffc200')
  poser(-33,-31,1,()=>ovale(0,0,4,7,'fff4bc'),1,.55)
  forme('M-17 -38Q-4 -46 20 -38V-1Q2 6 -18 -3Z',h(-18,20,'fff444','ffda00','ffa105'))
  ovale(1,-38,18,5,'fff8e4')
  ovale(1,-38,12,2.4,'254baa')
  ligne('M-17 -3Q0 1 19 -3','ffe6c0',4)
}
function jardinier(){
  ovale(6,-6,53,10,'005377',.73)
  forme('M13 -46Q33 -44 38 -16Q39 -7 53 -10Q61 8 10 -4Q-9 -7 -5 -36Z','043ad0')
  forme('M13 -45Q39 -39 42 -10Q17 -6 -6 -17Q-5 -41 13 -45Z',h(-3,40,'fffaf8','fffaf1','e9c9de'))
  forme('M-5 -41L26 -46Q20 -25 -4 -28Z','072488')
  ligne('M14 -30Q7 -19 -12 -20','bbacdb',12)
  ligne('M14 -34Q7 -22 -12 -23','fff9f6',11)
  ovale(19,-6,8.5,10.3,v(-14,4,'0352de','002098'))
  ovale(-11,-22,9,7,'003dc7')
  poser(0,-61,1,casque)
}
function pelle(){
  ligne('M-2 -2L-19 18','ff9c02',4.5)
  forme('M-14 3Q-26 8 -30 24Q-11 24 -6 15Z',h(-34,0,'ffcc01','ff9c03'))
  ligne('M-24 20L-12 12','ffe416',2.1)
  orbe(1,-2,3.8)
}
module.exports={phare,entree,voilier,potager,arrosoir,jardinier,pelle}
