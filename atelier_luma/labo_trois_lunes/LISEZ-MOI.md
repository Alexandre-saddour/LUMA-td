# Nacre · Les trois lunes

Ouvrir `Labo des trois lunes.command` depuis le Finder ou lancer [labo.tscn](labo.tscn) avec **F6** dans Godot. Le labo reprend les trois illustrations de l’auteur à 1 672 × 941 pixels. Il est indépendant de la campagne, des vagues et des sauvegardes.

## Examiner les trois cartes

- **←** et **→** changent de scène en conservant le cadrage, le séparateur, les calques et la pause. La première et la dernière se rejoignent.
- **1** montre la reconstruction. **2** affiche le modèle à gauche et le rendu Godot à droite. Glisser la séparation. **3** montre l’original. Maintenir **Espace** pour y jeter un coup d’œil.
- **P** suspend ou relance les mouvements. **T** isole le terrain. Masquer **Piste** pour suivre les rives entre les boucles. Masquer **Socles** pour vérifier les appuis.
- Zoomer à la molette ou par pincement, glisser pour se déplacer. **0** recentre la vue. **Tab** masque la barre. **R** restaure le cadrage, les calques et le début de l’animation.

| Scène | Modèle | Détails à observer |
| --- | --- | --- |
| [Le voilier](voilier.tscn) | [Crépuscule](modeles/voilier.png) | Le voilier reste immobile à droite du phare. Deux portes et un escalier relient la falaise au jardinier qui travaille avec sa pelle. Des reflets glissent sur la mare. |
| [Les lotus](lotus.tscn) | [Maisons coquillages](modeles/lotus.png) | Trois marches rejoignent la porte sous le premier virage. L’étang central passe sous la boucle. À gauche, deux chutes relient les vasques au ciel. Les nénuphars et le bateau en papier oscillent près du ponton. |
| [Les arches](arches.tscn) | [Salon de thé](modeles/arches.png) | Les nuages apparaissent sous les voûtes. Une lumière suit sa courbe dans le ciel. Les lanternes se balancent et la vapeur monte de la tasse. |

## Construction et réemploi

Les trois scènes chargent leurs propres calques via [carte.gd](carte.gd). Seule la visionneuse charge les originaux. La planète, le portail, la serre et les neuf `BuildSlot` avec leur texture Nacre proviennent du jeu. Les trois études utilisent le [contour illustré](../commun/ruban_nacre.cjs) des labos précédents. La tranche sous le tracé varie avec la lumière de la scène.

La piste du labo est fixe. La composition laisse ici de la place au jardin, aux bassins et aux ouvertures comme sur les modèles. Pour une transposition jouable, partir des courbes et des emplacements de la campagne. Recadrer ces premiers plans pour laisser les voies atteindre les bords. Vérifier les appuis si une terrasse, un socle ou une rive change de place.

Le [plan](dessin/plan.json) fixe les positions des socles, des sujets et des mouvements. Une entrée de `decor` contient le nom du dessin et les coordonnées de son ancrage. On peut ajouter une échelle commune, ou une échelle horizontale et une verticale. Les sujets sont dessinés dans l’ordre de la liste. On peut les retirer, les déplacer ou les répéter sans recalculer les textures.

- Les [cerisiers, galets, nénuphars et cratères](dessin/nacre.cjs) se partagent entre les trois scènes. Les [ciels](dessin/ciels.cjs) et les reliefs du [voilier](dessin/voilier.cjs), des [lotus](dessin/lotus.cjs) et des [arches](dessin/arches.cjs) ont chacun leurs contours.
- Dans le [jardin](dessin/phares.cjs), la pelle pivote dans la main. Le [ponton et ses pieux](dessin/coquilles.cjs) se déplacent ensemble. Replacer le personnage assis avec le ponton. Adapter les coordonnées de [l’eau animée](eau.gd) si le profil des chutes ou des bassins change.
- Pour chaque [arbre à lanternes](dessin/the.cjs), les couples de coordonnées en fin d’entrée sont les attaches sur ses branches. Une liste vide retire les lanternes. La variante `arbre_fleuri` emporte le tronc, les deux rangs de feuillage et le galet de la corniche. La lanterne reste indépendante du dessin. La [vapeur](vapeur.gd) suit la tasse du personnage. Le satellite utilise les quatre points d’une courbe de Bézier cubique du plan. Si l’orbite change, reporter son contour sur le ciel.

## Recalculer et vérifier

Les textures précalculées en double définition sont fournies. Après modification des dessins, les produire à la racine du projet avec Node.js et `@napi-rs/canvas` 0.1.100, puis réimporter dans Godot.

```sh
node atelier_luma/labo_trois_lunes/dessin/calculer.cjs
godot --headless --path . --import
```

Avec un affichage graphique, lancer les contrôles de la visionneuse, des calques, des socles et des mouvements. Puis générer les trois comparateurs fixes. Les captures et les pages `Comparer.html` sont écrites dans les sous-dossiers de `build/labo-trois-lunes/`. Les vues `lotus/Escalier.png` et `arches/Bosquet.png` permettent de contrôler les contacts à fort zoom.

```sh
godot --path . --script res://atelier_luma/labo_trois_lunes/verifier.gd
node atelier_luma/labo_trois_lunes/dessin/apercu.cjs
```
