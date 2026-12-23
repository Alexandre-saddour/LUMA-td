const {forme,ligne,v,h,gradient,lumiere,poser,pans,masque,creux,Path2D}=require('../../labo_trois_lunes/dessin/nacre.cjs')

// Réserver tout le relief du cratère, y compris les berges et leurs pieds.
// Seul le dessus des avancées peut recevoir un socle.
function empreinte(ctx,profil,x=0,y=0,sens=1,appui=false){
  ctx.save()
  ctx.translate(x,y)
  ctx.scale(sens,1)
  const trace=new Path2D(profil)
  if(appui){
    ctx.clip(trace)
    ctx.resetTransform()
    ctx.clearRect(0,0,ctx.canvas.width,ctx.canvas.height)
  }else ctx.fill(trace)
  ctx.restore()
}

// Les deux impacts anciens se sont remplis d'eau. La paroi interne se voit
// surtout au fond. Le reflet à gauche, le talus et le pied ont leur propre profil.
function lagon(ctx,x,y,sens){
  poser(x,y,sens,()=>{
    const pied='M-116 -6C-106 -56 -57 -67 -10 -67Q59 -66 103 -26Q120 -18 115 -5C101 23 62 67 5 69Q-107 76 -116 -6Z'
    const crete='M-116 -6C-111 -44 -62 -75 -15 -73C51 -76 117 -36 114 -6C103 30 55 46 3 49Q-104 55 -116 -6Z'
    const lac=sens>0
      ? 'M-99 -6C-100 -30 -59 -56 -10 -55C41 -57 109 -37 100 -6Q94 39 1 38Q-96 42 -99 -6Z'
      : 'M-92 4C-116 -39 -37 -52 -10 -55C30 -61 108 -37 99 -5Q92 32 51 24Q35 18 2 34Q-68 58 -92 4Z'
    empreinte(ctx,pied,x,y,sens)
    empreinte(ctx,crete,x,y,sens)
    poser(2,7,1,()=>forme(pied,'253caa',.4))
    forme(pied,h(-116,121,'9eabfd','5977e2','4057dc','2e49bd'))
    pans(pied,[
      ['7186ea','M-77 -10L-56 24L-92 59L-129 43Z'],
      ['4b60d3','M-39 24L30 26L14 76L-60 92Z'],
      ['2a42bd','M43 32L78 15L88 72L55 87Z']
    ])
    forme(crete,gradient(-70,-64,40,47,'dedfff','b9b8ff','859dfc','b7caff'))
    masque(crete,()=>{
      ligne(crete,v(-70,44,'fff4f5','d0caff','9be2ff'),4,.86)
      forme('M-3 -69L-83 -36L-90 17Q-141 -45 -3 -69Z','fff5fb',.49)
    })
    forme(lac,v(-55,18,'2a39b3','173398','1056c2'))
    masque(lac,()=>{
      forme('M-89 -3L-78 -58L-44 -61L-58 -11Z','475fd5')
      forme('M20 -74L55 -53L62 0L34 -7Z','132789',.62)
      forme('M78 -47L118 -11L116 11L87 1Z','3959df')
      forme('M-120 17C-85 -35 29 -41 75 -13Q115 9 110 16V60H-120Z',v(-30,43,'0073c0','00bce0','0ee8e7'))
      forme('M-98 14C-73 -26 23 -33 65 -9Q85 0 94 13Q34 52 -95 36Z',v(-18,37,'009fd5','00cddc','0ddbd8'))
      forme('M-94 32Q-95 4 -51 -9Q-82 5 -72 22Z','44eeff',.63)
      forme('M-93 22Q-60 35 -5 32L20 50H-64Z','84fdff',.67)
      lumiere(-18,23,69,34,'27fce2',.59)
    })
    if(sens>0){
      ligne('M-94 -22Q-74 -53 -21 -55Q27 -57 56 -45','f5f3ff',2)
      ligne('M-79 22Q-41 45 14 38','cbfaff',2,.96)
    }else{
      ligne('M-73 -36Q-59 -46 -10 -55C30 -61 108 -37 99 -5','ffeef8',2)
      ligne('M-92 4Q-68 58 2 34','bcfbff',2.2)
    }
  },1)
}

