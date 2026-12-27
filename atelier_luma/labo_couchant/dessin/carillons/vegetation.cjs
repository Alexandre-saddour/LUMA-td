const {poser,forme,ligne,v,h,gradient,masque,ovale,lumiere}=require('../bambous/pinceaux.cjs')

function buisson(x,y,w,b,ton=0){
  const [base,ventre,haut,creme]=[
    ['002f38','064639','456c22','d9b311'],
    ['00232e','013b36','165035','74971d'],
    ['022b3b','064553','254d4d','89783b'],
    ['142e2c','2c5032','9e9416','ffd038']
  ][ton]
  poser(x,y,w/142,()=>{
    const s='M-70 -8Q-76 -28 -55 -33Q-50 -54 -29 -47C-22 -62 12 -74 31 -48Q53 -48 56 -31Q79 -22 68 -5Q60 5 19 3Q-3 -1 -26 6Q-58 5 -70 -8Z'
    forme(s,v(-58,5,haut,ventre,base))
    masque(s,()=>{
      forme('M-65 -3Q-65 -30 -42 -30Q-26 -45 -6 -37Q15 -52 31 -36Q45 -42 62 -22Q78 -21 71 1Q42 -20 27 -14Q8 -30 -14 -21Q-28 -27 -36 -15Q-49 -20 -65 -3Z',v(-50,-6,haut,ventre,base))
      forme('M-76 -22Q-65 -47 -43 -45Q-25 -78 19 -66Q45 -64 65 -33L78 -20Q54 -33 42 -26Q35 -40 6 -37Q-15 -51 -36 -30Q-55 -35 -76 -22Z',v(-62,-27,haut,ventre))
      forme('M-70 -22Q-65 -41 -45 -39Q-32 -54 -14 -51Q12 -69 27 -44Q36 -48 51 -39L71 -19Q54 -50 40 -43Q28 -75 -28 -70L-54 -53Z',h(-71,60,haut,creme,haut))
      ligne(s,v(-60,-29,creme,haut+'00'),5,.9)
    })
  },b/63)
}

function lame(x,y,w,b,chaud=0){
  poser(x,y,w/54,()=>{
    const sommet=chaud?'ffc126':'cdb10d'
    forme('M-4 0C-4 -24 20 -65 54 -52C34 -51 8 -34 4 0Z',v(-54,-1,sommet,'889307','4a771d','033b31'))
    forme('M0 0Q11 -51 54 -52C32 -48 12 -32 4 0Z',v(-52,0,'ffcc16','709213','275820','03342c'))
    forme('M3 -28Q27 -67 54 -52Q27 -58 3 -28Z',v(-55,-26,chaud?'ffea5d':'f6cc0c','ffb90900'))
  },b/54)
}
function herbe(x,y,k=1,sens=1){
  poser(x,y,k*sens,()=>{
    ovale(0,0,50,6,'143c25',.46)
    for(const [w,b] of [[-55,29],[50,37],[-37,45],[29,54],[12,39],[-13,61],[56,20],[-45,11]])lame(0,0,w,b,b>45)
  },k)
}

