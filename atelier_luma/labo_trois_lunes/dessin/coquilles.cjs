const {forme,ligne,v,h,gradient,ovale,lumiere,poser,pans,masque,massif,disque,casque,banc}=require('./nacre.cjs')

function maison(){
  const s='M-102 -6C-87 -116 70 -133 82 -3Q44 1 -102 -6Z'
  forme(s,v(-94,-5,'fff1dd','fff5e3','ffdfc8'))
  masque(s,()=>{
    for(const i of [0,1,2,3])poser(i*18,0,1,()=>{
      forme('M-97 1Q-79 -113 45 -101Q-74 -106 -92 1Z','e2b2bd')
      ligne('M-91 -4Q-78 -92 30 -99','fffbef',2)
    })
    forme('M-47 -1C-44 -106 81 -125 84 -3Z',v(-85,-6,'dcacbc','e4cadd','b8a1e2'))
    forme('M-35 -1C-32 -101 73 -98 72 -2Z',h(-36,70,'0b2693','044ee2','0051cc','04229e'))
    forme('M-31 -6C-29 -59 5 -87 40 -66C11 -68 -5 -63 -10 -32V-3Z','052185')
    forme('M-21 -1V-19C-21 -40 3 -40 3 -20V0Z',v(-33,-4,'0673ea','023bd1'))
    ovale(-17,-18,1.9,1.9,'ffd410')
    ovale(0,-18,1.7,1.7,'ffbc00')
    disque(23,-47,16.3)
    lumiere(17,-45,30,31,'ffc100',.45)
    ligne('M23 -62V-31M7 -47H39','e76a29',1.8)
  })
}
function parasol(){
  ovale(-1,1,10,3,'4c59bc',.8)
  ligne('M0 0V-85','af7388',5.2)
  ligne('M-1 0V-85','ffdf99',2.4)
  forme('M-50 -65Q-2 -111 51 -65V-59Q8 -46 -50 -59Z',v(-94,-54,'ffef18','ffb20a'))
  forme('M-50 -66Q-31 -86 0 -89Q-17 -78 -25 -60Z','ffef6d')
  forme('M-25 -60Q-12 -82 1 -89L24 -60Q-4 -57 -25 -60Z','fff052')
  forme('M24 -60L7 -88Q29 -86 51 -65Z','ffcc1a')
  ovale(0,-90,4.2,3,'ffecd6')
}
function belvedere(){
  for(const x of [624,651,704,754,765])ligne([[x,116],[x,88]],'fce4dd',4)
  ligne('M676 84Q792 82 779 96Q777 106 623 102','ffdc83',3.3)
  poser(669,120,1.12,banc,.82,.014)
}
function ponton(){
  // Pieux visibles sous la ligne d'eau et ombre portée sur le bassin.
  forme('M-85 29L-19 57L85 28L57 16L-32 5Z','007db6',.72)
  for(const [x,y,b] of [[-80,-1,24],[-15,18,30],[61,-9,34]])poser(x,y,1,()=>{
    forme([[-5,0],[4,0],[4,b+15],[-5,b+11]],'0369a5',.86)
    forme([[-6,0],[5,1],[5,b],[-6,b-4]],h(-6,6,'ad4518','d86a10','8a3919'))
    forme('M-6 2V-16L5 -14V0Z','cf6c19')
    ovale(-.5,-15,5.6,2.4,'ffce63')
  })
  forme('M-96 -9L-17 -32L70 -27V-9L-15 17L-96 1Z',v(-24,17,'ce5010','dd7411','923717'))
  forme('M-96 -10L-17 -32L69 -26L-15 4Z',h(-96,69,'ffb738','ffe198','ffaf2b'))
  for(let i=0;i<4;i++)ligne([[-77+20*i,-7+i*2.7],[i*19+2,-31+2*i]],'ed8825',1.95)
  forme('M-96 -10L-15 4V17L-96 2Z',v(-10,16,'ff9c2a','ee7a22'))
  forme('M67 -25V-38H77V-16L67 -15Z','b95810')
  ovale(72,-38,5.3,2.52,'ffcc62')
}
function barque(){
  ovale(2,3,30,6,'0072a7',.81)
  forme('M-34 -21L-15 -19L0 -38L17 -26L34 -31L25 -6L-16 -1Z','fff1a1')
  forme('M-33 -20L-8 -16L-16 -1Z','ffdd01')
  forme('M-15 -18L0 -36L-1 -15Z','ffce00')
  forme('M0 -36L16 -25L0 -16Z','ffe721')
  forme('M-16 -1Q-5 -19 33 -30L25 -6Z',v(-25,0,'ffe921','ffb000'))
  forme('M-3 -18L12 -28L18 -24Z','ffa800')
  ligne('M-32 -21L-6 -15L33 -30','fff78c',1.4)
  ligne('M5 -17L24 -8','ffbd05',1.4)
}
function assis(){
  ovale(13,0,42,7,'292a75',.58)
  forme('M-18 -38L-22 -15Q-22 4 -8 2L22 -3L19 -29Z','003398')
  forme('M-15 -35Q-18 -15 -19 -9Q0 3 19 -15L15 -38Z',h(-19,18,'b6c8ff','fffffe','fff1ee'))
  ligne('M-18 -31Q-3 -21 11 -29','092890',4)
  forme('M-22 -22Q-27 -8 -19 -7Q-12 -5 -11 -17Z','f5f4ff')
  ovale(-19,-8,6.2,4.9,'1448e3')
  ovale(19,-16,6.5,4.2,'0944cb')
  for(const [x,y] of [[16,-8],[2,-3]])poser(x,y,1,()=>{
    forme('M-7 -4C-10 -10 12 -14 14 2L16 13L4 15L2 4Q-8 7 -7 -4Z',v(-6,11,'fffdf6','ddd8fe','b1afee'))
    forme('M3 9Q12 4 18 12C28 19 16 24 6 19Z',v(8,21,'1351ec','00167b'))
  })
  poser(1,-55,-1,casque,1)
  ovale(-23,-49,7.7,9.4,'ffc800')
  ovale(-24,-49,4.6,5.5,'fff674')
}
function vigne(x,y,k,sens){
  poser(x,y,k*sens,()=>{
    ligne('M0 0Q-39 24 -43 73L-73 144','008563',4.7)
    for(const [a,b,r,t] of [[-2,0,-.17,24],[19,20,.56,25],[-49,29,-.47,25],[-25,49,.8,19],[-64,74,-.45,17],[-34,86,.74,17],[-56,108,0,14],[-76,138,0,11]]){
      poser(a,b,1,()=>ovale(0,0,t,.73*t,v(-t,t,...(b<80&&b>1?['a7e359','55ce5d']:['18b66f','078c80']))),1,r)
    }
  },k)
}
function coquillage(){
  ovale(0,4,50,12,'07516c',.67)
  for(const s of [-1,1])poser(0,0,s,()=>{
    poser(-22,8,1,()=>ovale(0,0,28,12,'038972'),1,-.38)
    const aile='M0 0Q-77 -5 -50 -40Q-47 -60 -31 -58Q-25 -80 -4 -68L4 -65Z'
    forme(aile,v(-72,-2,'fff2ef','ffabc9','fa6d9f'))
    for(const [x,y,a,l] of [[-29,-27,-1,23],[-22,-35,-.65,29],[-7,-41,-.26,30]]){
      poser(x,y,1,()=>ovale(0,0,11,l,gradient(-8,-10,5,12,'ffb6d2','ff81b7')),1,a)
    }
    forme('M1 -10Q-33 -26 -53 -26Q-49 -7 0 0Z','fe80b3')
  },1)
  ovale(1,-19,12,12,h(-10,12,'fff530','ffb100'))
  ovale(-3,-24,5.2,3.8,'ffffbb')
}
function verdure(){
  vigne(817,762,.94,1)
  vigne(1491,557,1,-1)
  ligne('M106 573Q116 532 84 516M105 566Q116 544 127 532M110 568L166 552M1113 676Q1119 644 1147 632M1110 677L1079 632M1310 667L1328 623M1331 665L1354 648','078d74',5)
  for(const a of [[110,581,1.25],[903,725,.88],[1100,675,1.58],[1337,708,1.11],[1367,659,.93],[1043,728,.75]])massif(...a)
  for(const [x,y,k] of [[1075,707,.78],[1099,685,.76],[1299,693,.54],[1333,682,.96],[1356,699,.68],[1377,675,.54]]){
    ligne([[x,y],[x+2,y+22*k]],'00636c',4*k)
    ovale(x,y,21*k,15*k,v(y-15*k,y+12*k,'ffe7e5','ff83bc'))
  }
  for(const [x,y,w,b,a] of [[84,516,31,16,-.16],[127,532,20,13,-.86],[166,552,22,17,-.37],[955,685,30,18,-1.1],[1079,632,28,18,-.9],[1147,632,42,22,-.76],[1328,623,40,22,1.38],[1354,648,19,25,.82],[1109,670,29,21,-.37]]){
    poser(x,y,1,()=>ovale(0,0,w,b,h(-w,w,'038977','58d359')),1,a)
  }
}
module.exports={maison,parasol,belvedere,ponton,barque,assis,coquillage,verdure}