// L'éperon se prolonge sur la rive proche. Son sommet suit le véritable
// socle même si l'ordre des défenses dans la scène change.
function eperon(ctx,[x,y],sens){
  poser(x,y,sens,()=>{
    const pied='M-39 -2Q-35 -25 6 -23Q56 -19 74 -38C66 -12 54 17 26 32Q-1 48 -30 32Z'
    empreinte(ctx,pied,x,y,sens)
    forme('M-34 7Q5 29 51 9C33 50 -11 54 -26 34Z','1237a3',.42)
    forme(pied,h(-37,81,'7583ee','4b61cd','2345c2'))
    pans(pied,[['233eac','M-15 17L9 17L6 55H-24Z'],['6472e1','M36 8L58 -3L79 38L49 56Z']])
    const appui='M-39 1C-44 -21 -7 -28 26 -25C53 -24 67 -34 74 -38C69 -18 58 2 43 14C29 27 1 32 -17 23Q-33 19 -39 1Z'
    empreinte(ctx,appui,x,y,sens,true)
    forme(appui,v(-30,22,'91a2fa','abc0ff','a499f4'))
    ligne('M-38 4Q-33 19 -17 23C1 32 29 27 43 14','d6e5ff',2)
    creux(43,-11,7,2.5)
  },1)
}
function vasque(ctx){
  const pied='M667 814L768 770L890 755L1082 737Q1174 743 1243 808L1225 897L1164 919L1051 953L881 957L739 918L680 873Z'
  const levre='M667 814C662 773 753 767 827 746C936 703 1022 721 1107 746Q1229 760 1243 808C1252 870 1099 865 1024 874C882 893 665 875 667 814Z'
  const bassin='M706 816C710 785 772 783 843 758Q936 718 1097 758C1169 768 1202 789 1209 813C1211 847 1071 854 976 860Q755 878 706 816Z'
  empreinte(ctx,pied)
  empreinte(ctx,levre)
  forme(pied,h(684,1251,'849eff','344cd2','1531ad','2948c9','586fe3'))
  pans(pied,[
    ['6a80ed','M645 810L772 827L740 922L668 912Z'],
    ['4461e1','M800 832L910 842L877 966L737 938Z'],
    ['2038ae','M925 871L1058 837L1012 976L881 965Z'],
    ['122e98','M1118 832L1177 832L1164 929L1046 964Z'],
    ['3456db','M1170 845L1284 777L1192 934L1164 927Z']
  ])
  forme(levre,v(725,896,'c7caff','dedbff','fff1ea','ffcfe8'))
  masque(levre,()=>{
    forme('M661 792Q732 774 828 754Q720 790 727 830L694 866L646 836Z','fff5e3')
    forme('M1198 765L1204 830L1133 879L1247 865L1267 798Z','beb8ff')
    ligne(levre,'fffce7',3.3,.77)
  })
  forme(bassin,h(699,1215,'706de4','383bb7','283daa','324ec4','776cde'))
  masque(bassin,()=>{
    // La banquette rocheuse et sa lumière réfléchie passent dans le creux.
    forme('M705 765L800 724L790 827H700Z','939af7')
    forme('M738 758L777 753L752 842H726Z','9baafe')
    forme('M828 742L884 724L868 805H790Z','5c67d6')
    forme('M1094 738L1156 735L1178 856L1114 794Z','4558d0')
    forme('M1209 792Q1201 775 1127 767Q1012 731 851 760L707 804V721H1215Z','252a9c',.4)
    forme('M687 857C733 777 789 814 855 782C978 736 1190 783 1231 860V920H676Z',v(761,881,'006ebf','0079ca','00cded'))
    forme('M720 846C764 786 801 815 863 793C1006 737 1197 811 1194 838L1192 889H713Z',v(775,881,'00ade5','00c8de','07ebe4'))
    forme('M735 853Q916 900 1065 860L1129 851Q1182 836 1181 815L1233 841V924H720Z','45fcf4',.51)
    lumiere(985,864,177,62,'23ffde',.52)
    ligne('M842 805Q889 779 952 785','43f2ff',4,.47)
  })
  ligne('M690 790Q717 773 792 756Q926 702 1074 738','fff8f1',2,.93)
  ligne('M758 851Q814 866 907 864','ebffff',2.4,.87)
}
function cascade(){
  const ride='M974 862Q906 865 904 895V993H963V895Q961 875 1013 868Z'
  forme('M912 896Q927 873 1010 892L993 966L965 996H909Z','0a2189',.61)
  forme(ride,h(904,963,'9cfaff','15d7fa','01cfea','0fe9f8','096ee4'))
  masque(ride,()=>{
    forme('M900 859H1023V877Q976 876 965 900L892 891Z',v(855,897,'00cedf','21ecf3','a8ffff','6df1ff'))
    forme('M908 996V897Q915 874 950 867Q917 878 917 898V996Z','c9fffd')
    forme('M926 998V895Q926 872 976 865Q933 874 933 898V990Z','9afffe')
    forme('M950 989V898Q949 878 989 870Q956 877 956 896V995Z','86ffff')
    ligne('M945 892Q948 873 979 870M911 890Q916 880 932 876','ffffff',3.7)
    forme('M890 916H995V988H890Z',v(916,990,'229aff00','113bbc'))
  })
  forme('M711 1054Q788 963 850 988C869 950 922 941 949 975Q1024 931 1055 993Q1122 974 1161 1054Z',v(950,1054,'3399ef','0450be','03257800'))
  forme('M822 1023Q889 959 940 993Q1008 966 1041 1024Z',v(974,1026,'0867cc','00177600'))
}
function eau({socles},ctx){
  lagon(ctx,534,463,1)
  lagon(ctx,1386,463,-1)
  eperon(ctx,socles.Socle_20,1)
  eperon(ctx,socles.Socle_19,-1)
  vasque(ctx)
  poser(0,-21,1,cascade)
}
module.exports={eau}
