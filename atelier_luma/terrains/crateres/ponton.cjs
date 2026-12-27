// Le petit pêcheur de la troisième carte regarde son bouchon. Les articulations
// partagent le repère du personnage assis de l’étude des Lotus.
const {forme,v,h,gradient,ligne,ovale,poser,casque}=require('../../labo_trois_lunes/dessin/nacre.cjs')

function pieu(x,y,profondeur){
  poser(x,y,1,()=>{
    if(profondeur){
      ovale(0,profondeur,9,2.4,'0384a8',.72)
      forme([[ -4,0],[4,0],[4,profondeur+5],[-4,profondeur+3]],'007db1',.77)
      forme([[-4.5,0],[4.5,0],[4.5,profondeur],[-4.5,profondeur-2]],h(-4,5,'95400c','dd7213','88351b'))
    }
    forme('M-4.5 0V-12H4.5V0Q1 3 -4.5 0Z',h(-5,5,'c0540c','fa9926','bd4a07'))
    ovale(0,-12,4.6,2.1,'ffdf7b')
  })
}

function ponton(){
  // La première planche prend appui sur la lèvre crème. Le dernier pieu
  // s’arrête avant la rive proche, y compris au niveau de son reflet.
  forme('M753 836L814 824L901 837L838 869L770 856Z','03779f',.55)
  pieu(777,833,18)
  pieu(819,851,16)
  pieu(882,832,22)
  forme('M721 814L773 803L896 821V832L817 852L721 825Z',v(811,851,'f99823','de740b','a3430c'))
  forme('M721 814L817 840V852L721 825Z',h(721,816,'f69322','ffd353','ef8116'))
  forme('M721 814L772 802L897 821L817 841Z',h(721,897,'ffb835','ffe98f','ffb432'))
  for(let i=1;i<=6;i++){
    const t=i/7
    ligne([[721+96*t,814+27*t],[772+125*t,802+19*t]],'d87819',1.45)
    ligne([[721+96*t,816+27*t],[721+96*t,822+27*t]],'e4630b',1.3)
  }
  ligne('M724 814L817 841L896 821','fff09d',1.4)
  pieu(729,816,0)
  pieu(775,804,0)
  pieu(890,822,0)
  ovale(841,835,35,5.6,'392166',.50)
}

function corps(){
  forme('M-18 -38L-22 -15Q-22 4 -8 2L22 -3L19 -29Z','003398')
  forme('M-15 -35Q-18 -15 -19 -9Q0 3 19 -15L15 -38Z',h(-19,18,'b6c8ff','fffffe','fff1ee'))
  ligne('M-18 -31Q-3 -21 11 -29','092890',4)
  forme('M-22 -22Q-27 -8 -19 -7Q-12 -5 -11 -17Z','f5f4ff')
  ovale(-19,-8,6.2,4.9,'1448e3')
}

function botte(){
  forme('M-7 -4C-10 -10 12 -14 14 2L16 13L4 15L2 4Q-8 7 -7 -4Z',v(-6,11,'fffdf6','ddd8fe','b1afee'))
  forme('M3 9Q12 4 18 12C28 19 16 24 6 19Z',v(8,21,'1351ec','00167b'))
}

function tete(){
  poser(1,-25,-1,casque,1)
  ovale(-23,-19,7.7,9.4,'ffc800')
  ovale(-24,-19,4.6,5.5,'fff674')
}

function canne(){
  ligne('M0 0L15 5','bdc7f7',12)
  ligne('M0 -1.5L15 3.5','fffefc',9.5)
  // L’anneau terminal, en (120, -43), porte la ligne tracée dans Godot.
  ligne('M11 8Q79 -61 120 -43','38236b',4.4)
  ligne('M12 6Q79 -62 120 -44','ffd55d',2.4)
  ligne('M9 10L32 -10','90431f',6)
  ligne('M9 8L31 -11','f69a35',3)
  ovale(29,1,6.4,6.4,'103398')
  ovale(30,0,4.5,4.5,'ffac1d')
  ovale(31,-1,2.3,2.3,'fff9ae')
  ovale(16,3,7.7,7.9,gradient(13,-3,19,10,'216aed','072ea3'))
  ovale(120,-43,3.8,3.8,'172385')
  ovale(120,-43,1.9,1.9,'fff6a2')
}

// Le point d'assise est lié à la dernière planche du ponton.
const quai=[-253,-14]
const siege=[837+quai[0],836+quai[1],.86]
const axe=(x,y)=>[siege[0]+x*siege[2],siege[1]+y*siege[2],siege[2]]
const pecheur=[
  ['Pecheur',[-31,-44,60,54],corps,siege],
  ['BotteDroite',[-13,-15,41,43],botte,axe(16,-8)],
  ['BotteGauche',[-13,-15,41,43],botte,axe(2,-3)],
  ['Canne',[-12,-59,145,82],canne,axe(10,-20)],
  ['Casque',[-36,-57,70,69],tete,axe(0,-30)]
]
module.exports={ponton:()=>poser(...quai,1,ponton),pecheur}
