// Le palais des Volutes. Les lanternes des tours donnent la même lumière
// que la rosace, jusque dans les reflets des toits de verre.
const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,etoile}=require('../pont/glace.cjs')

function or(x,u){
  return h(x,u,'c16a42','ffbe5a','fff8b6','ffc251','c65f28')
}
function baie(x,y,k){
  poser(x,y,k,()=>{
    const s='M-5 0V-12Q-5 -19 0 -21Q5 -19 5 -12V0Z'
    ligne(s,'542973',3.3)
    forme(s,v(-21,0,'fffdd7','fff770','ff8413'))
    ligne(s,'ffb858',1.2)
    ligne('M-5 -7H5M0 -7V0','b54626',.9)
    lumiere(0,-11,15,23,'ffc642',.66)
  })
}

function toit(y,k){
  poser(0,y,k,()=>{
    const d='M-31 0C-12 -17 -11 -52 0 -64C11 -52 13 -17 31 0Q0 14 -31 0Z'
    forme(d,h(-26,28,'39308d','534be2','10c5f6','286bee','431c99','5172e8'))
    masque(d,()=>{
      forme('M-33 -6L-1 -70Q-10 -23 -24 7Z','a2f5ff')
      forme('M2 -64Q1 -18 13 12L33 -1Z',v(-44,5,'1c4db8','4a179e'))
      forme('M-14 -29Q-4 -57 0 -65L11 -36Q3 -44 1 -42Q0 -32 -3 -36Q-5 -34 -8 -34Q-11 -28 -14 -29Z',v(-58,-26,'ffffff','dafaff'))
      forme('M-6 7Q-3 -17 0 -44Q0 -12 7 -5Z',v(-51,4,'a2faff','6bfaff00'),.96)
      ligne('M-3 -47Q-8 -13 -14 5M1 -61Q7 -18 18 7','ffdf8d',1.35)
      forme('M-31 -8Q-28 -7 -22 -8Q-15 -13 -8 -8C-1 0 12 -14 16 -8Q21 -7 33 -10V5Q16 -2 6 1Q-7 4 -14 -3Q-24 0 -31 3Z',v(-12,4,'ffede4','f8ffff','77c1ff'))
    })
    ligne(d,v(-63,6,'fff5ca','6570e2','242475'),1.8)
    ligne('M-31 0Q-1 14 31 0',or(-30,30),4.6)
    ligne('M-30 -2Q-1 11 31 -2','fff0b7',1.6)
    ligne('M0 -61V-77','eda243',3)
    ovale(0,-62,3.8,4,or(-3,4))
    etoile(0,-77,6,'ffeb92')
    ovale(0,-77,1.9,1.9,'ffffff')
  })
}
function tour(x,y,k,hauteur){
  poser(x,y,k,()=>{
    const s='M-23 0Q0 7 23 0V-'+hauteur+'H-23Z'
    forme(s,h(-23,23,'6764c9','afddff','ffecec','9ebcff','726adc','4438a5'))
    masque(s,()=>{
      forme(s,v(-hauteur,1,'26278fd9','a8f3ff00','46379599'))
      for(let j=0;j<2;j++){
        const a=-hauteur+35+j*33
        if(a<-3){
          baie(-9,a,.81)
          baie(6,a+2,.84)
          baie(18,a,.59)
          ligne('M-24 '+(a+3)+'q23 7 48 0','8880de',2.4)
        }
      }
      for(const u of [-21,-17,13,22])ligne([[u,3],[u,-hauteur]],'ecffff',1.9,.65)
    })
    ovale(0,-hauteur+4,26,6,'413999')
    ovale(0,-hauteur,28,6,or(-27,27))
    toit(-hauteur-3,1)
  })
}

function rosace(){
  ovale(0,0,20,20,'49338b')
  ovale(0,0,18,18,or(-19,18))
  ovale(0,0,15,15,v(-16,17,'2121a1','7c3ac0','fd7398'))
  for(let i=0;i<8;i++){
    poser(0,0,1,()=>{
      forme('M0 -15Q6 -8 0 -1Q-6 -8 0 -15Z',v(-14,-1,'ffffff','ffdc66','ff8f2d'))
    },1,i*Math.PI/4)
  }
  ovale(0,0,4.7,4.7,'fffbd2')
  lumiere(0,0,37,35,'ffb031',.39)
  etoile(0,0,10,'fffeff')
}

