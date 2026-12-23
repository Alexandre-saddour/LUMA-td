# Nacre · Le moulin

Lancer `Labo du moulin.command` depuis le Finder ou ouvrir [labo.tscn](labo.tscn) dans Godot et appuyer sur **F6**. Cette étude reprend le cadrage de la [référence de l’auteur](reference.png) à 1 672 × 941 pixels. Elle fonctionne hors campagne, sans vagues ni sauvegarde.

## Examiner le relief et l’animation

- **2** ouvre le comparateur. Déplacer la séparation entre le modèle à gauche et le rendu Godot à droite. **1** montre la reconstruction et **3** la référence. Maintenir **Espace** pour une comparaison rapide.
- **P** fige ou relance les ailes et les reflets. **T** isole le terrain. Couper **Décor** pour examiner le bassin sans ponton et la façade sans portes.
- Zoomer à la molette ou par pincement et glisser pour se déplacer. **0** recentre la vue. **Tab** masque la barre. **R** restaure les calques, le cadrage et la phase initiale des animations.

## Construction

[La maquette](moulin.tscn) se lance seule. La [visionneuse](labo.gd) charge l’image du modèle pour la comparaison. La planète, les neuf `BuildSlot` et leur texture Nacre, le portail et la serre viennent du jeu.

La [piste](dessin/piste.cjs) partage son [contour et ses marquages](../commun/ruban_nacre.cjs) avec le premier [labo de Nacre](../labo_nacre/LISEZ-MOI.md). Les ombres portées sur le sol passent sous la piste. Le dessin du parcours est fixe. Le premier plan étendu conserve les proportions de l’illustration. Pour un niveau jouable, partir de ses voies et de ses emplacements avant de dimensionner cette bande de prairie.

La [falaise](dessin/ile.cjs), le [pré](dessin/prairie.cjs) et les [portes](dessin/village.cjs) utilisent le même profil au pied du mur. Cela permet de suivre le dénivelé jusqu’à la plus petite porte. La rive du bassin est dessinée en entier sous le ponton. Les [reflets](reflets.gd) se déplacent derrière ses pieux.

## Réemploi

Dans le [plan](dessin/plan.json), chaque entrée de `decor` contient le nom du calque, les coordonnées de son ancrage et une échelle facultative. Déplacer, répéter ou retirer un cerisier, le moulin, la maison, le lapin, le linge, l’arrosoir ou le ponton se fait sans recalcul des images. `hameau` regroupe les trois portes et `fleurs` regroupe les massifs. Modifier leurs dessins pour en changer les détails.

Le moulin emporte l’axe, les ailes et le moyeu lors d’un déplacement. La rotation s’effectue avant la réduction verticale liée à la perspective. Le plan règle la projection et la vitesse en tours par minute. Si le bassin change de place, ajuster ses reflets et l’ancrage du ponton.

## Reconstruire et contrôler

Les textures sont fournies. Après modification des dessins, les recalculer en double définition depuis la racine du projet avec Node.js et `@napi-rs/canvas` 0.1.100.

```sh
node atelier_luma/labo_moulin/dessin/calculer.cjs
godot --headless --path . --import
```

Avec un affichage graphique, tester la visionneuse, les socles, la pause, les mouvements et leurs limites. Les vues rapprochées du moulin, du hameau et du bassin ainsi que le comparateur fixe `Moulin.html` se trouvent ensuite dans `build/labo-moulin/`.

```sh
godot --path . --script res://atelier_luma/labo_moulin/verifier.gd
node atelier_luma/labo_moulin/dessin/apercu.cjs
```
