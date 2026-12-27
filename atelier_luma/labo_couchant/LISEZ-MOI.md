# Jardins du couchant

Double-cliquer sur `Labo du couchant.command` à la racine du jeu ou ouvrir [labo.tscn](labo.tscn) avec **F6** dans Godot 4.7. Le labo s’ouvre sur **Les Carillons d’automne** en comparaison. Utiliser **←** et **→** ou les flèches autour du titre pour changer de carte. Le zoom, les calques, la pause et la séparation sont conservés.

| Carte autonome | Modèle de comparaison | Socles | Mouvement |
| --- | --- | ---: | --- |
| [Les Carillons d’automne](carillons.tscn) | [Original](modeles/carillons.png) | 8 | Trois cloches de verre, leurs rubans, cinq feuilles d’érable et les lumières de la pagode |
| [Le Torii des marées](torii.tscn) | [Original](modeles/torii.png) | 7 | Reflets du lac et des piliers, rides de la grue, chute, lanterne de pierre et huit pétales |
| [La Brume des hortensias](brume.tscn) | [Original](modeles/brume.png) | 7 | Reflets du bassin, cascades et lumière des quatre lampions et de la lanterne de pierre |
| [La Fenêtre du soir](fenetre.tscn) | [Original](modeles/fenetre.png) | 7 | Neuf pétales en vol et lumière des deux lanternes de pierre |
| [Les Éventails d’or](eventails.tscn) | [Original](modeles/eventails.png) | 9 | Trois feuilles de ginkgo en vol |
| [La Roue des carpes](roue.tscn) | [Original](modeles/roue.png) | 7 | Roue, courant, reflets, deux carpes et huit pétales |
| [La Vallée des lanternes](lanternes.tscn) | [Original](modeles/lanternes.png) | 9 | Quatorze lanternes et six pétales |
| [Le Vent des bambous](bambous.tscn) | [Original](modeles/bambous.png) | 10 | Six pétales dans le ciel |
| [L’étang](etang.tscn) | [Original](modeles/etang.png) | 9 | Reflets et pétales sur l’eau |

Les neuf scènes autonomes se lancent sans modèle, campagne, vagues ou sauvegarde. Le comparateur superpose le PNG original à gauche et le rendu de la scène à droite au format du modèle. La Brume et la Fenêtre mesurent 1 670 × 941 pixels, la Roue 1 671 × 941 pixels et les six autres cartes 1 672 × 941 pixels.

## Comparer

- **1** montre la reconstruction, **2** ouvre le volet de comparaison et **3** montre l’original. Glisser la séparation. Maintenir **Espace** pour voir l’original au même zoom.
- **P** suspend ou relance les animations. **T** isole le terrain. Les cinq interrupteurs permettent d’examiner séparément le relief, la piste, les socles, le décor et les accès.
- Zoomer à la molette ou par pincement. Glisser pour se déplacer. **0** recentre, **Tab** masque la barre et **R** restaure le cadrage, les calques et le mouvement.

## Les Carillons d’automne

Appuyer sur **R** pour revenir à la position de référence, puis sur **P** pour figer le mouvement. Agrandir les [cloches de verre](dessin/carillons/lanternes.cjs) et les papiers. La [scène](carillons.gd) suspend chaque cloche à la branche, puis déforme la bande à partir du cordon. Masquer **Décor** pour retirer les [arbres](dessin/carillons/arbres.cjs), les [massifs](dessin/carillons/jardins.cjs) et les [herbes](dessin/carillons/vegetation.cjs). **T** révèle les [marches et la voûte](dessin/carillons/relief.cjs). Dans l’ouverture sous la piste, les nuages appartiennent au [ciel](dessin/carillons/paysage.cjs).

Le [plan](dessin/carillons/plan.json) place les deux accès et les huit socles avec leur échelle en perspective. Le [précalcul](dessin/carillons/calculer.cjs) vérifie que chaque socle laisse libre la [piste](dessin/carillons/piste.cjs). La serre et la base du portail viennent des Éventails d’or. La planète et les socles sont ceux du jardin de l’étang.

## Le Torii des marées

