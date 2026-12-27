const {forme,v,h,gradient,ligne,ovale,lumiere,plans,masque,poser}=require('../bambous/pinceaux.cjs')

// Le pivot commun à la pierre et à sa lumière est l'angle au sol.
// Inverser le signe de l'échelle horizontale pour l'autre rive.
function pierre(){
  ovale(-3,-4,63,12,'194422',.45)
  ovale(0,-6,51,9,'153b2b',.48)
  // Les petites arches restent transparentes sur la mousse.
  plans([
    ['2f432f','M-37 -10L-27 -34L23 -42L46 -12L12 -3Z'],
    [gradient(-32,-12,6,-36,'fbba91','c37f8e','774b72'),'M-37 -9Q-36 -23 -25 -34L11 -31L12 0L-5 -3Q-6 -19 -19 -14Q-23 -13 -24 -8Z'],
    [gradient(12,-5,50,-35,'514473','32386b','212855'),'M11 -31L32 -39Q46 -27 46 -8L35 -5Q34 -19 25 -15Q20 -12 23 -4L12 0Z'],
    ['422f54','M-30 -37L34 -40L34 -29L12 -26L-28 -29Z',.74],
    [h(-49,55,'ffb6a8','bc8091','795980','383363'),'M-47 -50Q-31 -57 39 -62Q52 -61 53 -55L52 -45Q47 -39 13 -33L-43 -38Q-49 -39 -47 -50Z'],
    [v(-52,-36,'ffdab2','de8e9b'),'M-47 -50L13 -47L13 -33Q-18 -33 -46 -38Z'],
    [h(-41,45,'ffedae','ffc49b','bd8299','996889'),'M-47 -49Q-41 -60 -32 -58L34 -63L53 -56Q41 -50 11 -46Z']
  ])
  ligne('M-46 -47L-46 -39M-44 -49L12 -46L42 -51','ffd8aa',2.4,.8)
  lanternon()
}

// Le chapeau et le foyer se reflètent ensemble. Au fond, le pied est
// vu de trois quarts moins prononcés, presque de face. La jointure
// revient sous le milieu de la tablette et l'ombre tient sur le gazon.
function pierreDuFond(){
  ovale(-1,-5,50,5.4,'235131',.6)
  ovale(-3,-8,55,5,'315027',.47)
  plans([
    [h(-34,27,'578121','394742','23464c'),'M-44 -8L-35 -31L31 -33L41 -9L-1 -1Z'],
    [gradient(-36,-12,-12,-33,'c99a8b','b78688','855d77'),'M-45 -8Q-45 -25 -33 -36L-1 -34V0L-15 -1Q-15 -15 -25 -15Q-31 -14 -34 -7Z'],
    [v(-37,-3,'303460','454679','444b75'),'M-1 -34L31 -35L42 -7L34 -7Q22 -28 15 -4L-1 0Z'],
    ['fcbca3','M-33 -36Q-45 -24 -45 -8L-42 -9Q-41 -21 -33 -26Z'],
    ['342944','M-34 -40L34 -39L31 -31L-3 -28L-35 -33Z',.64],
    [h(-49,47,'c18c88','925d78','65567c'),'M-46 -54Q-54 -49 -47 -39L0 -33L40 -36Q49 -38 46 -53Z'],
    [v(-49,-34,'ce948e','ad7680'),'M-47 -50L0 -46L-1 -34Q-26 -34 -47 -40Z'],
    [h(-47,46,'eb9d8e','ffca9d','bc8a7e'),'M-49 -50Q-48 -57 -34 -59L35 -58Q48 -57 46 -51L-1 -46Z']
  ])
  ligne('M-46 -50Q-27 -46 -1 -46L40 -51','ffd8aa',1.8,.65)
  lanternon()
}

function lanternon(){
  forme('M-37 -95L40 -94L37 -60Q-2 -46 -36 -57Z',v(-94,-57,'a13e37','ed6515','ff9c00','f47f24'))
  forme('M-36 -92L12 -90L12 -55L-34 -58Z',v(-92,-52,'ed7915','ffad0a','fb9639'))
  for(const [x,y,a,b] of [[-33,-82,13,22],[-16,-81,20,24],[18,-82,15,23]]){
    poser(x,y,a/20,()=>{
      forme('M0 3Q0 0 4 0L18 1Q20 1 20 4V22Q19 24 16 24L3 23Q0 22 0 18Z',v(0,23,'ffe445','fffa9d','ffce2a'))
      forme('M1 11L17 12L19 21L3 22Z','fffac0',.85)
      ligne('M2 3L2 17M4 20L17 21','ffffdf',1.25,.78)
    },b/24,x>0?-.2:.05)
  }
  lumiere(-4,-69,66,34,'ffb612',.36)
  forme('M-56 -111Q-25 -122 -16 -128H13Q30 -120 54 -112Q65 -98 50 -95Q15 -76 -46 -92Q-64 -95 -56 -111Z',h(-58,61,'ffc49f','b57696','76558b','393869'))
  forme('M-57 -106L-57 -99Q-53 -88 14 -87L13 -98Z',v(-107,-88,'d09592','925d85'))
  forme('M-58 -107Q-50 -113 -31 -118L-8 -130H11Q27 -121 57 -111Q64 -103 12 -95Q-58 -95 -58 -107Z',h(-58,58,'ffdab1','e79595','866299','574780','785990'))
  forme('M-46 -105L-6 -128L5 -126Q10 -109 15 -99Q-26 -97 -46 -105Z',v(-129,-99,'925e82','bd8190'))
  forme('M8 -125Q44 -116 53 -107L18 -99Z',v(-125,-98,'443869','74558e'))
  ligne('M-54 -108Q-58 -99 9 -97','ffdbb0',3.2)
  ligne('M-57 -108Q-40 -114 -11 -129','ffe1b6',2.5)
  ovale(0,-128,19,6,'393157')
  forme('M-18 -138Q-16 -143 0 -151L17 -141L17 -129Q0 -122 -19 -131Z',h(-19,18,'c07b91','7b5980','403664'))
  forme('M-19 -137Q-16 -144 0 -151L17 -140L4 -135Z',h(-20,17,'fff3be','e8a39c','776096'))
  forme('M-17 -137Q-12 -146 0 -151L-4 -141Z','ffdeb0')
  ligne('M-15 -129Q-6 -125 15 -128','392452',2.8)
}
function halo(){
  lumiere(-1,0,66,42,'ff8530',.36)
  lumiere(-12,0,31,20,'ffe463',.42)
  lumiere(25,-3,19,18,'ffd636',.43)
  lumiere(-5,21,41,9,'ffb82b',.24)
}
module.exports={pierre,pierreDuFond,halo}
