// Deux résurgences dans le flanc intérieur. La largeur et la chute
// diminuent avec la profondeur. Les reflets mobiles sont dans Veille.
const {forme,ligne,v,h,gradient,masque,ovale,lumiere,poser}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// x, lèvre, largeur d'eau, hauteur visible jusqu'à l'écume.
const chutes=[[1537,383,53,157],[1080,430,36,112]]

function source([x,y,w,b]){
  const k=w/50
  lumiere(x-12,y+b*.6,97*k,b*.79,'119fff',.3)
  poser(x,y+b,k,()=>{
    const s='M-95 4C-81 -14 -40 -18 -11 -17Q50 -17 78 -4C113 14 56 41 13 40C-15 39 -66 43 -95 22Q-103 16 -95 4Z'
    // Le bassin inférieur se confond avec la vasque de la serre.
    // Le bassin haut a un rebord de roche visible au-dessus de la rampe.
    if(k>1){
      forme('M-100 10C-99 52 24 68 75 37L90 20L88 8C56 -9 -68 -8 -100 10Z',h(-100,90,'2b319c','756ecc','242192','6257ca','1f2690'))
      forme('M-100 7C-115 30 -43 53 24 45C53 44 87 30 88 12L66 8Z',h(-91,82,'6579d7','93e6ff','cf9bf9','7a79c8'))
    }
    forme(s,gradient(-9,-7,4,43,'103ba7','076ab5','0aaed8','64cbf0'))
    masque(s,()=>{
      ovale(-12,10,90,16,'0d8bd5',.58)
      ovale(-3,6,63,14,'089bd4')
      ovale(1,2,47,10,'4ecff3')
      ligne('M-42 2Q-53 11 -7 14M27 14Q67 7 44 2M-58 17Q-50 22 -28 23M51 18L68 16','d1fff9',2.4,.91)
      ligne('M-12 30L15 30M23 27L39 26M-58 7L-77 8','68dfff',3.3,.91)
    })
    ligne('M-94 15Q-69 45 14 39Q68 39 85 12','92e7ff',3,.63)
  })
  // Une veine de la corniche se replie avant de tomber à la verticale.
  poser(x,y,k,()=>{
    forme('M-32 13C-31 -19 38 -18 33 12L29 32H-28Z',h(-30,33,'363ba4','5a76d0','454faa'))
    forme('M-30 6C-27 -15 34 -15 30 8L28 137H-27Z','041153',.63)
    const s='M-25 150V11Q-26 -4 -16 -7Q0 -11 17 -6Q24 -2 23 10V130L26 150Z'
    forme(s,h(-25,25,'1267cc','2eb7e8','148ed7','0e65ba','0871bf','45beeb'))
    masque(s,()=>{
      forme('M-28 4Q-4 -1 28 5V157H-26Z',v(0,152,'94cfec','00b6f700','06e2fd00','58caed'),.78)
      forme('M-16 150V14Q-16 -4 -9 -6Q-15 -1 -12 23L-9 150Z','92eaff',.79)
      forme('M-7 150V10Q-7 -4 0 -7L9 -7Q5 0 6 13L4 150Z',v(0,150,'d4f5ff','61c8ff','97ffff50','71d9f9'),.76)
      forme('M12 150V10Q12 -4 17 -6L16 150Z','8bfaff',.74)
      ligne('M-26 10Q-23 4 -14 5M-6 4Q-1 3 6 4M13 5L23 6','faffff',3.5,.9)
    })
    ligne('M-23 23L-23 63M-22 98L-22 120M8 16L8 47M21 79L21 123','9efbff',1.8,.7)
  },b/150)
  poser(x,y+b,k,()=>{
    lumiere(0,-1,65,41,'64dbff',.62)
    for(const [a,z,r] of [[-25,0,9],[-14,-3,11],[-1,-1,9],[7,1,7],[15,-4,10],[25,-1,8],[32,2,5]]){
      ovale(a,z,r,r*.75,v(z-r,z+5,'eaffff','91daff'))
    }
  })
}
module.exports={chutes,source}
