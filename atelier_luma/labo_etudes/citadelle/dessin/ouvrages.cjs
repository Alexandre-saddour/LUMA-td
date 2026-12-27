const d=require('./horizon.cjs')
const {poser,forme,ligne,v,h,lumiere,ovale,masque,serie,gradient,rempart,merlon,chaine,colonne,drapeau}=d
const or=()=>v(-9,6,'ffd74b','ffac02','af3313')
function arche(x,y,w,b){
  poser(x,y,w/80,()=>{
    forme('M-41 0V64H-30V36A30 26 0 0 1 30 36V64H41V0Z',v(0,63,'7d3e84','34174a','180c31'))
    forme('M-31 63V37A31 26 0 0 1 31 37V63H25V44A25 22 0 0 0 -25 44V63Z',v(5,62,'100925','50173d'))
    ligne('M-32 31A33 26 0 0 1 32 31','a35a9c',.97)
    for(let i=0;i<7;i++)poser(0,37,1,()=>ligne('M0 -37V-26','371942',1.25),1,i*.45-1.35)
    for(let u of [-36,36]){
      forme([[u-6,29],[u+6,29],[u+6,64],[u-6,64]],h(u-6,u+6,'2b123c','58265d','391749'))
      forme([[u-9,28],[u+9,28],[u+9,34],[u-9,34]],v(28,34,'ffb32c','99441a'))
    }
  },b/64)
}
function viaduc(){
  for(let i=0;i<4;i++)arche(358+i*69,276-i*10,71,72+i*3)
  const s='M298 278C398 269 487 223 605 234'
  ligne(s,'24113d',13);ligne(s,'693379',7);ligne(s,'ff886c',1)
}
function passerelle(){
  for(let x of [259,464])poser(x,208,.51,()=>chaine([[0,0],[206,0],64]))
  forme('M225 182H601V212H553L546 217H294L287 212H225Z',v(183,218,'ee6885','703264','26143b','311749'))
  for(let u=271;u<583;u+=49)ovale(u,207,4,4,v(203,211,'ffda51','c53a05'))
  ligne('M225 181H605','532050',4)
  for(let u of [239,590])merlon(u,191,.98)
}
function parapet(){
  ligne('M228 200H604','ff8c61',1.7)
  for(let u of [231,600]){
    merlon(u,221,1.14);merlon(u,203,.88)
  }
}
function brasier(x,y,k=1){
  poser(x,y,k,()=>{
    ovale(0,16,24,7,'1d0a2b')
    forme('M-18 17L-8 9L-17 1H17L8 9L18 17Z',h(-18,20,'65234d','9e4139','3b0d2f'))
    forme('M-24 -7Q-16 17 0 8Q16 17 24 -7Z',h(-24,24,'9c231f','ee6a18','79202a'))
    ovale(0,-7,24,6,'ffae17');ovale(0,-7,20,4,'ffdd0d')
    lumiere(0,-17,54,51,'ff7906',.81)
  })
}
function sablier(x,y){
  poser(x,y,1,()=>{
    for(const a of [-1,1])poser(0,0,a,()=>{
      ligne('M0 -57Q161 -46 164 61','281446',17)
      ligne('M0 -64Q161 -53 167 60','f89632',2.24)
      colonne(134,35,18,74)
      for(let j=0;j<3;j++)poser(49+41*j,-57+23*j,1,()=>forme('M0 -9L3 -1L8 0L2 2L0 8L-2 2L-7 0L-2 -2Z','ffcf46'))
    })
    ovale(-4,74,96,12,'f99d53');ovale(0,73,88,10,'824177')
    for(let a of [-1,1])poser(0,0,1,()=>{
      const s='M-42 -52Q-42 -23 -9 -6Q-2 0 -4 5H4Q2 0 9 -6Q41 -23 42 -52Z'
      forme(s,h(-42,42,'aca9ff99','596b9d44','fff6ed44','7a79b333','cbd6ff9e'))
      ligne(s,'ffcd8b',1.6);ligne('M-32 -48Q-33 -34 -19 -23','d1ddff',5,.58)
      ovale(0,-54,51,9,'ffb633')
      forme('M-47 -50L-60 -67H58L47 -50Q0 -62 -47 -50',v(-68,-46,'712e64','211337'))
      ovale(0,-67,60,10,'ec7d2a');ovale(0,-66,58,9,h(-59,58,'431b53','612b6c','261340'))
      for(let k of [-1,1])poser(0,0,k,()=>{
        const t='M45 0Q62 -27 45 -48'
        ligne(t,'fd9727',8);ligne(t,'4a1742',6)
        ovale(46,-43,9,6,v(-49,-39,'ffdd2d','ad2f19'))
        ovale(45,0,8,4,'ffa11d')
      })
    },a)
    forme('M-27 -17Q-5 -19 27 -17Q5 -4 0 3Q-7 -6 -27 -17M-38 49Q0 34 1 29Q23 46 38 49Q0 56 -38 49',v(-18,49,'ffe832','ff9100','ffdb02'))
    lumiere(0,23,52,58,'ffb000',.68)
    for(const a of [-65,69])poser(0,a,1,()=>forme('M0 -10L4 -2L12 0L4 2L0 11L-3 3L-9 0L-4 -1Z','ffdc2a'))
  })
}
function forge(){
  for(let a of [0,1])poser(702+84*a,-13,.68,()=>{
    for(let i=0;i<7;i++){
      poser(-6*i,19*i,i%2?.37:.69,()=>{
        const s='M0 -15C16 -12 12 16 0 16S-16 -12 0 -15Z'
        ligne(s,'f87b34',10);ligne(s,'25113b',6.9)
      },.87,.26)
    }
  })
  poser(714,67,1,()=>{
    forme('M-55 -4V25Q-45 93 47 49Q63 40 56 -4Z',v(0,62,'d65329','332055','231136','d74f29'))
    forme('M-56 12Q0 37 58 11V29Q0 61 -55 29Z',h(-56,56,'ff8c12','a63521','49153c','d75a19'))
    for(let i=-1;i<=1;i++)ovale(i*35,34-i*i*8,5,5,'ed6e1d')
    ovale(0,0,58,22,'f68446');ovale(0,0,54,19,v(-19,18,'140b29','3e0f31','dd3616'))
    ovale(-27,13,16,5,'ffcd0c')
  },1,-.48)
  forme('M671 82Q681 93 714 88Q678 93 678 118L669 116Z','ffba06')
  for(let i=0;i<3;i++){
    poser(701+29*i,118-16*i,.85,()=>{
      ovale(0,0,7,6,'3b1538');ovale(-1,-1,6,5,v(-6,4,'ff9c36','c54c17','771438'))
      ligne('M-6 0Q-5 -6 0 -6','ffba51',1.2)
    })
  }
  lumiere(682,94,34,41,'ff8b19',.87)
}
function ballon(){
  ligne('M707 116Q743 179 789 166','210d32',2)
  drapeau(713,44,.78)
  forme('M736 58Q787 23 830 30Q791 51 811 68Q778 56 800 87L737 79Z',h(738,828,'11133b','59124c','ef0040'))
  ligne('M736 58Q787 23 830 30','ffb34e',2)
  forme('M652 87L675 127Q740 145 748 95Z',v(89,130,'711d53','2c133d'))
  ligne('M658 110H768','261133',7)
  for(let x=691;x<=728;x+=16){lumiere(x,118,12,12,'ff862c');ovale(x,118,4,4,'ffe03e')}
  const s='M617 62C641 -2 765 22 774 66Q781 105 686 103Q631 102 617 62'
  forme(s,v(24,105,'fc2850','b50649','4b0643','1c0c33'))
  masque(s,()=>{
    for(let i=0;i<3;i++)poser(0,i*19,1,()=>forme('M608 67Q735 27 787 53L792 60Q753 47 722 61Q618 72 608 67','ff2e52',.27))
  })
  ligne(s,h(635,766,'ffc138','f59764','a91849'),1.8)
  for(let x of [651,729])poser(x,68,1,()=>{
    const s='M21 -40Q-11 -7 12 38'
    ligne(s,'ea853b',14);ligne(s,'301549',12);ligne(s,'60205a',7)
    forme('M-5 -5H12V9H-5Z',or());forme('M-2 -2H9V6H-2Z','2c0f35')
  })
  ligne('M769 107V114','ffc631',5)
  ligne('M660 98Q694 110 741 99','ff8120',1.8)
}
module.exports={...d,arche,viaduc,passerelle,parapet,brasier,sablier,forge,ballon}
