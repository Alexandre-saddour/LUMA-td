const {forme,ligne,v,h,gradient,ovale,lumiere,groupe}=require('../../commun/pinceaux.cjs')

function feuille(){
  ovale(0,4,36,13,'0068ad',.62)
  ovale(0,2,35.2,12.7,'035467')
  ovale(0,.1,35.2,12.5,v(-15,13,'009e6d','00996a','007456'))
  forme('M-34 2Q-8 -3 2 6Q13 -16 34 3Q13 17 -16 11Z','009865',.25)
}
function feuille_fendue(){
  ovale(0,4,39,13,'006eb4',.6)
  forme('M-24 10L0 5L-29 8C-59 -5 -18 -14 14 -11C53 -7 44 14 10 15Z','02425b')
  forme('M-24 10Q-20 6 -6 4Q-20 2 -32 8C-56 -4 -16 -18 13 -13C49 -9 48 10 11 12Z',gradient(-34,-8,26,6,'008a63','019967','00805c'))
}
function lotus(){
  ovale(0,8,90,25,'006cab',.7)
  ovale(0,3.8,89,23.5,'00425a')
  ovale(0,0,88.5,23,v(-22,25,'005664','006853','008056'))
  forme('M-83 1Q-61 0 -43 10Q-11 13 -22 5Q-1 10 15 10Q60 8 83 0Q41 35 -83 1Z','009359',.79)
  ovale(2,-3,75,13,'00495a',.75)
  lumiere(-2,-4,68,25,'024067',.84)
  const axial='M0 -84C-36 -61 -23 -34 0 -23C23 -42 29 -65 0 -84Z'
  for(const s of [-1,1])groupe(c=>{
    c.scale(s,1)
    forme('M-45 -75Q-13 -65 -12 -38Q-17 -12 -37 -13Q-59 -44 -45 -75Z',h(-52,-17,'ffdddf','fff7e2','fff5e0','ffffff'))
    forme('M-74 -48Q-49 -47 -30 -15L-29 4Q-70 0 -74 -48Z',v(-48,4,'fff8e9','ffe4ec','f69dce'))
    forme('M-74 -48Q-43 -45 -26 -12Q-44 -15 -74 -48Z','fff8ec')
  })
  forme(axial,v(-84,-29,'fffefd','fff6d8','ffefec'))
  forme('M-19 -41Q-2 -67 21 -41L2 -12Z',gradient(-3,-54,5,-11,'fff00a','ffd300','ff9c02'))
  forme('M-15 -44Q-3 -58 12 -51L-10 -40Z','fff61e')
  lumiere(0,-38,26,21,'ffc904',.81)
  for(const s of [-1,1])groupe(c=>{
    c.scale(s,1)
    forme('M-34 -49Q-9 -40 0 -20Q10 10 -15 7Q-49 -1 -34 -49Z',v(-49,6,'fffcf0','fff4e1','ffd3e4'))
    forme('M-39 -25Q-23 -22 0 3Q-23 23 -39 -25Z',v(-24,7,'ffe0e9','ffc6e0'))
    ligne('M-34 -49Q-13 -44 -2 -23','fffffb',1.67)
  })
}
module.exports={lotus,feuille,feuille_fendue}