En vue **1**, **P** fige le courant et les huit pétales en vol. Masquer **Piste** pour vérifier l'ouverture du [pont](dessin/torii/piste.cjs) et les deux appuis sur les [rives](dessin/torii/rives.cjs). Les éclats dorés restent sur le [lac](dessin/torii/lac.cjs). Basculer **Décor** pour retirer le [torii et ses reflets](dessin/torii/torii.cjs), le [cerisier et le pin](dessin/torii/arbres.cjs), la [ramure au-dessus du portail](dessin/torii/ramure.cjs), la [grue et les rides](dessin/torii/grue.cjs). Le ciel et les crêtes se voient déjà entre les montants de la porte. **T** révèle les [pierres de l’îlot](dessin/torii/rochers.cjs), les [parois](dessin/torii/falaises.cjs) et la [chute](dessin/torii/chute.cjs).

Le [plan](dessin/torii/plan.json) repère le torii entre ses deux dalles et la grue entre ses pattes. La [scène](torii.gd) rattache les reflets et les rides à ces pivots. Le [calcul](dessin/torii/calculer.cjs) assemble également [l’horizon](dessin/torii/paysage.cjs), les [fleurs et les iris](dessin/torii/fleurs.cjs), les [massifs et lianes](dessin/torii/jardin.cjs) et les [accès](dessin/torii/acces.cjs). Le portail et la lanterne viennent de la Fenêtre. La serre reprend sa verrière avec un seuil adapté au dernier virage.

## La Brume des hortensias

En vue **1**, zoomer sur [le bassin](dessin/brume/source.cjs) à droite du portail. Les deux chutes tombent sur deux paliers et la plus large se divise. **P** suspend les scintillements de l’eau et des [cinq lumières](dessin/brume/lumieres.cjs). **T** laisse voir les [rochers du bord et les trois marches](dessin/brume/rochers.cjs), les [reliefs moussus](dessin/brume/pierres.cjs), les raccords du [plateau](dessin/brume/relief.cjs) et les derniers filets dans la [brume](dessin/brume/paysage.cjs).

Le [plan](dessin/brume/plan.json) donne la position des [accès](dessin/brume/acces.cjs), des sept socles et de chaque lampe. La dernière valeur de chaque lampion est la hauteur de son attache sous [la branche](dessin/brume/branche.cjs). Après déplacement, ajuster la courbe du cordon. La [scène](brume.gd) rattache chaque halo à son luminaire. Le [calcul](dessin/brume/calculer.cjs) réunit aussi les [hortensias](dessin/brume/hortensias.cjs), les [plantations](dessin/brume/jardin.cjs), les [feuilles de premier plan et la rosée](dessin/brume/devant.cjs) et les deux bords de la [piste](dessin/brume/piste.cjs).

## La Fenêtre du soir

Pour comparer les [deux murets de gauche](dessin/fenetre/murets.cjs), zoomer sous la petite lanterne puis derrière le pin qui borde le virage haut. Basculer **Décor** pour dégager les deux rangs de pierres sous la [végétation](dessin/fenetre/bordures.cjs). La lanterne éloignée a son propre pied et partage le toit et le foyer de la lanterne de droite.

En vue **1**, basculer **Décor** pour retirer [la baie et son toit](dessin/fenetre/baie.cjs). Le soleil et les montagnes du [paysage](dessin/fenetre/paysage.cjs) restent en place. Observer la pointe du chapeau de la [lanterne](dessin/fenetre/lanterne.cjs) sur le bord de piste à droite. **P** fige la lumière et les pétales en vol. **T** révèle les trois marches de la [pelouse](dessin/fenetre/pelouse.cjs) et les [rochers du premier plan](dessin/fenetre/falaises.cjs).

Le [plan](dessin/fenetre/plan.json) place les accès, les sept socles et les deux lanternes. La [scène](fenetre.gd) inverse la lanterne éloignée autour du pied. Le [calcul](dessin/fenetre/calculer.cjs) réunit aussi les [pins et le cerisier](dessin/fenetre/arbres.cjs), les [fleurs et feuilles](dessin/fenetre/floraison.cjs), les [massifs](dessin/fenetre/jardins.cjs), la [piste](dessin/fenetre/piste.cjs) et les [accès](dessin/fenetre/acces.cjs) adaptés des Bambous. En masquant **Accès**, vérifier l’extrémité du chemin sous le seuil de la serre.

