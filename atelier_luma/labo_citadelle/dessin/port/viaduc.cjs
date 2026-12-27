const {poser,forme,ligne,gradient,v,h,lumiere,masque}=require('../chaines/pinceaux.cjs')
const {bord,profil}=require('./piste.cjs')
const {chapiteaux,sommets}=require('./plan.json')

// Chaque travée emprunte ses deux naissances aux piles voisines. Les
// deux quarts d'ellipse gardent une tangente horizontale à la clé.
function cintre([a,b],[x,y],[u,t],e=0,profondeur=0){
  const bas=y-e+profondeur
  return z=>{
    const f=z<.5?-1:1, angle=Math.PI*(z-.5)
    const w=f>0?u-x:x-a
    return [x+(w+e)*Math.sin(angle),bas+((f>0?t:b)-bas)*(1-Math.cos(angle))]
  }
}
function arc(fn,de=0,a=1){
  const n=Math.ceil((a-de)*64)
  return Array.from({length:n+1},(_,i)=>fn(de+(a-de)*i/n))
}
function baie(gauche,sommet,droite,quai){
  const [x,y]=sommet,[a,b]=gauche,[u,t]=droite
  const e=quai?23:19, base=quai?950:702
  const ouverture=cintre(gauche,sommet,droite)
  const couronne=cintre(gauche,sommet,droite,e)
  const voute=[...arc(ouverture),[u,base],[a,base]]
  // Le fond est décalé à droite. Les nuages, eux, passent devant les pieds.
  const reces=cintre([a+(quai?29:19),b+32],[x+10,y],[u-3,t+35],0,quai?35:29)
  masque(voute,()=>{
    forme(voute,v(y,base,'1c1043','371248','791859','ec3761'))
    forme(voute,h(a,u,'1a0c40b0','30104500','72114b3f','170e36a1'))
    forme([...arc(reces),[u-3,base],[a+20,base]],v(y+27,base,'3a1552','901d62','ed3d62'))
    lumiere(x+3,y+99,u-x+13,78,'fa3d5d',.29)
    ligne([...arc(ouverture),[u,base]],'1b0d38',6,.35)
    forme([[a,b],[a+10,b+2],[a+13,base],[a,base]],'170e3a',.26)
    ligne([[u-1,t+5],[u-1,base]],'f33f78',2.2,.46)
  })
  const pierres=[...arc(couronne),...arc(ouverture).reverse()]
  forme(pierres,quai?'63244f':'321442')
  const joints=quai?[0,.17,.312,.447,.553,.702,.861,1]:[0,.162,.322,.44,.567,.72,.865,1]
  for(let i=1;i<joints.length;i++){
    const s=joints[i-1]+.004,f=joints[i]-.004
    const front=arc(couronne,s,f)
    const dessous=arc(ouverture,s,f)
    forme([...front,...dessous.slice().reverse()],quai?v(y-e,b+10,'c44a63','863158','ab3557'):v(y-e,b+10,'673379','492565','5d306e'))
    ligne(front,quai?v(y-e,b,'ffca57','ff793e','da4553'):v(y-e,b,'ad529c','8d4896','562972'),quai?4:2.3,.94)
    ligne(dessous,quai?'ff6f3a':'8f4686',1.8,.46)
    ligne([front.at(-1),dessous.at(-1)],quai?'f16c4d':'9a5895',1.5,.51)
  }
  if(quai){
    poser(x,y,1,()=>{
      forme('M-16 -23L19 -27L25 -23L18 3L-9 4Z','441333',.82)
      forme('M-19 -25L-14 -29L19 -28L23 -25L17 2L-13 1Z',h(-18,20,'ff9c18','ce4811','922712'))
      forme('M-18 -24L17 -23L13 1L-14 1Z',v(-23,1,'ff9d10','ee5806','dc5004'))
      ligne('M-14 1L-18 -24L17 -23L13 1','ffac14',2.2)
      forme('M-18 -24Q-17 -30 20 -27L23 -25L17 -22Q-7 -26 -18 -23Z','ffbb27')
      ligne('M-18 -24Q-20 -29 15 -27','ffe289',2.1)
    })
  }
}
function pile(x,y,k,quai){
  poser(x,y,k,()=>{
    const bas=quai?100:170
    forme([[-19,0],[17,0],[17,bas],[-19,bas]],h(-19,18,'a24585','582875','492570','391d59','53236e'))
    forme([[-15,7],[6,7],[4,bas],[-16,bas]],v(8,bas,'42236b','662573','c7396a'),.78)
    forme([[9,4],[17,5],[17,bas],[8,bas]],'260f44',.38)
    ligne([[-18,37],[17,37]],'321953',1.6,.6)
    ligne([[-17,38],[1,38]],'c24f8c',1,.26)
    forme('M-20 1H24V11L-20 13Z','16092f',.44)
    forme('M-27 -12L-21 -7H24V4L19 7H-21L-27 1Z',h(-27,24,'96310c','fa740d','ca560a','98300a'))
    forme('M-20 -7H24V5H-20Z',v(-7,6,'ffa524','dd5a0c','b53c14','fa7509'))
    ligne('M-20 4V-6H23','ffab20',2.3)
    ligne('M-20 -5H22','ffcf48',1.6)
    if(!quai)forme('M-27 -12L-21 -8L-20 4L-27 0Z',v(-11,4,'aa3809','da5208'))
  },quai?1.09:1)
}
function viaduc(){
  const debut=576,fin=1179
  const voile=[...profil(debut,fin),[fin,690],[debut,690]]
  forme(voile,v(459,680,'2e195c','492670','332066','5d2367'))
  masque(voile,()=>{
    for(const [x,y] of chapiteaux){
      forme([[x-25,455],[x+21,454],[x+21,670],[x-24,670]],h(x-25,x+21,'15093768','3917692a','190d446b'))
      ligne([[x,450],[x,y]],'250e45',2.7,.32)
    }
    ligne(profil(debut,fin,false,11),'160d3b',10,.57)
  })
  for(const [i,[x,y]] of sommets.entries()){
    const marge=chapiteaux[i][0]+18,droite=chapiteaux[i+1][0]-18
    baie([marge,chapiteaux[i][1]-3],[x,y],[droite,chapiteaux[i+1][1]-4],false)
  }
  for(const [x,y] of chapiteaux)pile(x,y,1,false)
  forme('M655 685Q667 636 684 644Q705 608 724 635V695H795Q797 606 836 602Q858 600 858 622V696H938Q937 581 980 576Q992 575 997 589V696H1078Q1078 567 1119 569Q1139 570 1144 585V700H654Z',
    v(571,682,'ff5264','eb3766','ff6671','aa2268'))
  forme('M655 687Q678 628 709 647Q723 645 724 663V691H795Q812 630 835 638Q845 626 858 632V691H1011V690H1076Q1089 613 1110 605L1144 590V701H656Z',v(592,690,'ff5269','da3169','942171'))
  forme('M849 689Q865 649 897 656Q920 641 939 654Q946 628 967 629Q980 612 997 614V696Z',v(615,685,'ff826d','ff4863','bd266c'))
  forme('M934 684Q948 649 961 656Q986 641 997 647V695Z','cf2c68',.62)
  // Les joints se limitent à la mince tranche sous le liseré de la voie.
  const dalle=[...profil(debut,fin,true,-6),...profil(fin,debut,false,10)]
  forme(dalle,gradient(913,447,930,535,'6942a1','6a46a8','724799'))
  const bordure=h(debut,fin,'ff997a00',[.06,'ff997a'],[.93,'ff997a'],'ff997a00')
  ligne(profil(debut,fin,true,-5.7),bordure,2.8)
  ligne(profil(debut,fin,true,-3.3),bordure,2,.53)
  masque(dalle,()=>{
    for(let i=0;i<15;i++){
      const x=debut+i*41
      const y=bord(x)
      const dx=(i%3)*6
      const points=[[x-5,y-46],[x+dx,y-18],[x+1,y+1],[x+42,y-7],[x+41+dx,y-26],[x+35,y-55]]
      forme(points,v(y-45,y-10,i%2?'f284c8':'1c1557','491880'),.13)
      ligne([points[0],points[1],points[2]],'361355',1.45,.42)
      ligne([points[1],points[4]],'41145a',1.16,.33)
    }
  })
  const bornes=[576,598,632,671,721,767,807,849,897,948,1002,1040,1087,1136,1179]
  for(let i=1;i<bornes.length;i++){
    const a=bornes[i-1],b=bornes[i]
    const onglet=[...profil(a,b-1,false,-1),...profil(b,Math.min(a+1,b),false,10)]
    forme(onglet,v(bord(b)+1,bord(b)+14,'ec66a1','9e4394','6d307b','3f1e68'))
    ligne(profil(a,b,false,11.3),'25114e',3.3,.85)
    ligne([[a,bord(a)],[a+1,bord(a)+10]],'341147',2,.76)
    ligne([[a+2,bord(a)+2],[a+4,bord(a)+8]],'fe888d',1.1,.64)
  }
}
function facade(){
  // La chaussée du quai est horizontale. Seules les clés sont en relief.
  forme('M345 785Q698 777 1121 799V952H340Z',v(788,941,'20154e','32205f','641c59'))
  for(const [a,b,x,y,u,t] of [[400,890,486,824,582,890],[666,886,753,809,838,890],[918,897,995,838,1066,904]]){
    baie([a,b],[x,y],[u,t],true)
    pile(a,b,.57,true)
    pile(u,t,.57,true)
  }
  for(const [x,t,w] of [[362,806,51],[629,797,38],[877,802,38],[1129,820,48]]){
    poser(x,t,w/40,()=>{
      forme('M-22 0H25V158H-30L-25 43L-21 34Z',h(-28,25,'ed4e89','6b266f','7b2c74','3a195d','24114f'))
      forme('M-20 1H17L15 30L-22 29Z',v(2,30,'1e1048','3a1c5f','591f66'))
      forme('M-22 28L14 30L10 36H-23Z',v(28,36,'813271','bc377b'))
      forme('M-22 36L12 36L7 158H-29Z',v(34,158,'5d2a75','842272','a32363'))
      ligne('M-24 39L-28 136','ec477b',2,.65)
    },1)
  }
  forme('M82 951Q68 898 132 891Q158 862 187 895Q244 862 295 920Q324 910 347 951H409Q422 898 473 902Q489 854 549 870Q565 875 575 894Q597 894 610 919Q652 899 691 944H960Q981 918 1005 930Q1020 907 1055 913V951Z',
    h(90,1064,'e63b6e','ff546d','ed3f69','ff806a','f8456b','e7396b','ff6d68'))
  forme('M19 948Q102 829 174 919Q209 884 264 923Q315 902 354 949H448Q470 903 514 917Q580 880 610 921Q646 902 681 945V960H19Z',v(897,950,'ff5e6d','dc3269'))
}
function lave(){
  lumiere(751,901,104,89,'ff3816',.54)
  forme('M714 948V889Q714 840 781 825L812 817L813 854Q786 859 786 888V948Z',v(817,941,'7f193200','fa3c0d',[.36,'ffb312'],'ffaf09','ff8c06'))
  forme('M714 945V890Q714 849 751 850L813 854Q784 855 786 891V945Z',v(850,942,'ff7c07','fff13d','ffb51c','ffcb29'))
  for(const [x,w,k] of [[715,23,0],[739,22,6],[764,21,3]]){
    poser(x,0,w/22,()=>{
      forme('M1 945V890Q1 862 14 858L31 855Q21 864 20 889V946Z',v(857,941,'ffd219','ffdd26','ff8d0b','ffb015'))
      forme('M2 946V903Q6 860 10 900Q15 855 19 916V946Z','f86b05',.61)
      forme('M0 896Q1 857 13 857L33 853Q21 858 18 880L15 871L5 870Z',v(853,886,'ff980a','fff855','ffb219'))
      ligne('M3 865L22 867M25 862Q21 869 21 880','fff989',1.7)
    },1)
  }
  lumiere(747,867,61,24,'fff663',.33)
}
module.exports={viaduc,facade,lave}
