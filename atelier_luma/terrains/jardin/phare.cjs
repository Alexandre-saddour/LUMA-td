const {forme,ligne,v,h,gradient,ovale,lumiere,poser,masque}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {bouquet,buisson,palme}=require('./flore.cjs')
const {reflet}=require('./eau.cjs')
function hublot(x,y,r){
  poser(x,y,r/14,()=>{
    ovale(0,0,15.5,16,h(-14,14,'83446b','ffc47b','984482'))
    ovale(0,0,14,14.4,gradient(-8,-11,11,13,'ffeb1c','fff886','ff8d00'))
    ligne('M0 -14V14M-14 1H14','ee7318',2.2)
    lumiere(0,0,31,31,'ffc312',.45)
    lumiere(-4,-4,9,10,'fffe88',.78)
  })
}
function maison(x,y,k,sens=1){
  poser(x,y,k*sens,()=>{
    ovale(2,-2,89,13,'4d449f',.57)
    const s='M-81 -1C-84 -127 93 -129 83 -18Q61 2 -7 2Z'
    forme(s,gradient(-30,-96,8,7,'fffef4','ffeedc','f9e3eb','c686c2','8b7fd5'))
    masque(s,()=>{
      for(let i=0;i<5;i++)poser(i*15,0,1,()=>{
        forme('M-42 -84C-20 -98 36 -82 40 7L28 5Q39 -74 -42 -84Z',v(-89,-16,'ffd2d4','edb4de','cb9ed5','907acb'))
        forme('M-39 -87C25 -93 43 -35 40 1L41 6Q50 -83 -39 -87Z','fffee9',.64)
      })
      forme('M-81 -5C-81 -111 47 -94 39 5L-85 16Z',h(-78,38,'fff3d4','fffdf3','ffd6ce','ebbeea'))
      forme('M-75 -3C-72 -94 35 -93 29 5L20 3C25 -88 -69 -84 -72 0Z',v(-74,1,'ffc1dd','dc9cc4','ffd7de'))
      forme('M-61 7C-72 -76 24 -78 19 1Z',v(-53,3,'102796','0348ec','0039ca'))
      forme('M-60 5Q-67 -50 -15 -56Q-54 -34 -49 5Z','0a1c87')
      ligne('M-38 1V-27Q-36 -50 -21 -52','04349e',2)
      ovale(-44,-16,2.4,2.6,'ffaf10')
      ovale(-31,-16,2.7,2.6,'ffbf19')
      hublot(-8,-27,15)
      hublot(55,-32,12.6)
      lumiere(2,-6,32,12,'f890b7',.23)
    })
    ligne('M-80 -15Q-73 -81 3 -89','fffbf6',3)
    forme('M-61 -1L19 0Q41 10 54 11Q-19 6 -51 1Z','fff3bb',.54)
  },k)
}
const base=[967,298,.736]
const lanterne=[base[0],base[1]-176*base[2],base[2]*32/21]
function tour(){
  const tour='M-53 0L-34 -149H34L53 -1Q10 10 -53 0Z'
  forme(tour,h(-50,51,'b494dd','fff9e6','fff8f1','ffdcde','b47ac4'))
  masque(tour,()=>{
    for(const z of [-146,-67,17])poser(0,z,1,()=>{
      forme('M-62 68C-57 11 23 14 36 -39L56 -1Q43 30 3 47T-53 97Z',h(-48,49,'1729a8','3060ed','3253d8','0e208c'))
      forme('M-40 66L-32 19L-3 5L-11 60Z','ffffff',.12)
    })
    forme('M-49 -144L51 -144L47 -99Q15 -123 -44 -130Z','2e1b76',.49)
    ligne('M-42 -90L-47 -40','fffdf9',2.6,.6)
  })
  ovale(0,-143,46,9,h(-44,46,'88235a','c45b1b','6b1a59'))
  forme('M-35 -144L-32 -201L32 -201L36 -144Z',h(-35,36,'c64627','ff9d03','ffe76b','ffac07','ac3222'))
  // La lentille et son halo passent devant le vitrage dans Godot.
  lumiere(0,-176,63,45,'fff14f',.24)
  for(const x of [-32,-19,0,19,32])ligne([[x*1.04,-148],[x*.96,-197]],'e47506',3)
  ligne('M-34 -174Q-8 -179 34 -174','ed9022',3)
  forme('M-43 -192C-38 -228 27 -246 42 -189Q8 -195 -43 -192Z',h(-42,42,'3433c9','097bff','123bd5','081a80'))
  forme('M-24 -195Q-20 -221 4 -226Q-7 -215 -6 -198Z','659bff',.85)
  forme('M6 -225Q27 -221 29 -188H23Q24 -215 6 -225Z','12228c')
  ligne('M-39 -199Q-31 -221 -6 -225','fff6ff',2.5)
  ligne('M-43 -191Q8 -198 41 -190','16247e',8)
  ligne('M-44 -193Q13 -201 42 -192','787dff',2.1)
  for(const x of [-48,-32,-16,1,18,34,48])ligne([[x,-144],[x,-163-3*Math.cos(.03*x)]],'d5710d',5)
  ligne('M-48 -146Q4 -151 48 -146','c4671a',10)
  ligne('M-48 -148Q4 -153 48 -148','ffb208',6)
  ligne('M-49 -162Q-2 -170 49 -162','ffab00',6)
  ligne('M-49 -164Q-2 -172 49 -164','fffda3',2)
  ligne('M0 -224V-267','bc4d1f',5)
  ligne('M-1 -230V-264','ffdc2f',2)
  ovale(0,-225,8,5,'ffd937')
  ovale(0,-265,7,7,v(-270,-259,'fffca0','ff9c02'))
  ovale(-2,-268,2,2,'ffffff')
  lumiere(0,-176,81,69,'ffda15',.12)
}
function drapeau(){
  forme('M0 0C37 -16 30 20 84 14C67 24 61 19 43 26C29 32 19 10 0 17Z',v(-6,27,'ff94b0','ff4383','f22859'))
  forme('M0 2C33 -9 36 22 60 17Q38 27 19 14Q9 9 2 15Z','ff87ad')
  forme('M12 -2Q29 -2 39 12L37 22Q31 12 18 11Z','db2369',.55)
}
function cotre(){
  ovale(2,2,40,4,'005597',.73)
  forme('M-38 -19Q-2 -8 37 -23Q32 0 19 0Q-16 7 -32 -6Z',v(-20,1,'ff7760','e40433','9c0a55'))
  forme('M-38 -19Q-6 -37 36 -23Q24 -6 -38 -19Z','a50c3c')
  ligne('M-38 -20Q-2 -5 37 -23Q4 -32 -38 -20','ffe18a',3.1)
  ligne('M-29 -11Q-17 -5 -8 -6','ff9a4f',2.5)
  ligne('M10 -21L-10 -25','c86020',5)
  ligne('M-30 2Q2 8 20 3','8decff',1.7)
}
function port(){
  reflet(968,394,.72)
  buisson(950,294,.92)
  buisson(1043,305,.93)
  poser(...base,tour)
  maison(1033,312,.773)
  buisson(1082,315,.33)
  bouquet(930,318,.66)
  bouquet(1074,316,.27)
  bouquet(971,324,.31,1,false)
  const quai='M993 358Q1024 351 1040 341L1078 352L1022 370L995 369Z'
  forme(quai,v(344,371,'ffb529','b55127','6f2147'))
  forme('M993 358L1038 343L1079 353L1019 363Z','ffb543')
  for(const [x,y] of [[1032,346],[993,355],[1078,352]]){
    ligne([[x,y],[x,y+21]],h(x-3,x+4,'ec7621','fea839','a6441c'),7)
    ovale(x,y,4.4,3.8,v(y-3,y+3,'fff5a6','ff9e00'))
    ligne([[x,y+22],[x+2,y+26],[x-3,y+29]],'f8a52a',2.9,.45)
  }
  ligne('M993 360Q1009 369 1032 351Q1058 368 1078 357','fff9d6',2.5)
}
function voile(){
  ovale(0,5,31,2,'cbf9ff',.77)
  ligne('M-29 11H2L-19 15H13','bce9ff',1.7,.73)
  forme('M-26 0H24L19 6H-15Z',v(0,6,'1943af','053078'))
  ligne('M2 -1L4 -48','ffab3a',1)
  forme('M-24 -4L2 -45L0 -3Z',h(-24,0,'adcaff','fffdfe','fffde6'))
  forme('M6 -3L5 -41Q12 -14 24 -5Z',h(4,23,'ffeade','ffffff','9dd9ff'))
  ligne('M-23 -1L24 -1','fff0b5',1.7)
}
module.exports={voile,maison,port,drapeau,cotre,lanterne}
