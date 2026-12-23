// Silhouettes du verger. Chaque plante est ancrée au sol, chaque liane
// au sommet de sa tige. Les tailles sont exprimées en pixels de l'étude.
const {forme,ligne,v,h,gradient,ovale,groupe,masque}=require('../../commun/pinceaux.cjs')

function placer(x,y,k,fn,sens=1){
  groupe(c=>{c.translate(x,y);c.scale(k*sens,k);fn()})
}
function petale(x,y,w,b,a,t){
  groupe(c=>{c.translate(x,y);c.rotate(a);ovale(0,0,w,b,t)})
}
function fleur(x,y,k,blanche=false){
  placer(x,y,k,()=>{
    for(let i=0;i<5;i++){
      const a=i*2*Math.PI/5
      petale(12*Math.sin(a),-9*Math.cos(a),8.35,8.52,a,
        blanche?v(-10,6,'fffff6','fff8ed'):v(-10,5,'fff47c','ffe115'))
    }
    ovale(0,1.4,6.1,5.25,blanche?'efab09':'f7a20a')
    ovale(0,.1,5.8,4.7,blanche?'ffcf04':'ffbd02')
    ovale(1,-1.1,1.9,1.5,'ffea8b')
  })
}
function touffe(x,y,k=1,clair=false,sens=1){
  placer(x,y,k,()=>{
    ovale(4,-3,42,6,'1539a1',.58)
    const p='M-39 -1C-44 -9 -35 -16 -25 -15C-28 -29 -11 -34 -3 -20C-2 -40 26 -41 22 -21C37 -30 51 -13 31 -6Q10 1 -39 -1Z'
    forme(p,clair?gradient(-23,-24,14,0,'50f2cb','15b9ac','08a1a1'):gradient(-8,-33,0,1,'039c97','007886','005580'))
    masque(p,()=>{
      forme('M-42 -9Q-36 -16 -25 -11Q-16 -23 -6 -6Q1 -22 14 -14Q25 -24 42 -10L33 8H-47Z',clair?'008c8d':'03527d',.56)
      if(clair)forme('M-15 -12Q-9 -32 18 -38L9 -21Z','b9f4dc',.36)
    })
  },sens)
}
function buisson(x,y,k=1,clair=false,sens=1){
  placer(x,y,k,()=>{
    ovale(6,-6,51,9,'162f94',.65)
    const t='M-45 -4C-52 -16 -44 -26 -28 -20 C-24 -43 -3 -48 3 -23 C16 -42 29 -41 27 -21 C53 -30 57 -9 36 -4 Q-4 5 -45 -4Z'
    forme(t,clair?v(-35,-5,'93f7d1','36dcc3','03989f'):v(-39,0,'00ad9c','008b93','005882'))
    masque(t,()=>{
      forme('M-50 -18Q-28 -20 -21 -8C-16 -28 0 -29 3 -10Q23 -24 30 -15L52 -20V4H-51Z',clair?'049e9c':'034672',.64)
    })
  },sens)
}
function bouquet(x,y,k=1,blanc=true,sens=1){
  placer(x,y,k,()=>{
    touffe(1,0,1.08)
    forme('M3 -3C-3 -8 -9 -20 -16 -23Q3 -20 3 -10Q5 -30 19 -29Q11 -22 7 -5Z',v(-30,-4,'07bf99','006581'))
    if(blanc)fleur(3,-30,.94,true)
    else {
      fleur(-21,-28,.76)
      fleur(5,-44,.84)
      fleur(25,-34,.48)
    }
  },sens)
}
function herbe(x,y,k,sens=1){
  placer(x,y,k,()=>{
    ovale(5,-4,45,8,'173fa2',.5)
    petale(-20,-20,22,12,.48,h(-22,16,'08cfaf','009a98'))
    petale(-1,-30,13,22,-.62,v(-22,17,'15dac0','009e99'))
    petale(24,-20,15,23,.78,v(-19,15,'29d2ac','02868c'))
    forme('M-38 -19C-14 -20 -21 -4 -7 -8Q-4 -28 10 -24C26 -23 42 -37 45 -15C39 0 11 2 -20 -1Q-33 -6 -38 -19Z',v(-28,-3,'00a6a2','035478'))
  },sens)
}
function poire(x,y,k){
  placer(x,y,k,()=>{
    ovale(4,4,13,10,'005b95',.5)
    ligne('M0 -22L-1 -14','a57320',2.2)
    const p='M0 -18C6 -18 4 -8 10 -2C17 8 11 19 0 19C-11 19 -16 8 -10 1C-5 -6 -7 -17 0 -18Z'
    forme(p,gradient(-8,0,11,11,'fff72e','ffdc03','ffa704'))
    forme('M0 -17Q6 -17 6 -6L10 0Q15 12 2 14C-8 13 -10 8 -4 1Q1 -5 0 -17Z',v(-16,14,'ffc509','ffda02','ffef30'))
    ligne('M-3 -11Q-2 -5 -8 3Q-10 6 -9 8','fffeba',1.66,.92)
    ovale(2,12,4,1.5,'ffe62e')
  })
}

