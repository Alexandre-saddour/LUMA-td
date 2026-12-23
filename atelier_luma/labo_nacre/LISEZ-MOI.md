# Labo de Nacre

Double-cliquer sur `Labo de Nacre.command` à la racine du jeu ou ouvrir [labo.tscn](labo.tscn) dans Godot et appuyer sur **F6**. L’étude reprend le cadrage de la [référence de l’auteur](reference.png) à 1 672 × 941 pixels. Elle fonctionne hors campagne, sans vagues ni sauvegarde.

## Examiner la scène

- **2** ouvre le comparateur. Glisser la séparation entre le modèle à gauche et le rendu Godot à droite. **1** montre la reconstruction, **3** la référence. Maintenir **Espace** pour un aller-retour rapide.
- **P** fige ou relance l’eau. **T** isole le terrain. Le bouton **Piste** révèle le cours de la rivière sous les deux traversées.
- Zoomer à la molette ou par pincement, glisser pour se déplacer et utiliser **0** pour recentrer. **Tab** masque la barre. **R** restaure le cadrage, les calques et l’animation.

## Construction et réemploi

[La maquette](nacre.tscn) fonctionne seule. La [visionneuse](labo.gd) charge l’image de référence pour la comparaison. La planète, le portail, la serre et les neuf `BuildSlot` avec leur texture Nacre proviennent du jeu.

Le [plan](dessin/plan.json) place les socles et les sujets mobiles. Pour chacun des éléments de `decor`, indiquer le nom du calque, l’abscisse, l’ordonnée et éventuellement l’échelle. Le pivot est au pied des arbres, de la maison et du jardinier, et en tête des lianes. On peut déplacer, répéter ou retirer un sujet sans refaire les textures. Les fenêtres et les petits massifs sont dessinés avec le [jardin](dessin/jardin.cjs).

L’[île](dessin/ile.cjs) porte deux étages au premier plan. La [rivière](dessin/riviere.cjs) partage le contour de la [terrasse du banc](dessin/relief.cjs). Elle passe sous la [piste](dessin/piste.cjs) puis tombe devant la falaise, dans le bassin. Les reflets, l’écume et les rides sont [animés dans Godot](courant.gd). Le reste est précalculé en double définition.

Le tracé est une illustration fixe. Pour adapter l’étude à un niveau jouable, partir de ses voies et de ses emplacements. Redessiner les berges et ajuster les trajectoires des reflets si le lit change. Les flèches et les pointillés de cette étude sont placés à la main.

## Vérifier et reconstruire

Les textures sont fournies. Après modification des dessins, lancer ces commandes depuis la racine avec Node.js et `@napi-rs/canvas` 0.1.100 disponibles.

```sh
node atelier_luma/labo_nacre/dessin/calculer.cjs
godot --headless --path . --import
```

Avec un affichage graphique, contrôler la visionneuse, les socles, la pause et la position des reflets. Examiner `Terrain.png` et `Traversee-decalee.png` dans `build/labo-nacre/` pour vérifier les rives. Le comparateur `Nacre.html` rassemble les vues fixes.

```sh
godot --path . --script res://atelier_luma/labo_nacre/verifier.gd
node atelier_luma/labo_nacre/dessin/apercu.cjs
```
