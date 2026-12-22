# Labo de la Citadelle de l’éclipse

Double-cliquer sur `Labo de la citadelle.command` à la racine du jeu, ou ouvrir [labo.tscn](labo.tscn) puis appuyer sur F6 dans Godot 4.7. La scène est une étude visuelle indépendante de la campagne, sans sauvegarde ni vagues.

## Comparer

- **1**, **2** et **3** affichent la reconstruction, le comparateur et la référence. Déplacer la ligne verticale en mode comparaison. L’image fournie est à gauche.
- Maintenir **Espace** pour examiner la référence au même cadrage. La molette, le pincement ou le double clic permettent de zoomer. Glisser pour se déplacer.
- **T** isole le terrain et rétablit ensuite les calques visibles. Les boutons commandent séparément les terrasses, la piste, les socles, les détails et les accès.
- **0** recentre la vue. **Tab** masque la barre. **R** rétablit l’affichage initial. **Échap** quitte la vue agrandie puis le labo.

## Construction

[La maquette](citadelle.gd) assemble les illustrations du jeu et les calques transparents de [calques](calques). Ses 13 emplacements utilisent le composant `BuildSlot` et le dessin `assets/atlas/citadelle/socle.svg`. Le repère de composition est de 1 672 × 941 pixels. [La visionneuse](labo.gd) est seule à charger le modèle en jeu. La maquette et les dessins sont indépendants du fichier `reference.png`.

Les contours et les hauteurs ont été dessinés sur mesure d’après l’image. [Le sol](dessin/sol.cjs) délimite la zone de roche à l’intérieur de l’île. [Les terrasses](dessin/terrasses.cjs) donnent les sommets et les pieds des parois. [La piste](dessin/piste.cjs) et [les accents](dessin/details.cjs) sont sur leurs propres calques. Ces formes fixes permettent de juger les volumes de la référence. Pour en faire une carte jouable, il faudrait définir les courbes de déplacement et rattacher le relief à la géométrie de jeu.

Les [pinceaux](../commun/pinceaux.cjs), le [basalte](../commun/roche.cjs), le [rendu de la piste](../commun/piste.cjs) et la [visionneuse](../commun/visionneuse.gd) sont partagés avec le [labo des failles](../labo_failles/LISEZ-MOI.md). Les silhouettes et les placements restent propres à chaque étude.

## Refaire les captures

Lancer depuis la racine du projet avec un affichage graphique. La seconde commande rassemble les captures dans un fichier HTML autonome.

```sh
godot --path . --script res://atelier_luma/labo_citadelle/verifier.gd
node atelier_luma/labo_citadelle/dessin/apercu.cjs
```

Les résultats sont dans `build/labo-citadelle/`. Les PNG précalculés sont fournis. Pour les redessiner après une modification des sources, utiliser Node.js avec `@napi-rs/canvas` 0.1.100 accessible dans le chemin de recherche de Node, puis actualiser l’import.

```sh
node atelier_luma/labo_citadelle/dessin/calculer.cjs
godot --headless --path . --import
```
