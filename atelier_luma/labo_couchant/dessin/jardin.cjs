const { forme, v, gradient, ovale, groupe } = require('../../commun/pinceaux.cjs')

function buisson(x,y,k=1) {
  groupe(c=>{
    c.translate(x,y)
    c.scale(k,k)
    forme('M-34 -3Q-34 -17 -20 -17Q-12 -36 2 -23C13 -33 28 -28 29 -17Q44 -14 37 -4Q20 4 -34 -3Z',
      gradient(5,-30,8,-2,'8eba21','38913b','12694e'))
    forme('M-31 -5Q-28 -18 -14 -16Q-8 -31 9 -20Q26 -22 27 -12Q37 -12 39 -5Q29 0 -12 0Q-32 1 -31 -5',
      v(-26,0,'358b3e','0a6550'))
    forme('M-18 -1Q-9 -18 3 -12Q14 -26 22 -12Q35 -14 32 -4Q15 2 -18 -1','066151',.79)
  })
}

function iris() {
  // Lames courbes, réunies dans la même embase.
  const brins=[
    ['M-7 0C-22 -35 -49 -42 -82 -28C-60 -51 -13 -45 -7 0','M-82 -28Q-43 -54 -15 -19Q-44 -45 -82 -28',-49],
    ['M2 0Q25 -68 73 -48Q30 -49 10 -1Z','M73 -48Q34 -60 17 -18Q38 -45 73 -48',-51],
    ['M-4 0Q-16 -57 -68 -59Q-12 -70 2 -14L0 0','M-68 -59Q-21 -67 -7 -28Q-30 -59 -68 -59',-62],
    ['M0 0Q-4 -62 49 -82Q11 -55 6 -1Z','M49 -82Q11 -69 6 -19Q17 -62 49 -82',-82],
    ['M-5 0Q-8 -36 -45 -38Q-18 -39 3 -6L2 0','M-45 -38Q-15 -44 -3 -12Q-21 -37 -45 -38',-39],
    ['M2 0Q-3 -74 -40 -88Q-1 -92 7 -29L6 0','M-40 -88Q-7 -91 4 -45Q-12 -81 -40 -88',-88],
    ['M7 0Q17 -41 60 -34Q24 -35 11 0Z','M59 -34Q22 -43 11 -12Q32 -34 59 -34',-36]
  ]
  for (const [profil,pli,y] of brins){
    forme(profil,v(y,0,'d3d804','85ad12','226d2e'))
    forme(pli,v(y,0,'f5e422','c0ce09','4c9125'))
  }
  forme('M-28 1Q-19 -4 -7 -1Q9 0 21 -5L18 2Q-8 9 -28 1',v(-5,5,'57961700','4e932e'))
}

function fleur(x,y,k=1,claire=false) {
  groupe(c=>{
    c.translate(x,y)
    c.scale(k,k*.81)
    const petale = v(-18,17,claire?'fff4cf':'ffb5ad',claire?'ffdfae':'ff99a2',claire?'ffc185':'f9798c')
    for(let i=0;i<5;i++){
      const a=i*2*Math.PI/5
      ovale(Math.sin(a)*9,-Math.cos(a)*9,8.1,7.36,petale)
    }
    ovale(0,0,5.3,4.9,'fff4bf')
    ovale(0,.3,4,3.8,claire?'ffb44a':'ffc676')
    ovale(-1,-2,2,.81,'fff1aa',.73)
  })
}

function massif(clair) {
  ovale(2,1,36,6.6,'27622a',.43)
  for(const [x,y,k] of [[-20,-9,.62],[-2,-16,1.04],[18,-8,.65]]) {
    groupe(c=>{
      c.translate(x,3)
      c.scale(k*.86,k*.72)
      forme('M0 0Q-11 -7 -21 -7Q-29 -22 -12 -16Q-14 -34 3 -25Q25 -36 18 -15Q34 -8 19 -6Q9 -5 0 0',v(-30,0,'a0b820','378431'))
      forme('M0 0Q-1 -13 -18 -16Q-4 -17 0 -9Q8 -21 19 -16Q11 -16 0 0','a1c026')
    })
    fleur(x,y,k,clair && x>=-2)
  }
}

module.exports={buisson,iris,fleur,massif}
