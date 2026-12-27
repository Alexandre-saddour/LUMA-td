const {forme,v,h,gradient,ligne,ovale,lumiere,poser,disque,galet,massif}=require('../../labo_trois_lunes/dessin/nacre.cjs')
const {bouquet,touffe,liane}=require('../../labo_nacre/dessin/vegetation.cjs')

function porte(){
  forme('M-54 1V-27C-54 -96 54 -94 54 -27V1Z',h(-54,54,'313093','7a79e3','5165d4'))
  forme('M-41 0V-28C-41 -85 43 -85 43 -28V0Z',h(-41,43,'f5cbba','ffe9c3','fbb5a1'))
  forme('M-33 0V-28C-33 -75 32 -75 32 -28V1Z','222082')
  forme('M-28 0V-27C-28 -66 26 -66 26 -27V1Z',h(-28,27,'ff940f','ffd719','ffe53e','ffa313'))
  for(let x=-15;x<22;x+=16)ligne([[x,0],[x,-45]],'e5770a',1.8,.72)
  ovale(14,-16,3.8,4.1,'ae3d2c')
  ovale(13,-17,2,2,'fff29e')
  lumiere(-2,-21,56,51,'ffc136',.51)
  for(let n=0;n<3;n++){
    const x=-n*8,y=n*8,w=38+n*3
    forme([[x-w-5,y+5],[x+w-5,y+5],[x+w-5,y+12],[x-w-5,y+12]],h(x-w,x+w,'6566c5','a28dec','6059b8'))
    forme([[x-w,y],[x+w,y],[x+w-5,y+5],[x-w-5,y+5]],h(x-w,x+w,'ffdace','fff3cf','ffdac4'))
  }
  lumiere(-8,8,55,18,'ffe47a',.61)
}
function courrier(){
  // Une boîte aux lettres sur le palier du relais aérien.
  ovale(3,0,23,5,'33389b',.5)
  ligne('M0 0V-28','462885',7)
  ovale(0,0,9,3.8,h(-9,9,'4340ae','735084','331992'))
  forme('M-18 -21V-37Q-18 -51 -4 -51H12Q23 -51 23 -39V-21Z',v(-50,-21,'ff977f','ff4a53','c02d65'))
  forme('M-17 -23V-38C-17 -54 5 -54 5 -38V-23Z','ff7554')
  ligne('M-12 -37H0','66215b',3.2)
  ligne('M14 -35V-60','421963',2.4)
  forme('M13 -61H28L25 -56L28 -51H13Z','ffbe00')
  ovale(14,-35,3.7,3.7,'ffcb16')
}
function relais(){
  poser(329,771,.84,porte)
  disque(238,715,21)
  lumiere(238,715,44,44,'ffdf4a',.36)
  touffe(255,768,.67,true)
  galet(187,754,.69,'bleu')
  bouquet(210,764,.55)
  galet(455,799,.71,'bleu')
  massif(448,809,.86,true)
  bouquet(469,807,.51,false)
  galet(492,823,.48)
  poser(397,805,.91,courrier)
  for(const [x,y,a] of [[292,798,15],[273,811,12],[311,822,15],[350,828,13]])
    ovale(x,y,a,a*.32,'fff4de',.65)
  liane(135,619,.78)
  liane(189,647,.44)
  liane(455,743,.4)
  touffe(137,620,.7,true)
  massif(177,642,.59)
  bouquet(185,644,.45)
  bouquet(449,745,.37,false)
}
module.exports={relais}
