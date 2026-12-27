const {poser,forme,ligne,v,h,gradient,masque,ovale}=require('../bambous/pinceaux.cjs')

// L'ancre est au milieu de la ligne des dalles. Les deux fûts et
// leurs reflets partagent ce repère, même si on écarte les supports.
const appuis=[[1207,295,1200,1221,1190,1226],[1381,295,1358,1388,1363,1398]]
function origine(dessin){
  poser(-1294,-295,1,dessin)
}
function pilier(x,y,a,b,u,w){
  const devers=u-a
  const bois=[[a,107],[b,107],[w,y-27],[u,y-26]]
  forme(bois,h(u,w+2,'ff6838','ea362e','d62b31','ad1a32'))
  masque(bois,()=>{
    forme([[b-9,108],[b,108],[w,269],[w-13,269]],v(109,269,'860c26','ac1432','ad1c35'))
    forme([[a,147],[a+3,169],[u+4,267],[u-1,267]],h(u-3,u+10,'ffda64','ff973f'))
    poser(a,165,1,()=>{
      forme('M-3 -5H37V29Q24 -2 -1 11Z',v(-1,25,'7c1128','b01d24','9a192b'),.89)
      forme('M-3 -42H36V-22Q21 -40 -3 -28Z',v(-40,-20,'750e27','b31720'),.75)
    })
    ligne([[a+6,172],[u+8,264]],'ff6344',3,.37)
  })
  poser(a-1,128+(devers>0?-4:0),1,()=>{
    forme('M0 2L0 -16H31L31 3Q13 1 0 2Z',h(0,30,'8c1328','b01e26','65122b'))
    ligne('M0 2Q14 0 30 3', '670d20',2.2)
  })
  poser(x,y,1,()=>{
    ovale(0,1,55,8,'083e6b',.32)
    forme('M-39 -5H39V0C36 10 -36 9 -39 1Z',h(-39,39,'5b4b73','2d335a','172f55'))
    ovale(0,-5,39.6,6.6,h(-39,39,'ffc197','b8818f','7882a0','616796'))
    forme('M-27 -7L-25 -27Q-22 -35 19 -31Q26 -30 26 -26L28 -7Q7 -1 -27 -7Z',h(-27,28,'ec986d','665373','3f365d','19264b','1a264c'))
    forme('M-20 -28Q-4 -25 6 -26L7 -5L-24 -7Z',v(-29,-4,'343153','484065'),.69)
    ovale(1,-29,22,2.4,h(-23,23,'eb8765','45294b','392443'))
    forme('M-19 -32Q-3 -29 17 -32L17 -30Q1 -28 -19 -31Z','da342d')
    ligne('M-27 -12L-25 -26Q-24 -31 -18 -31','fec17d',2.3,.82)
    ligne('M-38 -5Q-35 0 6 1','ffdeb0',1.8,.72)
  })
}

function torii(){
  origine(()=>{
    forme('M1277 110H1303V148H1278Z',h(1278,1303,'b91827','b82030','78142a'))
    forme('M1163 146L1421 139L1428 141L1427 164L1165 167Z',h(1163,1419,'a22019','990e23','7c1126'))
    forme('M1164 145L1421 140L1420 161L1166 165Z',v(141,166,'f54428','cd2225','da2b2b'))
    ligne('M1165 145L1420 139','ffb543',1.9)
    for(const a of appuis)pilier(...a)
    forme('M1220 145L1358 142L1359 165L1220 166Z',v(141,166,'e63129','d62a30','cd252a'))
    ligne('M1225 145L1354 142','ff9648',1.7)
    ligne('M1221 166L1359 165','8a1027',1.7)
    forme('M1151 87L1442 70L1433 109C1364 123 1198 124 1161 119Z',h(1153,1437,'810e1c','9c0f22','7b112d'))
    forme('M1155 95Q1304 105 1427 80L1422 106C1351 116 1221 121 1162 117Z',v(88,117,'8c0b27','ee302b','dc2723'))
    forme('M1156 98C1217 103 1352 101 1426 83L1424 92Q1291 113 1156 103Z','9f1526',.81)
    ligne('M1156 100L1162 117M1425 94L1422 105','ff9352',1.7,.76)
    // La tranche indigo est visible à droite sous la pointe relevée.
    forme('M1132 69C1213 91 1365 84 1458 46L1464 51L1451 88L1438 92L1426 88C1362 103 1194 109 1143 98Z',v(49,99,'162340','141d3f','0b102b'))
    forme('M1132 69C1220 92 1376 79 1458 46L1443 58L1436 82C1360 101 1193 106 1144 95Z',h(1132,1436,'253657','253256','22385d','29365a'))
    forme('M1443 57L1458 46L1464 51L1451 88L1436 82Z',h(1436,1464,'08102a','16284a'))
    forme('M1132 69L1138 66C1222 90 1374 79 1458 46L1444 57C1344 90 1190 90 1132 69Z',v(47,85,'ffbb98','ffa38f','ffd095'))
    ligne('M1133 69C1212 95 1376 84 1444 56L1457 47','ffc4a0',1.5)
    corde()
  })
}

