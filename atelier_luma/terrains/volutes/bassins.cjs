const {poser,forme,ligne,v,h,gradient,lumiere,masque,ovale,hasard}=require('../pont/glace.cjs')

// Trois bassins vus d'en haut. Au fond, une haute paroi reflète des stries
// dans l'eau. Sur le bord proche la congère vient directement cacher l'eau.
const crique='M238 421C248 401 291 372 315 373C295 401 280 443 288 473C296 513 337 528 366 558C335 556 272 537 258 505C243 475 279 449 238 421Z'
const flaque='M497 625C518 614 552 610 566 602Q530 599 501 592C481 589 449 593 436 602Q460 605 452 616C457 624 480 633 497 625Z'
const lac='M827 611C875 592 965 585 984 611C1000 632 955 680 899 679C810 678 846 645 868 641Q909 637 927 621C890 617 869 630 827 611Z'
const oeil='M1400 407C1426 385 1504 377 1539 431Q1497 425 1479 418Q1441 401 1400 407Z'

function givre(bord,y,t,x,u,reflet,bulles,col){
  const r=hasard(894)
  // La crête et son revers se rejoignent dans les pointes des coudes.
  ligne(bord,v(y,t,'e3f7ff','ffffff','fff6ff'),10,.99)
  forme(bord,v(y,t,'4247bc','1672e3','1abff5'))
  masque(bord,()=>{
    for(let i=x-20;i<u;){
      const a=i+7+r()*16
      const lum=r()>.5
      forme([[i,y],[a+1,y],[a-28,t],[i-29,t]],
        v(y,t,lum?'6599f3':'343fbc',lum?'14ebff':'066ce1','1cbffa'),r()*.77+.21)
      if(r()<.6)ligne([[a,y],[a-27,t]],'adffff',1.8,.46)
      i=a
    }
    const d=(t-y)*.262
    poser(0,d,1,()=>{
      forme(bord,v(y,t,'173ab6','056cde','08c8e8','53ffed'))
      masque(bord,()=>{
        lumiere((x+u)*.5,t-d,(u-x)*.52,(t-y)*.68,'02ffe8',.85)
        ligne(bord,'00aeeb',4)
        for(let i=0;i<25;i++){
          const a=x+r()*(u-x),b=y+r()*(t-y)
          forme([[a,b],[a+4,b],[a-5,b+17],[a-7,b+16]],'8effff',.15)
        }
      })
    })
    ligne(bord,v(y,t,'f1f3fc','86eaff','e8ffff'),3.2)
    forme(reflet,v(y,t,'36f8ff0a',col,'f7fbff'),.8)
    ligne(reflet,v(y,t,'41fbff00','66fff1','efffff'),1.8,.88)
    for(const [a,b,w] of bulles){
      ovale(a,b+2,w,2.4,'177ad8',.57)
      ovale(a,b,w,2,'e6fcff')
    }
    for(let i=0;i<22;i++){
      const a=x+r()*(u-x),b=y+r()*(t-y)
      ovale(a,b,1.3,1.2,'ffffff',.68)
    }
  })
}
function bassins(){
  const argent='M315 385C251 434 272 491 315 518Q331 527 349 532C278 515 230 440 315 385Z'
  givre(crique,361,565,237,390,argent,[[307,513,10],[290,506,5],[297,500,3]],'7fffef')
  givre(flaque,584,628,396,571,'M430 613Q484 632 530 597Q489 621 430 613Z',[],'65fffb')
  poser(1920,0,-1,()=>{
    givre(crique,361,565,237,390,'M260 466Q260 526 363 543Q267 514 260 466Z',[[287,417,8],[290,426,4]],'7efffc')
  })
  givre(oeil,385,432,1393,1543,'M1467 409Q1493 391 1530 423Q1490 403 1467 409Z',[],'66f5f8')
  givre(lac,587,682,825,988,'M950 610C993 624 929 678 862 664C924 690 1015 625 950 610Z',[[923,651,10],[938,643,5],[913,655,4]],'79ffe0')
}
module.exports={bassins,crique,lac,flaque,oeil}
