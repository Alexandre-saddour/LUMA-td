const path=require('node:path')
const apercu=require('../../commun/apercu.cjs')
const dossier='labo-29'
for(const [fichier,modele] of [['Avant-apres.html','Avant'],['Sceau.html','Campagne']]){
  apercu(__dirname,{
    titre:'29 · La Fracture',
    fichier,dossier,
    reference:path.resolve(__dirname,'../../../build',dossier,modele+'.png'),
  })
}