function poirier(x,y,k=1,type=0){
  placer(x,y,k,()=>{
    ovale(type===0?8:0,-1,type===0?37:48,9,'1b3399',.83)
    forme('M-12 0C-8 -31 -7 -39 -22 -54Q-45 -72 -48 -93L-38 -99Q-29 -77 -4 -63L1 -93 20 -98Q11 -81 12 -60Q33 -73 40 -97L52 -92C43 -62 12 -50 12 -35L13 0Q0 2 -12 0Z',v(-99,-1,'002278','0c238f','101877'))
    forme('M-12 0Q-7 -26 -10 -40L-5 -33 -7 0Z','142e9f',.73)
    const dos=type===2?[
      [-16,-146,38,'fff8d0'],[-63,-125,27,'fff9da'],[32,-137,31,'a0f7d9'],[47,-100,36,'04bda8'],[-63,-94,34,'52e7c7']
    ]:type===1?[
      [-47,-132,37,'63efd0'],[25,-153,36,'fff8d8'],[64,-129,30,'fff8da'],[84,-99,35,'a0f9d4'],[-71,-99,30,'5bedd0']
    ]:[
      [-62,-112,31,'91f3d9'],[22,-134,34,'27d6bb'],[-24,-132,26,'fff9dd'],[8,-127,22,'fff7d4'],[61,-115,28,'41e4be']
    ]
    const avant=type===2?
      [[-71,-95,31,31],[-50,-83,35,30],[4,-88,43,29],[-12,-110,36,33],[-10,-129,23,24],[51,-104,32,31]]:
      type===1?[[-67,-92,32,31],[-42,-99,28,30],[81,-96,35,28],[48,-84,34,29],[3,-112,35,35],[-13,-89,38,30]]:
      [[-81,-91,33,28],[-53,-75,35,27],[47,-85,31,26],[28,-96,38,29],[-16,-90,39,30],[-32,-104,24,23]]
    for(const [a,b,r,t] of dos)ovale(a,b,r,r*.94,t)
    for(const [a,b,r,q] of avant){
      ovale(a,b,r,q,gradient(a-8,b-q,a+4,b+q,'09d1bc','03b2b5','038ba8'))
      forme(`M${a-r} ${b} C${a-r} ${b-q*1.35} ${a+r} ${b-q*1.35} ${a+r} ${b} Q${a+r*.47} ${b-q*.31} ${a} ${b+.02*q} Q${a-r*.57} ${b+.24*q} ${a-r} ${b}Z`,
        h(a-r,a+r,a<0?'52edd1':'33d5c2',a<0?'1dceb9':'0db8ae'))
    }
    const fruits=type===2?[[-47,-86],[-23,-111],[28,-98]]:type===1?[[-35,-117],[31,-94]]:[[-65,-83],[-18,-90],[41,-99]]
    for(const f of fruits)poire(...f,type===0?.97:1.16)
  })
}

function liane(x,y,k=1){
  placer(x,y,k,()=>{
    const feuilles=[[-21,18,.78,26],[26,24,-.41,26],[-23,58,.58,26],[19,58,-.38,24],[0,92,0,26],[7,19,.37,26]]
    function limbe(a,b,r,longueur,ombre){
      groupe(c=>{
        c.translate(a+(ombre?5:0),b+(ombre?10:0))
        c.rotate(r)
        c.scale(longueur/25,longueur/25)
        const d='M1 -25C24 -13 10 21 0 25C-13 22 -21 -15 1 -25Z'
        forme(d,ombre?'0e278e':h(-12,10,a<1?'35d8b7':'00bbab',a<1?'09bcac':'03a4a8'),ombre?.87:1)
        if(!ombre)forme('M0 25Q-26 -9 1 -25Q-5 -13 0 25','44dfbe',.42)
      })
    }
    for(const f of feuilles)limbe(...f,true)
    ligne('M0 2L2 81','022c78',4.2)
    for(const f of feuilles)limbe(...f,false)
    petale(7,19,12,24,.38,v(-25,22,'52eacd','11c5b2'))
  })
}

function lotus(x,y,k=1){
  placer(x,y,k,()=>{
    ovale(0,5,34,6,'03799d')
    ovale(0,1,33,6,'00cca5')
    forme('M0 2C-16 -11 0 -29 0 -29Q17 -14 0 2Z',v(-28,3,'fff9a8','ffe331'))
    forme('M0 -1C-11 -7 -3 -19 0 -22Q11 -14 0 -1Z','ffffca')
    for(const sens of [1,-1])placer(0,0,1,()=>{
      forme('M0 3C-15 3 -23 -12 -23 -19Q-8 -18 2 2Z',v(-19,0,'fffdad','ffe634'))
      forme('M-18 -14Q-9 -13 -3 -2Z','fffac3')
    },sens)
  })
}
module.exports={placer,touffe,buisson,bouquet,fleur,herbe,poirier,liane,lotus}
