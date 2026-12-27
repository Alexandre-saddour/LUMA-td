const {poser,forme,ligne,ovale,lumiere,masque,gradient,v,h}=require('../bambous/pinceaux.cjs')

// Fond, attache du pétale, demi-teinte, face éclairée, liseré et cœur.
const bleus=[
  ['151c83','2424a6','393bc0','635ae1','ac96ea','e595bb'],
  ['14228c','2332c2','2b47ed','4864ff','b6a4ff','f1a8cd'],
  ['1a2ebe','3344c9','445de9','718afe','dab7f6','ffcbbf'],
  ['3248c7','515ede','617cff','92a8fe','f4d0f7','ffdfdc'],
  ['525bd2','6871e7','849bff','a4baff','ffe0f4','ffe2df']
]
const roses=[
  ['51177a','78279e','7936b3','9d54c6','d58ae7','d16aaf'],
  ['6e217e','962f9c','b250b5','da67c7','ff9ad8','f891b1'],
  ['833280','aa329b','d669c2','f593cf','ffc3e8','ffbdc3'],
  ['a04698','c94c9e','f381c4','ff9bce','ffe1d2','ffcbba'],
  ['a543a2','bd52b2','f791d5','ffb1d6','ffdef1','ffe3c9']
]
const lilas=[
  bleus[0],['382094','5132b1','6940c4','8962e9','c2aafc','df94bc'],
  ['542495','8e42b5','ac63d9','c88eef','f5b5f8','ffbdc5'],
  ['78287f','9f4ab5','cc79dd','eea2f9','ffccfe','ffcdc1'],roses[4]
]
const petale='M-1 1C-11 -7 -28 -11 -24 -34C-21 -48 -7 -54 6 -51C20 -49 27 -40 25 -25Q23 -11 -1 1Z'
function fleur(x,y,r,angle,rapport,gamme=bleus,ton=2,main=1){
  const [pied,creux,milieu,face,bord,coeur]=gamme[ton]
  poser(x,y,r/50,()=>poser(0,0,1,()=>{
    for(const i of (x%3===0?[0,1,3,2]:[0,3,2,1])){
      const a=i*Math.PI/2+[0,.09,.04,-.015][i]
      const eclat=Math.max(0,Math.cos(angle+a-.36*main))
      poser(0,0,[1.11,1.18,1.07,1.15][i],()=>{
        poser(.15,1.5,1,()=>forme(petale,pied,.48))
        forme(petale,gradient(2,-48,-8,3,face,milieu,milieu,creux))
        masque(petale,()=>{
          forme('M-3 -1Q6 -29 -19 -45L-20 -58L31 -54L31 -16Z',v(-46,-5,face,milieu),i%2?.39:.57)
          forme('M-4 -1Q4 -5 7 -27Q4 -12 13 -7Z',creux,.26)
          if(eclat>0){
            ligne(petale,gradient(-16,-51,-7,-12,bord,bord+'9a',bord+'00'),5.1,eclat*.86)
            lumiere(10*main,-44,27,25,bord,eclat*.24)
          }
        })
      },[.97,1.02,1.07,.95][i],a)
    }
    ovale(.8,2,6.8,6.7,creux,.53)
    ovale(0,0,6.4,6.6,gradient(-4,-7,4,7,coeur,'fe8fb2'))
    forme('M-6 2Q-8 -7 -1 -8Q6 -8 7 -2Q3 3 -6 2Z',coeur)
  },1,angle),r/50*rapport)
}
function feuille(x,y,long,large,a,clair=1){
  const f='M0 0C-17 13 -31 -7 -19 -25C-13 -35 -3 -41 0 -49C4 -38 23 -34 22 -17Q23 3 10 4Q6 4 0 0Z'
  poser(x,y,large/44,()=>{
    forme(f,v(-49,3,...[
      ['00364b','052640','031a36'],['005166','00394e','031931'],
      ['087980','005362','032037'],['209694','006877','062740'],
      ['9eac3d','317c61','00384d']
    ][clair]))
    masque(f,()=>{
      forme('M0 2C0 -27 4 -29 1 -50Q6 -45 15 -39Q0 -32 3 -26Q9 -37 21 -31L25 -11Q15 -16 2 -17Q8 -12 15 -2Z','012441',.28)
      forme('M-1 0Q-5 -18 -21 -20Q-11 -23 -3 -12Q-2 -27 0 -49Q-1 -24 2 -14Q11 -26 22 -20Q7 -18 -1 0Z','001b37',.56)
      if(clair===4)ligne(f,v(-48,-24,'e5cc60','7cc56200'),3,.79)
    })
  },long/49,a)
}