// Épi souple. Les barbes naissent de la tige avec un pas décroissant,
// le dernier brin se prolonge au-delà du panache.
function plume(x,y,k,a){
  poser(x,y,k,()=>{
    forme('M-2 1Q-6 -68 17 -104Q1 -67 2 0Z',v(-104,0,'ffb21f','ffc120','928b0e','254420'))
    forme('M4 -69C6 -97 35 -129 83 -123Q36 -119 4 -69Z',v(-122,-73,'fff7bd','ffaf51','e3882d'))
    const barbes=[
      [5,-74,12,-104,17,-112,11,-94],[9,-88,27,-120,27,-116,15,-97],
      [18,-98,38,-127,42,-124,24,-108],[32,-111,57,-129,60,-127,43,-118],
      [42,-116,76,-126,85,-117,65,-121],[32,-111,74,-120,77,-109,53,-115],
      [23,-103,57,-115,69,-107,45,-109],[14,-92,48,-111,72,-96,42,-102],
      [11,-87,45,-104,62,-93,41,-99],[8,-81,35,-98,51,-88,32,-92],
      [5,-73,25,-95,42,-83,25,-87]]
    for(const [i,[u,t,c,d,p,q,j,m]] of barbes.entries()){
      const s='M'+u+' '+t+'Q'+c+' '+d+' '+p+' '+q+'Q'+j+' '+m+' '+u+' '+(t+4)+'Z'
      forme(s,gradient(u,t,p,q,'f29636','ffb65f',i%3?'ffe795':'fff0b5'))
      if(i>2)ligne('M'+u+' '+t+'Q'+c+' '+d+' '+p+' '+q,'ffedb5',1.26,.86)
    }
    forme('M4 -73Q17 -119 71 -123C40 -117 20 -105 4 -73Z',v(-118,-72,'fffcd7','fff3a2','ffaa40'))
    forme('M10 -90Q38 -116 73 -96Q37 -111 10 -90Z','fff3b1')
  },k,a)
}
function roseaux(x,y,k=1,angle=0,mode=0){
  poser(x,y,k,()=>{
    for(const [u,w,b] of [[-12,-48,42],[-14,-42,69],[10,56,52],[8,43,69],[16,73,28],[-7,-23,54],[0,29,55],[-23,-56,24],[24,54,23]])lame(u,0,w,b,1)
    if(mode!==2)plume(-8,-1,.89,-.27)
    if(mode!==1)plume(9,-1,1,.04)
    if(mode===0)plume(27,0,.81,.19)
    for(const [u,w,b] of [[-10,-24,38],[10,38,47],[0,20,45],[22,45,19],[-5,-47,20]])lame(u,0,w,b,0)
  },k,angle)
}
function feuille(x,y,w,b,a,ton=0){
  const [noir,sombre,vert,jaune]=[
    ['032926','25591b','729010','e8c708'],['002426','003537','0c4934','386523'],
    ['33571c','718600','c3ad00','ffe11d'],['012f35','0b4729','386724','7e8d0b']
  ][ton]
  poser(x,y,w/66,()=>{
    forme('M0 0Q23 -45 66 -1Q27 28 0 0Z',v(-19,15,vert,sombre,noir))
    forme('M0 0Q29 -17 66 -1Q25 -43 0 0Z',v(-23,2,jaune,vert,sombre))
    forme('M1 -1C12 -17 33 -28 65 -2Q37 -20 20 -11Z',h(2,61,jaune,vert,jaune))
    forme('M0 0Q31 -15 64 -1Q26 -8 0 2Z',h(2,63,noir,sombre,vert))
  },b/36,a)
}
function ombelle(x,y,w,b,ton=0,a=0){
  const [fond,moyen,bout]=[
    ['bf0632','f52146','ff564e'],['f75c56','ff8c76','ffae7e'],
    ['f78c44','ffca83','ffeabc'],['cb062f','e8153b','fa3546']
  ][ton]
  poser(x,y,w/46,()=>{
    for(const [i,t] of [-.54,.79,2.1,3.54,4.96].entries()){
      poser(0,0,i===3?.84:1,()=>{
        forme('M0 4Q-17 -12 -8 -20C-4 -26 10 -24 10 -15Q9 -5 0 4Z',v(-22,3,bout,moyen,moyen,fond))
        forme('M-10 -13Q-10 -23 2 -23Q-6 -21 -10 -13Z','ffbf6b',.86)
      },i%2?.91:1,t)
    }
    ovale(0,-1,4,3.2,ton<2?'ffae24':'ff9d20')
    for(const [u,t] of [[-4,-3],[0,-5],[4,-3]])ovale(u,t,1.5,2,ton===2?'fff3b5':'ffcd50')
  },b/45,a)
}
module.exports={buisson,herbe,lame,roseaux,feuille,plume,ombelle}