function chateau(){
  lumiere(0,-82,172,140,'b688ff',.53)
  for(const [x,k] of [[-128,.66],[118,.72],[-91,.79],[78,.87]]){
    tour(x,-26,k,66+Math.abs(x)%29)
  }
  tour(-37,-34,.74,105)
  tour(41,-37,.70,106)
  tour(0,-41,1.06,78)
  forme('M-133 -64L-49 -77L0 -86L60 -74L134 -63V-2H-134Z',
    h(-127,131,'7064ce','88b4fa','a7aeff','a99bf5','706ad4'))
  for(const x of [-126,-109,-93,-77,-58,58,77,93,109,126]){
    baie(x,-19+Math.abs(x)*.04,1.35)
  }
  forme('M-136 -46L-120 -74L-12 -92L0 -124L20 -89L116 -72L139 -45Q28 -50 0 -96Q-42 -52 -136 -46Z',
    v(-106,-40,'0845b0','35269c','5d58e8','50bcff'))
  const l='M-137 -45Q-47 -50 0 -100Q48 -50 136 -45'
  ligne(l,'382776',8)
  ligne(l,'fff1e0',5.5)
  ligne('M-126 -65Q-70 -67 -34 -86M46 -85Q82 -67 120 -66','b6faff',3)
  for(const x of [-126,126])tour(x,-1,.7,63)
  for(const x of [-63,63])tour(x,-2,.79,68)
  forme('M-47 0L-45 -63Q-14 -88 0 -107Q16 -86 45 -63L47 0Z',h(-46,46,'7870da','9cd3ff','f1e7ff','c4bfff','7a79e3'))
  ligne('M-46 -60Q-21 -69 0 -103Q18 -76 46 -60','5640b8',8.5)
  ligne('M-48 -61Q-25 -70 0 -104Q20 -72 48 -61',or(-47,47),5)
  ligne('M-50 -64Q-22 -78 0 -106Q20 -77 50 -64','d9faff',2.7)
  poser(0,-65,.94,rosace)
  for(const x of [-37,37])tour(x,4,.46,96)
  const porte='M-17 4V-17Q-17 -34 0 -40Q17 -34 17 -17V4Z'
  ligne(porte,'5b4cb5',10)
  ligne(porte,'ffda7e',6.3)
  forme(porte,v(-38,6,'fffeca','fff078','ffad38'))
  ligne('M0 -36V1M-15 -17H15','df6d35',2.8)
  lumiere(0,-3,58,55,'ffb034',.79)
  for(let i=0;i<4;i++){
    const a=20+i*4
    ligne([[-a,2+i*4],[a,2+i*4]],'7186e4',5.2)
    ligne([[-a,1+i*4],[a,1+i*4]],i===0?'fffce0':'d7eeff',2.5)
  }
  forme('M-152 -2Q-127 -14 -105 -6Q-75 -12 -51 -4Q-39 -1 -26 1Q-67 13 -152 6Z',v(-10,10,'fff6dd','ecefff','a3c6ff'))
  forme('M25 2Q43 -6 66 -4C99 4 120 -18 155 2Q93 14 25 2Z',v(-8,7,'fff4de','fbedff','a6cafe'))
  lumiere(0,8,66,21,'ffc555',.8)
  etoile(0,-209,14,'ffea8d')
  etoile(0,-210,8,'ffffe1')
}

function palais(){
  ovale(475,219,127,15,'5755bc',.48)
  lumiere(476,225,164,34,'8241a0',.49)
  poser(476,224,.84,chateau,.788)
  forme('M332 224C395 211 451 241 493 234Q542 226 583 232Q535 232 488 245C427 243 380 219 332 224Z',h(350,578,'ffffff00','ffffee','e0ebff'))
  lumiere(476,233,59,17,'ffda92',.63)
}
module.exports={palais}
