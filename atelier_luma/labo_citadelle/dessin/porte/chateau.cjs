const {poser,forme,ligne,v,h,gradient,ovale,lumiere,masque}=require('../chaines/pinceaux.cjs')

function fanion(x,y,k,mode='loin'){
  poser(x,y,k,()=>{
    const petits=mode==='loin'
    const largeur=mode==='large'
    const m=petits?4.65:3.64
    const bas=mode==='tour'?77:125
    forme([[-m,1],[m,1],[m+1,bas],[-m-1,bas]],h(-m,m,'e43a65','42164b','241244','791952'))
    ligne([[m-1,0],[m,bas-2]],'ec5854',1.3,petits?.28:.93)
    ovale(0,0,largeur?12:8,6,v(-6,6,'ffa32c','cc2e49','380e43'))
    ovale(.4,3.8,5.5,2.4,'360d3f')
    ligne('M-7 1C-9 -7 5 -10 8 -1','ffbc26',1.4,.95)
    const tissu=petits?'M5 10Q38 2 60 15Q71 22 96 20L82 33L99 48Q77 43 63 47Q55 51 39 45Q22 39 6 46Z':
      largeur?'M8 11C40 26 66 8 94 23C141 44 91 89 128 103Q110 111 111 95C115 56 56 77 9 78Q17 50 8 11Z':
      mode==='tour'?'M5 9Q56 -6 82 30C96 46 77 64 101 74Q83 79 80 67Q49 47 5 61Q12 33 5 9Z':
      'M5 11Q43 2 70 27C92 47 108 31 130 50Q120 49 114 53Q128 57 133 70C91 51 99 84 47 67Q27 60 6 65Q13 33 5 11Z'
    if(mode==='tour')forme('M76 45Q84 58 99 57Q112 56 118 65Q112 59 104 69Q76 76 76 57Z',h(82,119,'780747','b50d52','7e104d'))
    forme(tissu,h(6,127,...(petits?['70104c','9c0c50','b31557','871457']:['d20c49','f1154f','fa1a51','ff435a'])))
    masque(tissu,()=>{
      forme('M6 9Q24 21 51 62L55 103H1Z',v(10,77,'be124e','d90442'),.35)
      forme('M117 21Q89 60 98 88L127 85V16Z','ea1344',.21)
      ligne(tissu,v(7,70,'ff7057','fc3456','b40c54'),2,.62)
    })
    const a=petits?[44,26,.59]:largeur?[70,45,.96]:mode==='tour'?[48,34,.84]:[62,45,.82]
    poser(...a,()=>{
      forme('M7 -18C-17 -23 -20 16 0 15Q12 15 16 7C10 27 -21 23 -21 0Q-21 -23 7 -18Z',v(-19,18,'ffdf42','ffba16','ffcc3b'))
      ligne('M-4 -18Q-19 -13 -14 5','ffef6d',1,.91)
    })
  })
}
function fenetre(x,y,k,largeur=k){
  poser(x,y,largeur,()=>{
    const s='M-11 0V-18Q-10 -31 0 -34Q10 -31 11 -18V0Z'
    ligne(s,'241444',11,.86)
    ligne(s,'563178',8,.55)
    forme('M-16 0H16V10H-16Z',v(0,10,'653379','412067'))
    lumiere(0,-12,32,31,'fa2b28',.37)
    ligne(s,'592043',2.2)
    forme(s,v(-34,0,'ffbc00','ffe400','ffaf06'))
    ligne('M0 -34V0M-11 -18H11','e95309',1.25)
    ligne('M-11 0H11','ff692a',1.5)
  },k)
}
// Le sommet de chaque pan descend vers le suivant. L'épaisseur
// des coiffes et la taille des jours diminuent plus vite que la pente.
function courtine(x,y,X,Y,n,b,pres=false){
  const pas=(X-x)/n
  const p=u=>y+(Y-y)*(u-x)/(X-x)
  const bord=[[x,y]]
  for(let i=0;i<n;i++){
    const a=x+pas*(i+.22),d=a+.61*pas
    bord.push([a,p(a)],[a+.45,p(a)-b+1.4],[a+3,p(a)-b],[d-2,p(d)-b],[d,p(d)-b+1],[d+.65,p(d)])
  }
  bord.push([X,Y])
  const z=pres?405:Math.max(Y+150,455),l=b*1.52
  const s=[[x,y],[X,Y],[X+21,z],[x-18,z]]
  forme(s,v(y,z,...(pres?['1e1449','30195c','251447']:['2d1f6c','36206c','662772','e23d78'])))
  masque(s,()=>{
    for(let i=0;i<n;i++){
      const a=x+i*pas
      forme([[a,p(a)],[a+pas*.46,p(a)],[a+pas*.46+12,z],[a+9,z]],'1b124c',.16)
    }
    ligne([[x,y+l],[X,Y+l]],'1d103f',14,pres?.68:.33)
    if(!pres)forme(s,v(y+64,Y+177,'fc337200','c3327277','f23e73'))
  })
  if(pres)ligne(bord,v(y-b,Y+2,'ff8348','ff7358'),4)
  forme([...bord,[X+2,Y+l],[x-2,y+l]],h(x,X,...(pres?['4d267b','3b2371','512878','38216a']:['502478','42206b','532476'])))
  for(let i=0;i<n;i++){
    let u=x+(i+.83)*pas
    ligne([[u,p(u)-b+3],[u,p(u)+l-1]],'271550',1.6,.5)
  }
  ligne(bord,pres?'ffb75a':'d24078',pres?1.52:.86,pres?.96:.45)
}
function enceinte(){
  for(const [x,y,k] of [[1262,367,.255],[1164,303,.57],[1013,269,.35],[892,226,.47]])fanion(x,y,k)
  courtine(1177,381,1277,397,5,4)
  courtine(1014,337,1183,353,8,6)
  courtine(904,292,1030,313,6,6)
  courtine(770,262,915,274,5,8)
  for(const [x,y] of [[953,339],[976,343],[999,348]])fenetre(x,y,.58,.47)
  lumiere(1103,449,233,60,'f94571',.47)
  // L'enceinte haute derrière le premier mât.
  const loin='M94 155Q146 143 201 159V137L250 140Q260 141 260 155L264 157V152L275 157V163L281 165V160L292 165V172L300 175V171L309 175V183L314 185V180L321 184V213Q284 191 222 183L186 195L88 190Z'
  ligne(loin,'ff8247',4)
  forme(loin,h(122,323,'301952','321752','55195d','b72a6c'))
  forme('M105 144Q224 147 260 168L261 151V183Q311 191 322 203V234L102 234Z',v(169,240,'2d164f','49185a','c6296833'))
  forme('M204 138L246 140L249 167L199 162Z','40195a')
  forme('M220 165V155Q226 153 232 156V166Z','f58612')
  lumiere(226,160,20,13,'ff5818',.34)
  fanion(54,32,1.18,'large')
  fanion(462,51,1.05,'porte')
  fanion(688,123,1.045,'tour')
  courtine(124,235,358,242,5,14,true)
  courtine(506,245,681,254,4,13,true)
  for(const [x,y,k] of [[199,313,1],[240,314,1],[282,315,1],[321,316,.955],[608,327,.98]])fenetre(x,y,k)
}
function tour(x,y,k,gauche=false){
  poser(x,y,k,()=>{
    const corps='M-63 35Q-68 113 -80 245H79L62 30Z'
    forme(corps,h(-72,78,'21154b','2b1d68','2b1962','351c65','492269'))
    masque(corps,()=>{
      forme('M-53 40L-36 37L-44 245H-71ZM4 26H14L21 242H5Z','170f3e',.17)
      forme('M54 26L64 42L74 161Z',v(68,151,'fd465e','ff3c5900'),.46)
      for(const b of [105,147,193])ligne('M-76 '+b+'q71 -10 151 3','1c0c3f',1.25,.25)
      forme('M-73 77Q2 56 80 79V102Q-2 74 -81 100Z',v(68,95,'110936','240b3c00'))
    })
    const galerie='M-67 13Q-5 -14 67 11L68 83Q58 67 5 66Q-46 65 -69 74Z'
    forme(galerie,h(-68,69,'4b216a','311d62','271956','35216b',gauche?'c73068':'59267b'))
    for(const [u,t,w] of (gauche?[[-26,43,.62],[6,40,.8],[40,43,.72],[63,49,.31]]:[[-18,58,.97],[18,57,.95],[49,61,.64]]))fenetre(u,t,gauche?.59:.73,w)
    const bande='M-70 54C-36 41 54 41 68 60V78C53 61 -33 57 -70 71Z'
    poser(0,gauche?0:10,1,()=>forme(bande,h(-67,68,'402066','36206a','42216b',gauche?'a72a6c':'512273')))
    poser(0,gauche?0:10,1,()=>ligne('M-67 72Q7 52 66 77','1a103c',4,.39))
    poser(0,gauche?-5:0,1,()=>{
    const coiffe='M-76 8C-74 -13 40 -16 74 6L74 34C66 12 -51 9 -76 32Z'
    forme('M-75 24C-68 -1 68 1 74 18V34Q68 40 65 38C57 16 -55 16 -69 39Z','1a103d')
    for(const [u,t,w] of [[-75,10,8],[-65,2,18],[-36,-5,22],[-2,-7,26],[37,-3,21],[59,4,14]]){
      const f=[[u,t+10],[u,t-6],[u+2,t-9],[u+w-2,t-10],[u+w,t-7],[u+w,t+10]]
      ligne(f,gauche?'ff5e65':'ff9948',2.8)
      forme(f,h(u,u+w,gauche?'35216a':'85277a','472572','362362'))
    }
    forme(coiffe,h(-76,74,...(gauche?['351e6a','37216f','522679','a53072']:['c33166','4b2475','4a287c','44277d','342477'])))
    ligne('M-76 8C-74 -13 40 -16 74 6',h(-76,74,'ffaf53','902d81','ef4271'),1.8,.84)
    for(const u of [-48,-18,17,45])ligne([[u,-6+u*u*.002],[u,16+u*u*.002]],'2e144b',1.23,.38)
    const s=gauche?'M52 -9L64 -5V1L70 3Q75 6 74 12V34':'M-75 26V-1M-65 -3V13'
    ligne(s,v(-8,34,'ff6c5a','ffb648','ff5259'),2.1)
    lumiere(gauche?69:-75,0,23,42,'ff4f38',.34)
    })
  })
}
// L'arc extérieur suit le dévers de l'assise. Ses joints aboutissent
// exactement à l'intrados, sans prolonger cette pente sur les jambages.
function voute(x,y,r,b,ep,pente,n,rouge=false){
  const pt=(t,w)=>[x-(r+w)*Math.cos(t),y-(b+w)*Math.sin(t)-pente*(r+w)*Math.cos(t)]
  for(let i=0;i<n;i++){
    const a=i*Math.PI/n,c=(i+1)*Math.PI/n
    const arc=w=>Array.from({length:7},(_,j)=>pt(a+(c-a)*j/6,w))
    const bord=arc(ep),bas=arc(0),dalle=[...bord,...bas.slice().reverse()]
    ligne(dalle,rouge?'351232':'1a0e3c',rouge?3.2:4.4,rouge?.45:.74)
    forme(dalle,gradient(...bord[3],...bas[2],...(rouge?['7f245e','972361','ae2661']:['693081','71297d','9e3078'])))
    ligne(bord,rouge?'d64070':'bf478a',1.8,.67)
    ligne(bas,rouge?'f44547':'f63148',rouge?1.18:3.1,.89)
    ligne([bord[0],bas[0]],'240e3e',1.51,rouge?.36:.66)
    ligne([bord[6],bas[6]],'e8557a',.91,.54)
  }
}
function herse(){
  const baie='M404 390V335C404 259 520 252 529 331V390Z'
  lumiere(462,353,136,135,'d9204a',.54)
  ligne(baie,'301034',10)
  forme(baie,v(274,392,'480f38','9f1337','f73926','ff8f10','ffec2d'))
  masque(baie,()=>{
    ligne(baie,'310c36',17,.63)
    for(let i=0;i<6;i++){
      const x=413+18.4*i
      forme([[x,269],[x+10,269],[x+10,382],[x+13,392],[x-3,392],[x,380]],v(278,387,'740b32','d62035','ff5322','ffe926'))
      for(let j=0;j<2;j++)ligne([[x+10*j,285],[x+10*j,382]],v(292,382,'380725','8f1233','ff461600'),2.1)
    }
    forme('M412 377H517V389H412Z',v(377,389,'fff11300','ffe62d','ffec37'))
    const barre=v(282,391,'170828','480a2c','951235','d61c2a','f74608')
    for(let i=-1;i<6;i++){
      const x=427+18.6*i
      forme([[x-4,267],[x+4,268],[x+3.45,381],[x+2.5,381],[x+2.5,391],[x-2.6,391],[x-2.6,381],[x-3.1,381]],barre)
      ligne([[x-3.5,325],[x-3.45,374]],'d91734',1,.67)
    }
    forme('M403 306L524 307L528 318L402 316Z',v(306,320,'841031','270a29','3e0c30'))
    ligne('M409 310L521 311','bd1738',4.2)
    ligne('M413 307L519 308','f33242',1.12)
  })
  for(const [x,X] of [[378,404],[529,557]]){
    forme([[x,333],[X,333],[X,369],[x,369]],v(330,372,'762875','8f2f75','692368'))
    ligne([[x,348],[X,348]],'351548',1.6)
    ligne([[x===378?X:x,331],[x===378?X:x,369]],'fc3c31',3.3)
  }
  voute(467.5,331,63,56,26,0,9)
  for(const x of [369,526]){
    const s=[[x,393],[x,371],[x+4,367],[x+35,367],[x+40,370],[x+40,392]]
    forme(s,h(x,x+40,...(x<500?['3e1a56','7e2670','933170']:['e84e55','96295c','562069'])))
    ligne([[x+2,392],[x+2,369],[x+36,368],[x+39,371],[x+39,390]],h(x,x+40,...(x<500?['47185d','b93565','ff9648']:['ff8f35','e54655','8a2764'])),2.35)
  }
  lumiere(467,386,95,67,'ff5312',.29,.17)
  lumiere(468,390,93,12,'ffab27',.68)
  forme('M411 389H525V392H411Z','f24a1f',.78)
}
function beffroi(){
  const facade='M330 393L369 181L550 184L588 391Z'
  forme(facade,h(335,588,'200e41','382065','2c1859','281950','331e64','21144b'))
  masque(facade,()=>{
    forme('M365 206L395 202L380 269L352 380H330Z','140d3e',.27)
    for(const y of [228,261,294,329,369])ligne([[337,y],[586,y+5]],'140c37',2.4,.32)
    forme('M350 176H575V226Q454 198 350 215Z',v(189,223,'100b35','1d103900'))
  })
  forme('M349 242L355 201L370 199L362 242Z',h(350,365,'fa5354','861953','301550'))
  ligne('M553 205L560 250','fe5453',2.3,.73)
  for(const [x,y,d] of [[375,242,-2],[537,248,3]]){
    const pierre=[[x,y],[x+20,y+1],[x+20+d,y+21],[x+d,y+20]]
    ligne(pierre,'210e41',3,.57)
    forme(pierre,v(y,y+20,'522779','3e236d'))
    ligne(pierre.slice(0,2),'973783',1.35,.49)
  }
  const coiffe='M346 203L347 181L371 167L377 153L408 154L410 157V169L434 171V158L442 154L487 157L490 159V174L513 176V164L522 161L553 163L562 183L565 204L554 211L370 201L357 209Z'
  ligne(coiffe,h(346,564,'ff7848','ffba3f','ff8055','fa7550'),4)
  forme('M352 205L379 193L557 203L556 221L367 212Z','241343')
  forme(coiffe,h(346,565,'e64456',[.08,'512478'],[.19,'422373'],[.55,'4e267e'],'3b226d'))
  forme('M346 203L378 191L559 201L564 206L552 213L368 202L356 210Z',v(191,211,'1c103c','301448'))
  forme('M362 195L365 169L377 154L375 192ZM432 171V159L443 154L440 172ZM512 176V165L523 161L522 176Z','301552',.69)
  ligne('M410 158V191M441 177V192M491 163V195M523 177V198','241747',1.25,.5)
  for(const [x,y,k] of [[377,153,1],[553,164,-.62]]){
    poser(x,y,k,()=>{
      const s='M0 0C-9 -4 -16 -18 -8 -34C-42 -15 -45 15 -18 27Q-2 23 0 0Z'
      ligne(s,'fe8e32',3.25)
      forme(s,gradient(-37,-6,-2,7,'be3f41','331652','24103d'))
      forme('M-29 -2L-10 -19Q-20 1 -2 6Q-8 26 -20 26Z',v(-19,25,'432070','231043'))
      ligne('M-33 10Q-39 -17 -8 -34','ffda42',1.65)
      ligne('M-17 26Q-1 22 0 0','261142',3.7)
    },k===1?1:.87)
  }
  for(const [x,y,k] of [[406,206,1],[528,212,-.94]])poser(x,y,k,()=>{
    lumiere(21,19,65,57,'fe4317',.38)
    lumiere(20,19,39,35,'ff3b0d',.56)
    const feu='M0 0L45 21C29 47 -8 28 0 0Z'
    ligne(feu,'ff5113',2)
    forme(feu,v(0,32,'ffae05','ffdb00','ffda00'))
    ligne('M1 1L44 21','ffd337',1.35)
  },Math.abs(k))
  herse()
}
function chateau(){
  tour(62,161,1.42,true)
  tour(690,200,1.04)
  beffroi()
}
module.exports={enceinte,chateau,voute}
