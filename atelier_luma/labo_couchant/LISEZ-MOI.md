# Jardins du couchant

Double-cliquer sur `Labo du couchant.command` à la racine du jeu ou ouvrir [labo.tscn](labo.tscn) avec **F6** dans Godot 4.7. Le labo s’ouvre sur **La Vallée des lanternes** en comparaison. Utiliser **←** et **→** ou les flèches autour du titre pour changer de carte. Le zoom, les calques, la pause et la séparation sont conservés.

| Carte autonome | Modèle de comparaison | Socles | Mouvement |
| --- | --- | ---: | --- |
| [La Vallée des lanternes](lanternes.tscn) | [Original](modeles/lanternes.png) | 9 | Quatorze lanternes et six pétales |
| [Le Vent des bambous](bambous.tscn) | [Original](modeles/bambous.png) | 10 | Six pétales dans le ciel |
| [L’étang](etang.tscn) | [Original](modeles/etang.png) | 9 | Reflets et pétales sur l’eau |

Les trois scènes autonomes se lancent sans modèle, campagne, vagues ou sauvegarde. Le comparateur superpose le PNG original à gauche et le rendu de la scène à droite dans le même repère de 1 672 × 941 pixels.

## Comparer

- **1** montre la reconstruction, **2** ouvre le volet de comparaison et **3** montre l’original. Glisser la séparation. Maintenir **Espace** pour voir l’original au même zoom.
- **P** suspend ou relance les animations. **T** isole le terrain. Les cinq interrupteurs permettent d’examiner séparément le relief, la piste, les socles, le décor et les accès.
- Zoomer à la molette ou par pincement. Glisser pour se déplacer. **0** recentre, **Tab** masque la barre et **R** restaure le cadrage, les calques et le mouvement.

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
godot --headless --path . --import
```

Le contrôle nécessite un affichage graphique. Il vérifie la comparaison, le zoom, les calques, la pause, les ancrages et les zones animées. Le comparateur HTML rassemble les vues fixes et fonctionne hors ligne.

```sh
godot --path . --audio-driver Dummy --script res://atelier_luma/labo_couchant/verifier.gd
node atelier_luma/labo_couchant/dessin/apercu.cjs
```

Ouvrir `Lanternes.html`, `Bambous.html` ou `Etang.html` dans `build/labo-couchant/`. Les captures `Reconstruction.png`, `Terrain.png`, `Sans-piste.png` et `Sans-socles.png` se trouvent respectivement dans `lanternes/`, `bambous/` et à la racine de ce dossier.
