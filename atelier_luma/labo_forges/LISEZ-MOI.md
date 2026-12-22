# Labo des Forges

Double-cliquer sur `Labo des forges.command` à la racine du jeu, ou ouvrir [labo.tscn](labo.tscn) dans Godot 4.7 et appuyer sur **F6**. La maquette reprend le cadrage de l’illustration de 1 671 × 941 pixels. Elle fonctionne hors campagne, sans vagues ni sauvegarde.

## Examiner la scène

- **P** ou le bouton **Pause** fige et relance les six mécanismes. **G** montre les puits avec ou sans les roues.
- **2** ouvre le comparateur. Déplacer la séparation pour voir le modèle à gauche et le rendu Godot à droite. **1** et **3** passent de l’un à l’autre. Maintenir **Espace** pour une comparaison rapide.
- Zoomer à la molette ou par pincement, glisser pour se déplacer, utiliser **0** pour recentrer.
- **T** isole le terrain et ses mécanismes. Couper la piste ou les socles séparément avec les boutons pour voir les raccords.
- **Tab** masque la barre. **R** restaure les calques, le cadrage et la position initiale des roues, puis relance l’animation.

## Construction

[forges.tscn](forges.tscn) se lance seule. Seule la [visionneuse](labo.gd) charge `reference.png`. L’île, le château, la planète, les accès, le fanion et les 15 `BuildSlot` viennent du jeu. Le sol et le tracé du premier labo de la Citadelle servent de base. La piste est une illustration fixe. Pour la campagne, redessiner les ouvertures en fonction des voies et des placements du niveau.

[Le basalte](dessin/basalte.cjs), [les puits](dessin/puits.cjs), [le premier plan](dessin/avant.cjs) et les décors sont précalculés à 2×. La face de la roche masque le bas des grandes roues. Deux roues latérales passent derrière les socles. Le foyer central reste au-dessus de sa couronne. Les petites silhouettes du fond près du château appartiennent à l’île statique.

[Les mécanismes](dessin/mecanismes.json) décrivent quatre profils de disques réutilisés pour six roues. Les dimensions et les pivots sont en pixels du dessin. La projection comprime l’axe vertical, la profondeur donne l’épaisseur visible. La phase est en degrés et la vitesse en tours par minute, positive dans le sens horaire. Les rotations sont décoratives et indépendantes. La maquette ne simule pas la transmission physique entre roues.

Pour réutiliser le mécanisme, générer un disque avec [engrenage.cjs](../commun/engrenage.cjs) et donner à chaque ouverture une texture dont la couleur représente l’éclairage et l’alpha le contour. [Rouages](../commun/rouages.gd) fait varier l’angle du [shader](../commun/engrenage.gdshader) sur cette seule fenêtre. Modifier la phase ou la vitesse ne demande aucun précalcul. Pour déplacer un puits, adapter son profil et sa lumière ainsi que le cadre et le pivot avant de recalculer.

## Reproduire les vérifications

Les textures sont fournies. Après modification des dessins, lancer depuis la racine du projet avec Node.js et `@napi-rs/canvas` 0.1.100 disponibles.

```sh
node atelier_luma/labo_forges/dessin/calculer.cjs
godot --headless --path . --import
```

Avec un affichage graphique, contrôler la visionneuse, les 15 socles, la pause, les six zones animées et les parties opaques qui les masquent. Le comparateur HTML rassemble les vues fixes dans `build/labo-forges/Forges.html`.

```sh
godot --path . --script res://atelier_luma/labo_forges/verifier.gd
node atelier_luma/labo_forges/dessin/apercu.cjs
```
