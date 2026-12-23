const {poser,forme,ovale,masque,v,h,lumiere}=require('./gres.cjs')
// Le sable s’incurve sur la lèvre avant sa chute verticale.
function coulee(x,y,bas,l,sens=1){
  poser(x,y,l*sens/68,()=>{
    const s='M-34 180V7C-34 -43 -4 -52 63 -56C29 -48 34 -22 34 9V189Z'
    forme(s,h(-34,34,'ffb237','ffce4d','ffad34','ff932b'))
    masque(s,()=>{
      forme('M-34 12Q-39 -50 62 -55Q14 -44 -5 1Z',v(-55,9,'fff28a','ffe366','ffcb42'))
      for(let u of [-15,10,29]){
        forme(`M${u} 170V12Q${u} -46 65 -56Q${u+4} -42 ${u+5} 15V186Z`,v(-54,102,'fffab2','ffdd61','ffd34b'))
      }
    })
  },(bas-y)/129)
}
function poussiere(x,y,l){
  poser(x,y,l/68,()=>{
    lumiere(0,0,147,97,'ffb123',.53)
    for(const [u,w,r] of [[-101,34,32],[85,32,49],[35,4,36],[-37,9,38],[1,-10,31],[-71,41,38],[111,54,23],[66,51,43],[25,32,35],[-13,26,38]]){
      ovale(u,w,r,r,v(w-r,w+r,'ffdf66','ffa642','f2634b','bd4b80'))
    }
    forme('M-123 33Q-108 4 -78 32Q-55 12 -23 28Q4 6 36 21Q90 2 103 34Q141 12 168 79V130H-149Z',v(10,95,'ffb141','fa7749','ac305a'))
  })
}
module.exports={coulee,poussiere}
