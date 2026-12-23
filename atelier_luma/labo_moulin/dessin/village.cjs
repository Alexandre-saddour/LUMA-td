const {forme,v,h,gradient,ovale,lumiere,ligne,groupe,masque}=require('../../commun/pinceaux.cjs')
const {facade,pied}=require('./ile.cjs')
const {placer}=require('../../labo_nacre/dessin/vegetation.cjs')

function porte(){
  forme('M-51 9V-12C-51 -103 76 -96 75 -5L75 46H-51Z',v(-82,24,'3347a6','16358e'))
  forme('M-57 14V-13C-57 -106 67 -102 67 -9L65 46H-57Z',gradient(-37,-67,53,-9,'fff6d3','dfcad1','7f81d4'))
  forme('M-56 14L-55 -13C-54 -103 62 -98 62 -10L61 46H-56Z',h(-54,62,'d4c6ce','f0d7c6','d5b9c9'))
  forme('M-42 17V-11C-42 -81 48 -68 48 0V46H-43Z',v(-55,4,'172079','4044af'))
  forme('M-33 10V-9C-33 -68 48 -62 48 -3V40H-33Z',h(-29,50,'264ac1','3e48ba'))
  forme('M-27 21V-6C-27 -68 48 -62 48 -1V47H-27Z',v(-46,12,'f59205','ffca04','ffb304'))
  forme('M-21 25V-5C-21 -59 47 -52 47 0V43Z',v(-39,12,'ffc407','ffdc0b','ffcd0b'))
  ligne('M9 -49L8 30','ce620e',2.4,.74)
  ovale(3,-14,2.1,4.2,'d87015')
  ovale(15,-9,2,4.2,'d87015')
  lumiere(17,8,35,38,'fff85d',.29)
}
function hameau(){
  masque(facade,()=>{
    placer(142,639,1,porte)
    placer(270,680,.721,porte)
    placer(376,709,.578,porte)
  })
  ligne('M666 747'+pied,h(35,660,'66c866','81b635','769832','63b688'),2.8,.72)
}
function arceau(x,y,k){
  placer(x,y,k,()=>{
    forme('M-13 0V-14C-12 -37 12 -35 12 -14V0Z',v(-29,-4,'332383','5a59c9'))
    forme('M-10 0V-13C-10 -33 10 -32 10 -13V0Z',v(-27,-3,'ffb603','ffdc04'))
    lumiere(-2,-3,11,15,'fff368',.55)
  })
}
function tour(){
  // L'axe est à 105 px du sol. Le bâtiment reste fixe sous les ailes.
  ovale(2,-4,47,5,'468e52',.49)
  forme('M-32 0L-23 -70 -3 -101 26 -68 35 -3Q9 3 -32 0Z',h(-31,34,'fffef2','fff6df','f6e5e9','c4bcdc'))
  forme('M9 0L6 -65 26 -67 35 -3Z',v(-58,-3,'b0a7ce','e0d1db'))
  forme('M-23 -69Q-3 -124 23 -73L27 -64Q3 -57 -23 -64Z','7768ad')
  forme('M-24 -66Q-20 -106 0 -115Q14 -111 27 -66Q4 -62 -24 -66Z',h(-21,23,'04befd','003eef','002aa8'))
  forme('M-8 -70L-1 -108 7 -70Z','0679fa')
  forme('M-24 -70Q-5 -67 26 -70L27 -65Q0 -62 -24 -66Z','18268e')
  ovale(0,-105,9.3,17.4,v(-123,-90,'34d7fe','0036bd','00299e'))
  ovale(0,-105,11.8,11.5,h(-12,10,'00b7f5','0375dc','0538a5'))
  arceau(-.6,.5,.95)
  arceau(-.5,-39,.54)
  forme('M-7 -50Q-6 -54 -1 -48V-39H-7Z','263982')
}
function ailes(){
  for(let i=0;i<4;i++)groupe(c=>{
    c.rotate(i*Math.PI/2)
    forme('M-2 -2L-58 -30Q-59 -31 -57 -33L-33 -58Q-32 -60 -30 -58L2 -3Z',gradient(-36,-47,-19,-9,'fffaff','fff1d7','ffebd9'))
    forme('M-54 -30L-34 -55 -3 -5Z',v(-45,-8,'fff7e2','f7e4c9'),.54)
    ligne('M-56 -32L-32 -58 -12 -20','fffdf0',1,.98)
  })
}
function moyeu(){
  ovale(.9,2,9,8.8,'913d24',.48)
  ovale(0,0,9,8.9,gradient(-8,-5,7,5,'fff09d','ffd500','f49902'))
  ovale(-2,-3,6.6,6.1,'ffdd09')
  ligne('M-7 -4L-4 -7','fffcd7',2)
}
function maison(){
  ovale(6,-16,64,10,'268153',.29)
  forme('M-47 -16Q-46 -72 -5 -69L73 -33 73 -6 33 0Z',h(-49,70,'fef9eb','e3dadc','c7bbc9'))
  forme('M27 -40H73V-5L33 0Z',v(-33,-4,'7564a7','c1b6d2'))
  forme('M-47 -16C-44 -78 32 -74 33 -21V0Z',h(-43,30,'fff8df','ffffef','fce5d8'))
  forme('M-24 -12L-23 -26C-22 -53 13 -48 11 -22L10 -5Z','3e398e')
  forme('M-19 -11L-18 -26C-15 -47 12 -43 10 -22L9 -6Z',v(-38,-6,'ffc306','ffe000','ffb307'))
  ligne('M-4 -41L-5 -8M-19 -27L10 -22','743449',2.46)
  forme('M-56 -34Q-37 -97 36 -74Q83 -71 84 -22L32 -17Q23 -51 -1 -54Q-30 -57 -41 -30Z','34389c',.68)
  forme('M-55 -36C-39 -87 35 -84 56 -70Q84 -54 83 -25L40 -20Q9 -96 -48 -33Z',v(-76,-21,'009dff','054feb','002aa7'))
  forme('M18 -73Q72 -74 83 -28L44 -26Q42 -52 18 -73Z','0029a1',.33)
  forme('M-55 -37C-37 -94 36 -77 43 -26L34 -26Q5 -86 -46 -34Z',h(-46,39,'00a4fe','0575fe','004ceb'))
  forme('M-51 -34C-42 -75 24 -85 36 -25L33 -24Q-3 -87 -46 -34Z','08289e')
  ligne('M-55 -38Q-40 -81 20 -77','a5efff',2.5)
  ligne('M-52 -39C-27 -86 23 -79 39 -33','3cbaff',1.9)
  forme('M40 -69L40 -85 59 -80 57 -62 50 -62Z',h(41,59,'fffadc','fff3e3','cec2d9'))
  forme('M40 -80L58 -77 57 -72 40 -75Z','9987c0',.7)
  forme('M38 -81Q37 -91 47 -89L62 -85V-76Z',h(40,61,'fffff6','fff8ed','d4c1ce'))
}
module.exports={tour,ailes,moyeu,maison,hameau,porte}
