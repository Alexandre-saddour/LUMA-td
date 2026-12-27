const { forme, ligne, v, gradient, ovale, lumiere, masque, groupe } = require('../../commun/pinceaux.cjs')
const { rides } = require('./eau.cjs')

function feuille(angle,onde) {
  if(onde) rides(10,12,91,17)
  ovale(0,8,61,23,'023d4d',.54)
  const lobe = 'M9 10L32 20C51 17 61 8 60 0C60 -13 33 -23 0 -23C-34 -23 -60 -13 -60 0C-60 13 -25 26 9 23Z'
  groupe(c=>{
    c.scale(1,.38)
    c.rotate(angle)
    c.scale(1,1/.38)
    // La tranche descend à la verticale même quand on change l'encoche.
    const bas=c.getTransform()
    groupe(g=>{
      g.setTransform(bas.a,bas.b,bas.c,bas.d,bas.e,bas.f+10)
      forme(lobe,v(-10,22,'699a1a','418314'))
    })
    forme(lobe,gradient(-58,-4,45,19,'b9e430','a4d736','bde430'))
    masque(lobe,()=>{
      for(let i=0;i<8;i++){
        const a=i*.785+.12
        forme([[0,0],[69*Math.cos(a),27*Math.sin(a)],[69*Math.cos(a+.33),27*Math.sin(a+.33)]],
          i%3===0?'fbeb4d':'749a29',i%3===0 ? .23 : .16)
      }
      ligne(lobe,'eef845',3,.77)
    })
  })
}

function refletLotus() {
  ovale(0,4,63,13,'05485a',.51)
  for(const [x,y,a,b] of [[-21,8,29,6],[24,4,26,8],[6,15,37,4],[26,22,18,3]])
    ovale(x,y,a,b,'ff8786',.44)
}

function lotus() {
  // Les pétales postérieurs prennent le soleil sur leur tranche.
  for(const s of [-1,1]){
    groupe(c=>{
      c.scale(s,1)
      const dos='M3 -6C-38 -19 -43 -45 -32 -66Q-14 -64 -2 -47Z'
      const coeur='M-10 -14Q-4 -54 14 -65Q32 -46 7 -14Z'
      forme(dos,v(-66,-6,'ffd2ae','ffaaa4','f27191'))
      ligne(dos,'ffe0b9',2.4)
      forme('M-29 -64Q-19 -41 -23 -30Q-34 -36 -31 -46Z','ffb6a4')
      forme(coeur,v(-66,-19,'ffc0ab','f2878d'))
      ligne(coeur,'ffdfb4',2.2)
      forme('M-1 -16Q-41 -46 -64 -44Q-61 -15 -19 -7Q-34 -18 -47 -34Q-18 -26 -1 -16',
        v(-44,-9,'ffa498','f86b87'))
      forme('M-61 -44Q-21 -48 -5 -14Q-42 -16 -61 -44','ff9792')
      forme('M-52 -5Q-51 -15 -33 -11L-3 -4Q-22 13 -52 -5','ff888f')
      ligne('M-63 -43Q-38 -47 -6 -21','ffceb0',2.5)
    })
  }
  forme('M-24 -20Q-21 -42 -10 -40Q-2 -46 7 -40Q21 -43 25 -17L0 0Z',v(-44,-5,'ec7715','ffad09','f87c19'))
  for(let i=-2;i<=2;i++)ovale(8*i,-36+1.3*i*i,5.6,4,'ffcb3d')
  for(const s of [-1,1]){
    groupe(c=>{
      c.scale(s,1)
      const face='M0 0Q-39 -2 -36 -37Q-8 -34 0 -11Q2 -6 0 0Z'
      forme(face,gradient(-21,-37,-16,0,'ffdfbb','ffb7a4','ff9c95'))
      ligne('M-27 -12Q-37 -21 -36 -37Q-8 -34 0 -11','fff4d8',1.8)
      forme('M-26 -21Q-17 -12 -3 -12L-7 -20Z','ffdbb9',.61)
    })
  }
  lumiere(0,-16,48,31,'ffdb85',.24)
}

function bouton() {
  ligne('M-1 0Q5 -30 11 -57','296e25',6)
  ligne('M-2 0Q4 -32 10 -56',v(-46,0,'d6c928','448b26'),3.6)
  forme('M4 -49Q-16 -65 15 -88Q43 -58 17 -49Q10 -46 4 -49',v(-88,-48,'ffcead','ff8893','ed4974'))
  forme('M0 -55Q-13 -69 15 -88Q16 -67 0 -55M2 -51Q12 -72 26 -75Q33 -57 16 -50Q9 -44 2 -51',v(-86,-50,'ffcfaf','ff9098','ed4f77'))
  forme('M-1 -54Q-4 -62 12 -69Q21 -60 10 -51Q8 -47 -1 -54',v(-69,-50,'ff8290','e93b72'))
  forme('M-3 -64Q-1 -79 16 -87L23 -77Q12 -80 -3 -64','ffceb2')
  ligne('M-4 -64Q-4 -74 13 -86','ffe9c9',1.4)
}

function petale() {
  ovale(-1,4,12,4,'065371',.56)
  forme('M-13 0Q-5 -10 12 -3Q9 9 -7 5Q-11 4 -13 0',v(-5,5,'ffc5ae','ff88a0'))
  forme('M-13 0Q-6 -9 12 -3Q10 -1 -13 0','ffbdaf')
}

module.exports={feuille,lotus,bouton,petale,refletLotus}