// Les arrières plus courts passent d'abord. La feuille centrale remonte
// entre deux calices, puis les pétales occultent son point d'attache.
function ombelle(x,y,k=1,teinte=bleus,haut=1,miroir=1,variante=0){
  poser(x,y,miroir*k,()=>{
    lumiere(-4,41,112,29,'031c37',.75,.41)
    ovale(0,13,74,32,'02223c',.85)
    for(const [u,w,l,b,a,t] of [
      [0,18,42,37,2.78,0],[-13,11,57,38,3.8,1],[9,13,45,36,2.39,1],[31,8,56,40,2.03,1],
      [38,-3,58,33,1.73,2],[-38,6,56,32,4.42,1],[-32,15,53,34,4.07,2],[-48,8,47,28,4.33,2],
      [26,16,50,31,2.08,2],[-3,17,45,43,3.41,3],[21,8,44,28,2.67,1]
    ])feuille(u,w,l,b,a,t)
    for(const [u,w,r,a,b,t] of [
      [-34,-11,27,.56,.63,1],[29,-18,28,.32,.72,2],[5,4,31,.64,.89,1],
      [-62,21,24,.4,.82,1],[-36,14,26,.77,.89,2],[60,8,25,.63,.94,2],
      [33,7,29,.48,.96,2],[-53,9,22,.68,.73,3],[-25,-18,25,.56,.66,2],
      [-4,-8,27,.97,.9,3],[48,-4,23,.34,.82,3],[16,-25,27,1.28,.68,4]
    ]){
      const vari=variante*Math.sin(u*19+x)
      fleur(u+vari*6,w+vari*3,r+vari*2,a+vari*.58,b,teinte,Math.max(1,t-(variante && u>0 && Math.cos(x+u)>.23 ? 1:0)),miroir)
    }
  },k*haut)
}
function pousse(x,y,k=1,orientation=0,mode=1){
  poser(x,y,k,()=>{
    lumiere(1,1,54,13,'001d36',.56,.36)
    for(const [a,b,t] of [[-1.42,.79,0],[1.33,.81,0],[-.15,.88,0],[-1.16,1,1],[1.04,.94,1],[-.52,.88,1],[.11,1.12,2],[-1.41,.7,0]]){
      const niveau=t*mode
      poser(0,0,t===0?1.19:.76,()=>{
        const f='M0 1C2 -29 -14 -33 0 -45C11 -38 11 -28 6 -20Q2 -9 0 1Z'
        forme(f,v(-45,-2,...[
          ['357953','0c5154','052541'],['a1b838','56873c','0a4444'],['e8d934','81a324','0e4139']
        ][niveau]))
        masque(f,()=>forme('M0 1Q1 -22 -12 -38Q-3 -45 0 -45Q-5 -28 0 1Z',v(-45,-2,niveau?'7f9b37':'184754','022244'),.49))
        if(niveau)ligne('M-7 -33Q-7 -40 0 -45Q4 -45 7 -37',v(-45,-34,'ffe86b','aec93500'),1.8,.82)
      },b,a+.21*Math.sin(x*5+a*3))
    }
  },k,orientation)
}
module.exports={fleur,feuille,ombelle,pousse,bleus,roses,lilas}