## Les Éventails d’or

Pour examiner les retouches, regarder [les deux massifs](dessin/eventails/floraison.cjs) et [la corniche bleu et or](dessin/eventails/corniche.cjs). Basculer **Décor** pour dégager la lèvre du chemin sous le parterre de gauche. Avec **Accès** masqué, le pilier ocre derrière la serre se voit sur toute sa hauteur.

Le [plan](dessin/eventails/plan.json) place les neuf socles, la serre à gauche, le portail à droite et les trois feuilles en vol. [La scène](eventails.gd) anime chacune avec un décalage différent. **R** puis **P** permet de revoir leur disposition initiale. En vue **1**, masquer **Décor** pour dégager les deux marches derrière la serre puis **Piste** pour suivre les éclats de lumière au milieu du plateau.

Le [calcul des calques](dessin/eventails/calculer.cjs) réunit [le ciel et la vallée](dessin/eventails/paysage.cjs), [les parois](dessin/eventails/falaises.cjs), [les pelouses et les marches](dessin/eventails/pelouse.cjs), [les ginkgos](dessin/eventails/arbres.cjs), [leurs feuilles](dessin/eventails/feuilles.cjs), [les érables et les fleurs](dessin/eventails/jardin.cjs), [la piste](dessin/eventails/piste.cjs) et [les accès adaptés des Bambous](dessin/eventails/acces.cjs). Il contrôle le dégagement des socles et les marges transparentes des calques.

## La Roue des carpes

Le [plan](dessin/roue/plan.json) fixe les sept socles, la taille et la position des deux carpes, les pétales et le cadrage de la roue. Le [calcul](dessin/roue/calculer.cjs) dessine [le paysage](dessin/roue/paysage.cjs), [les rives](dessin/roue/rives.cjs), [les pelouses](dessin/roue/pelouse.cjs), [les arbres](dessin/roue/arbres.cjs), [les fleurs et rochers](dessin/roue/jardins.cjs) et [la piste avec son pont de pierre](dessin/roue/piste.cjs). Il contrôle le dégagement des socles.

La [roue](dessin/roue/moulin.cjs) tourne sur une planche de 8 colonnes et 6 lignes. Les 48 poses couvrent le passage d’un rayon au suivant. La [scène](roue.gd) place le tambour derrière le jet, puis le moyeu et les montants devant. Les [chutes](dessin/roue/cascades.cjs) reçoivent un [éclat animé](courant.gdshader). Les poissons de [la rivière](dessin/roue/riviere.cjs) oscillent entre les rides. En vue **1**, basculer **Décor** pour retirer la roue et les poissons, puis **Piste** pour examiner la rivière à travers les deux rives.

## La Vallée des lanternes

Dans le [plan](dessin/lanternes/plan.json), chaque lanterne est repérée par le centre de son ouverture, son inclinaison en degrés et son échelle. [La scène](lanternes.gd) fait osciller ces pivots indépendamment. Le papier, le halo et la flamme sont solidaires. Le [script commun aux jardins](jardin.gd) installe les pétales et réemploie le portail et la serre des Bambous.

Le [calcul des calques](dessin/lanternes/calculer.cjs) dessine [l’horizon, les îlots et les lanternes](dessin/lanternes/horizon.cjs), [les deux falaises](dessin/lanternes/relief.cjs), [les cerisiers et la végétation](dessin/lanternes/jardins.cjs) et [la piste et le pont](dessin/lanternes/piste.cjs). Il contrôle le dégagement des neuf socles. En vue **1**, masquer **Piste** pour vérifier la continuité de la brume sous le pont et les appuis de chaque côté. Réactiver **Piste** et zoomer entre les lisses rouges pour voir le paysage à l’arrière et les planches à l’avant.

## Le Vent des bambous

Le [plan](dessin/bambous/plan.json) donne la position des socles, des accès, des pierres et des éléments suspendus. Le [calcul des calques](dessin/bambous/calculer.cjs) dessine [l’horizon](dessin/bambous/horizon.cjs), [les bambous](dessin/bambous/cannes.cjs), [le relief](dessin/bambous/relief.cjs), [les jardins et le cerisier](dessin/bambous/jardins.cjs), [la piste](dessin/bambous/piste.cjs) et [les accès](dessin/bambous/acces.cjs). Il vérifie le dégagement des dix socles. Le portail et la serre ont été redessinés pour cette carte. La planète, les socles et certains motifs végétaux reprennent les pinceaux de l’étang.

