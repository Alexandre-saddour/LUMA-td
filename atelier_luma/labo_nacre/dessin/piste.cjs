const {forme,ligne,v,h,lumiere,masque,groupe,flou}=require('../../commun/pinceaux.cjs')

const {amont,ruban,marquage}=require('../../commun/ruban_nacre.cjs')

function piste(){
  // L'ombre au sol est solidaire de la piste.
  groupe(c=>{
    c.translate(5,14)
    flou(2,()=>forme(ruban,'17398e',.28))
  })
  groupe(c=>{
    c.translate(4,14)
    forme(ruban,h(164,1364,'2d3cbc','2438b5','283bb0','273dbb'))
  })
  groupe(c=>{
    c.translate(.1,6)
    forme(ruban,'2a3cb8')
    c.translate(2,4)
    forme(ruban,'2a3cb8')
  })
  forme('M413 289Q448 256 487 258H719C788 258 814 281 817 317C785 273 591 289 568 295C533 305 477 290 431 322L390 361Z',v(266,326,'283cb7','3146c0'))
  forme('M514 509C546 432 615 441 727 441Q783 451 839 402L817 440C722 494 609 437 547 480Z',v(438,478,'2434b1','1741a9'))
  forme('M1071 340Q1083 274 1163 281L1205 339C1160 301 1096 325 1084 389Z',v(294,361,'273ab5','2436ab'))
  forme('M509 593Q529 632 649 642L903 639Q964 641 998 620L1040 574 795 558Z',v(598,644,'2639bd','293cb5'))
  forme(ruban,h(155,1402,'d4c1f5','d1bcf2','cabbf5','d0bcf4','c8bdf7','d3c3f3'))
  masque(ruban,()=>{
    lumiere(484,241,245,79,'dabcfa',.38)
    lumiere(843,312,157,86,'bcb4f5',.34)
    lumiere(640,577,268,131,'dfc2f5',.41)
    lumiere(1041,542,134,208,'e9c5f8',.22)
    lumiere(1187,356,178,109,'c0b9fa',.37)
    lumiere(166,397,106,108,'faccc6',.59)
    ligne(ruban,'b09de7',2.4,.51)
    ligne(amont,h(164,1445,'f9d3e2','f6e8fe','ded6ff','dddfff','fffefa'),2.55,.51)
    ligne('M457 513C448 449 515 387 604 387H723C781 387 817 358 817 323','e5d7ff',1.45,.64)
    ligne('M1005.5 497V355C1005.5 282 1063 230 1135 230','e4e6ff',1.85,.78)
    ligne('M274 370C349 370 320 205 474 205','f6ecff',1.3,.55)
  })
  marquage()
}
module.exports=piste