function corde(){
  const y=t=>143-4*t+197*t*(1-t)
  const x=t=>1195+197*t
  // La torsade tourne dans le repère tangent. Les glands restent verticaux.
  for(const t of [.274,.477,.69]){
    poser(x(t),y(t)+3,1,()=>{
      forme('M-2 0H2L4 5L-3 6Z','c46c13')
      forme('M0 2Q6 6 9 22Q1 25 -8 22Q-6 7 0 2Z',h(-8,9,'ffe968','ffcf35','ffa217'))
      forme('M-2 8L0 23L-4 22Z M3 9L6 22L2 22Z','fff393',.57)
    })
  }
  ligne('M1199 148Q1294 240 1388 145','861121',8,.55)
  ligne('M1196 143Q1294 239 1392 139','e58514',7)
  const n=20
  for(let i=0;i<n;i++){
    const t=(i+.5)/n
    const a=Math.atan2(193-394*t,197)
    const b=.56+.38*Math.sin(t*Math.PI)
    poser(x(t),y(t),.95/Math.cos(a),()=>{
      forme('M-10 -5Q-6 -9 1 -6Q6 -4 10 5Q6 9 0 6Q-8 3 -10 -5Z',gradient(1,-6,-3,6,'ffe457','ffca39','ff990f','da7712'))
      forme('M-9 -5Q0 -7 7 4Q-4 4 -9 -5Z',v(-6,4,'fff473','ffbe26'),.86)
      ligne('M-9 -5Q-4 -7 2 -3','fff7a4',1.3,.62)
    },b,a)
  }
}

function reflets(){
  origine(()=>{
    for(const [x,y] of appuis)poser(x,y,1,()=>{
      ovale(0,7,44,7,'023760',.66)
      forme('M-25 11Q-2 17 26 10L27 27Q17 36 -25 30Z',h(-26,27,'8f586d','352b4a','063a5a'),.82)
      forme('M-18 29H18L13 134L-12 140Z',v(26,144,'d2415c','df4d64','ca5275','bf587e00'),.72)
      forme('M-17 30H-9L-6 123L-13 131Z',v(31,130,'ff7655','fb6b5b00'),.85)
      forme('M4 29L18 29L14 124L4 133Z',v(31,130,'3d244e','71315400'),.64)
      for(const [q,w,r,b] of [[-8,14,32,1.8],[5,30,22,3],[-9,40,25,2],[5,47,17,1.8],[0,64,20,3.8],[3,80,19,3],[8,99,19,2],[-1,124,39,2.7],[-2,139,17,2]]){
        ovale(q,w,r,b,h(q-r,q+r,'e5846300','f67c68','c25477','e1516800'),.58)
      }
      for(const [b,r] of [[11,38],[21,35],[52,26],[69,32],[86,21],[114,30]]){
        ovale(-3,b,r,1.7,h(-r,r,'3d98c900','288dc3','408abc00'),.47)
      }
    })
  })
}
module.exports={torii,reflets}
