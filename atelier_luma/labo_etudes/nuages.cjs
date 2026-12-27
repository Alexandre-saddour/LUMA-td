const {hasard,ovale,forme,v}=require('./dessin.cjs')
// Bords extérieurs ronds, sans ligne de coupe entre deux bancs.
module.exports=function banc(x,y,w,b,n,couleurs,seed=y){
  const r=hasard(seed)
  const pal=v(y-b,y+b*.87,...couleurs)
  const pas=w/n
  for(let i=0;i<n;i++){
    const u=x+pas*(i+.48+.12*r()),z=y+b*(.05+.19*r())
    const l=pas*(.65+.37*r()),k=b*(.68+.46*r())
    ovale(u,z,l,k,pal)
    if(i>0&&i<n-1)forme([[u-l*.76,z],[u+l*.76,z],[u+l*.69,z+95],[u-l*.76,z+95]],pal)
  }
}
