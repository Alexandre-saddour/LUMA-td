// Dessins en unités du modèle. Chaque sujet réutilisable a une origine locale.
const p=require('../../commun/pinceaux.cjs')
const {forme,ligne,ovale,v,h,gradient,lumiere,groupe,masque,patine}=p
const {ruban,amont,marquage}=require('../../commun/ruban_nacre.cjs')
const {marguerite}=require('../../labo_moulin/dessin/fleurs.cjs')
const {banc}=require('../../labo_nacre/dessin/habitat.cjs')
function poser(x,y,k,fn,ky=k,angle=0){
  groupe(c=>{c.translate(x,y);c.rotate(angle);c.scale(k,ky);fn()})
}
function pans(s,couleurs){
  masque(s,()=>{
    for(const [col,pts,op] of couleurs)forme(pts,col,op)
  })
}
function piste(type){
  const nuit=type==='arches', nacre=type==='lotus'
  const ep=nacre?4.3:nuit?18:13
  const dx=nacre?1.5:nuit?-1:10
  // Une tranche continue, même sous la face concave des virages.
  for(let i=4;i>0;i--)groupe(c=>{
    c.translate(i*dx/4,i*ep/4)
    forme(ruban,nacre?'3240aa':nuit?v(231,641,'1e31a0','1934ad','2138b4'):v(220,638,'2c45b1','3349b8','3346ab'))
  })
  forme(ruban,gradient(410,197,625,622,...(nuit?['d0bbe9','c4baf3','bfbcf5','cdbaf1']:nacre?['d6bfea','c7c1f3','bfc2f9','d7c0eb']:['d9bfe9','d0c0f1','cfc1f3','d3c0ed'])))
  masque(ruban,()=>{
    lumiere(710,316,348,216,'bebef6',.53)
    lumiere(851,571,384,146,'e9bedf',.36)
    lumiere(1137,291,264,285,nuit?'b8b8fb':'c5c6fd',.89)
    lumiere(1277,435,118,186,'e4bde9',.51)
    lumiere(181,410,96,98,'ffce9d',.94)
    lumiere(198,397,99,36,'ffc083',.42)
    patine(159,198,1429,637,10,.011)
    ligne(ruban,v(201,620,'b9b2e2','b291d8','a47fd5'),2,.62)
    ligne(amont,h(177,1450,'fff6ec','fff0f8','edeaff','f8f6ff'),1.85,.76)
    ligne('M457 513C448 449 515 387 604 387H723C781 387 817 358 817 323','eee4ff',1.72,.76)
    ligne('M1005 497V355C1005 282 1063 230 1135 230','e4e6ff',1.65,.84)
  })
  marquage()
}
function ombre(type){
  const k=type==='lotus'?.44:.87
  ovale(7.5,20,54,23,'172e99',k)
  ovale(3,18,48.5,19,'11187d',k)
  ovale(1,16,46,19,'171774',k)
}
function creux(x,y,w,b,nuit=false,releve=false){
  poser(x,y,w/36,()=>{
    if(releve){
      const flanc='M-63 7Q-57 -9 -34 -14Q1 -20 36 -11Q52 -4 57 13Q38 25 0 25Q-26 25 -63 7Z'
      forme(flanc,h(-61,55,...(nuit?['7988f1','4758d4','495bdf','2135bb']:['d5d3ff','a5abfa','a1abfa','5669da'])))
      pans(flanc,[[nuit?'3547be':'7682eb','M-52 -3L-32 4L-42 23H-65Z',.43],[nuit?'2239b9':'576fdf','M22 8L34 26H62L40 -5Z',.6]])
    }
    if(releve||b>8)ovale(0,1.3,46,15,nuit?'94aeff':'c0d0ff',releve?.66:.43)
    else ovale(0,-1.35,40,11.3,nuit?'90aaff':'cee3ff',.61)
    ovale(0,0,36,11,h(-36,35,...(nuit?['182890','1e329d','283fb5']:['2944b0','3046b0','3955c9'])))
    forme('M-16 9Q-12 0 29 -2L34 -4C45 5 19 14 -16 9Z',h(-16,35,nuit?'3043c1':'5670dd',nuit?'435bdc':'6681eb'),.74)
    ligne('M-29 -6Q-1 -16 26 -8','d6e5ff',1.1,.5)
  },b/11)
}
function galet(x,y,k=1,type='lilas',sens=1){
  poser(x,y,k*sens,()=>{
    const bleu=type==='bleu', clair=type==='coquille'
    ovale(8,-2,50,8,bleu?'112583':'2c47b3',.52)
    const s='M-42 -5C-33 -37 -11 -47 11 -39Q33 -34 40 -2Q17 5 -11 1Z'
    forme(s,gradient(-22,-36,3,-2,...(bleu?['96b7ff','4b68dc','243fbf']:clair?['fffddd','eeceeb','978ff2']:['e4deff','b6bbff','6169da'])))
    pans(s,[[bleu?'2238b0':clair?'8384e4':'505dcd','M-24 0Q-5 -39 31 -30L43 -5V5H-22Z',.73],
      [bleu?'3758d4':clair?'aaa4f6':'8691f1','M-28 1L-14 -24L7 -17L1 3Z',.7],
      [bleu?'d3e2ff':clair?'fffae8':'dcd7ff','M-51 -7Q-27 -12 -15 -19Q17 -34 31 -31L-8 -55H-47Z',.87]])
  },k)
}
// Couronnes arrondies en deux ou trois étages pour les pieds de falaise.
function buisson(froid=false){
  const dos=froid?['1bcbc4','00a8b8','006096']:['49d576','0da676','006e77']
  const li=froid?'05adae':'37bd73'
  const s='M-58 -3Q-58 -25 -34 -21C-26 -45 -3 -48 7 -29Q30 -43 34 -21Q54 -22 58 -4Q-4 3 -58 -3Z'
  forme(s,gradient(-15,-43,3,-1,...dos))
  masque(s,()=>{
    forme('M-61 -3Q-40 -32 -28 -15Q-23 -38 3 -29L6 -45L-49 -47Z',li)
    forme('M-32 1Q-28 -29 -9 -19C3 -37 21 -34 28 -12Q48 -25 57 3Z',v(-27,0,froid?'007ca4':'07897a','005477'))
    forme('M-19 2Q-8 -18 13 -9Q25 -22 41 -1Z','004070',.39)
  })
}
function massif(x,y,k=1,froid=false,sens=1){
  ovale(x+k*9,y-k*3,59*k,7*k,froid?'192692':'2149b3',.52)
  poser(x,y,sens*k,()=>buisson(froid),k)
}
function fleur(x,y,k=1,froid=false){
  massif(x,y,k,froid)
  marguerite(x-8*k,y-34*k,.69*k)
  marguerite(x+25*k,y-23*k,.43*k)
}
function disque(x,y,r,vitre=true){
  ovale(x,y,r+4,r+4,'4d43a8')
  ovale(x-1,y,r+2,r+2,'121780')
  ovale(x,y,r,r,v(y-r,y+r,'ffb607','fff83c','ffbf0b'))
  lumiere(x-1,y,r,r,'fff884',.56)
  if(vitre)ligne([[x,y-r],[x,y+r],[x,y],[x-r,y],[x+r,y]],'452b83',r*.16)
}
function porte(x,y,k=1,teinte='fff3de'){
  poser(x,y,k,()=>{
    forme('M-33 0V-19C-33 -69 32 -68 32 -19V1Z',h(-33,33,'caadd6',teinte,'ffd4bc'))
    forme('M-24 0V-18C-24 -55 20 -55 20 -19V1Z','1c1e7a')
    forme('M-18 0V-19C-18 -51 17 -49 17 -19V1Z',h(-18,17,'ff8f00','ffdb04','ffeb0b'))
    lumiere(0,-15,28,26,'ffe648',.67)
  })
}
function casque(){
  ovale(0,0,26.4,26.3,gradient(-14,-18,22,12,'ffffff','fffcfa','f4e3eb'))
  forme('M-24 7Q-20 27 16 19Q-2 34 -17 22Z','afa1d0')
  ovale(16,0,5.6,7.3,'dbcadd')
  ovale(-10,3,17.1,17.6,v(-13,20,'081867','0627a7','112ccc'))
  ovale(-9,2,15,15,'00166a')
  poser(-18,-3,1,()=>ovale(0,0,3.8,5.7,'ffffff'),1,.42)
  ovale(-13,-7,1.5,1.5,'fffeff')
}
function tronc(){
  forme('M-17 1Q-16 -23 -33 -32Q-55 -41 -58 -63L-50 -64Q-48 -47 -27 -45Q-38 -55 -36 -73H-29Q-23 -43 -11 -41Q-2 -57 -10 -79H3Q12 -65 3 -47Q29 -50 39 -80L52 -72Q44 -57 36 -51Q63 -52 70 -64L77 -56Q58 -40 24 -39Q-2 -32 11 0Z',v(-67,1,'091863','001857','031675'))
}
function pommier(){
  // Ramure élancée des cerisiers du crépuscule.
  const dos='M-118 -77Q-114 -103 -86 -101Q-83 -131 -47 -126C-28 -163 25 -164 48 -137C68 -148 104 -140 103 -109Q138 -105 132 -76Q125 -47 60 -49Q12 -46 -13 -50Q-120 -21 -118 -77Z'
  forme(dos,h(-110,114,'ffb6ca','ff9aba','ff8ab4'))
  masque(dos,()=>{
    for(const [x,y,a,b] of [[-89,-57,29,25],[-52,-66,32,28],[-32,-84,31,20],[5,-91,37,29],[51,-78,33,26],[88,-72,29,24],[111,-58,30,27]]){
      ovale(x,y,a,b,v(y-b,y+b,'ff679b','fa508b'))
      ovale(x-3,y-3,a*.9,b*.86,'ff6499')
    }
    lumiere(-59,-121,82,45,'ffc5d4',.39)
  })
  forme('M-19 0Q-17 -32 -46 -39Q-61 -41 -68 -53Q-39 -41 -30 -45L-44 -67Q-33 -53 -26 -56L-12 -67Q-27 -43 -5 -38L11 -62L5 -79L20 -71L49 -81Q14 -61 11 -46Q48 -52 72 -79L78 -75L68 -63Q92 -61 109 -68Q90 -55 59 -54Q24 -35 10 -31Q-3 -21 5 0Z',v(-84,0,'121e75','011563','011b70'))
}
function lotier(){
  ovale(1,5,39,11,'025b86',.79)
  ovale(0,1,38,10,v(-8,10,'8fcb04','46a127'))
  for(const s of [-1,1])poser(0,0,s,()=>{
    forme('M0 0Q-20 4 -29 -20Q-11 -24 0 -7Z',v(-23,0,'fffcfa','fffcdc'))
    forme('M-4 -1Q-13 -21 0 -33Q15 -24 2 -1Z','fffdfa')
  },1)
  ovale(0,-7,7.9,8.7,v(-16,0,'fff122','ffac00'))
}
module.exports={...p,poser,pans,piste,ombre,creux,galet,buisson,massif,fleur,disque,porte,casque,tronc,pommier,lotier,banc,marguerite}