La [scène](bambous.gd) place les calques et anime les pétales. Les deux bords de la piste sont des courbes illustrées. Après un changement des accès ou du tracé, revoir les raccords au portail et au seuil de la serre.

## L’étang

Le [plan](dessin/plan.json) donne les positions en pixels. Dans `jardin` et `flore`, chaque ligne indique le motif, son abscisse, son ordonnée et son échelle éventuelle. Dupliquer ou supprimer une ligne pour répéter ou retirer un motif. Les pétales reçoivent une position, une rotation en degrés et une échelle facultative. Les neuf `BuildSlot` utilisent un dessin rouge et or propre au labo. Les ombres suivent leurs positions. Le portail et la serre viennent du jeu, avec un halo et un seuil ajustés au dessin.

Le [ciel](dessin/horizon.cjs) et les [berges](dessin/rives.cjs) sont précalculés. Après avoir déplacé le soleil, refaire le calcul et vérifier l’axe du reflet doré sur [l’eau](dessin/eau.cjs). Le [cerisier](dessin/cerisier.cjs) et le [bonsaï](dessin/ilot.cjs) emportent leurs reflets avec eux. Le promontoire du cerisier partage sa position initiale. En cas de déplacement, ajuster le raccord à la falaise de gauche et les plantes voisines. Les [lotus](dessin/lotus.cjs) et les [massifs](dessin/jardin.cjs) sont placés séparément. La [scène](etang.gd) anime la dérive des pétales et pilote la lumière du [shader](reflets.gdshader).

La [piste](dessin/piste.cjs) est une illustration fixe. Ses deux bords, ses points et ses flèches ne pilotent aucun déplacement de créature. Les scènes jouables gardent leurs propres courbes et leurs socles.

## Reconstruire et contrôler

Les calques à double définition sont fournis. Pour les redessiner depuis la racine du projet, utiliser Node.js avec `@napi-rs/canvas` 0.1.100. Si nécessaire, installer la dépendance dans le dossier de travail ignoré par Git.

```sh
npm install --prefix build/labo-couchant/outils @napi-rs/canvas@0.1.100
export NODE_PATH="$PWD/build/labo-couchant/outils/node_modules"
node atelier_luma/labo_couchant/dessin/calculer.cjs
node atelier_luma/labo_couchant/dessin/bambous/calculer.cjs
node atelier_luma/labo_couchant/dessin/lanternes/calculer.cjs
node atelier_luma/labo_couchant/dessin/roue/calculer.cjs
node atelier_luma/labo_couchant/dessin/eventails/calculer.cjs
node atelier_luma/labo_couchant/dessin/fenetre/calculer.cjs
node atelier_luma/labo_couchant/dessin/brume/calculer.cjs
node atelier_luma/labo_couchant/dessin/torii/calculer.cjs
node atelier_luma/labo_couchant/dessin/carillons/calculer.cjs
godot --headless --path . --import
```

Le contrôle nécessite un affichage graphique. Il vérifie la comparaison, le zoom, les calques, la pause, les ancrages et les zones animées. Le comparateur HTML rassemble les vues fixes et fonctionne hors ligne.

```sh
godot --path . --audio-driver Dummy --script res://atelier_luma/labo_couchant/verifier.gd
node atelier_luma/labo_couchant/dessin/apercu.cjs
```

Ouvrir `Carillons.html`, `Torii.html`, `Brume.html`, `Fenetre.html`, `Eventails.html`, `Roue.html`, `Lanternes.html`, `Bambous.html` ou `Etang.html` dans `build/labo-couchant/`. Les captures `Reconstruction.png`, `Terrain.png`, `Sans-piste.png` et `Sans-socles.png` se trouvent respectivement dans `carillons/`, `torii/`, `brume/`, `fenetre/`, `eventails/`, `roue/`, `lanternes/`, `bambous/` et à la racine de ce dossier.
