# Nacre · L’observatoire

Ouvrir `Labo de l’observatoire.command` dans le Finder ou lancer [labo.tscn](labo.tscn) avec **F6** dans Godot. La maquette reprend le cadrage de la [référence de l’auteur](reference.png) à 1 672 × 941 pixels. Elle fonctionne hors campagne, sans vagues ni sauvegarde.

## Examiner la carte

- **2** affiche le modèle à gauche et le rendu Godot à droite. Glisser la séparation. **1** montre la reconstruction, **3** la référence. Maintenir **Espace** pour une comparaison rapide.
- **P** suspend ou relance les animations. **T** isole le terrain. Couper **Piste** pour suivre le lac jusqu’à la cascade et voir le pont sous le socle central. Couper **Socles** pour examiner ses appuis.
- Zoomer à la molette ou par pincement et glisser pour se déplacer. **0** recentre la vue. **Tab** masque la barre. **R** restaure les calques, le cadrage et la phase initiale.

## Construction

[La scène](observatoire.tscn) se lance sans la visionneuse. Seul le comparateur a besoin de l’illustration fournie. La planète, les neuf `BuildSlot` et leur texture Nacre, le portail et la serre viennent du jeu.

La [piste](dessin/piste.cjs) partage son [contour illustré](../commun/ruban_nacre.cjs) avec le jardin et le moulin. Le tracé est fixe. La grande bande en bas conserve la composition du modèle. Pour une carte jouable, partir des courbes et des emplacements de la campagne, quitte à réduire la hauteur des terrasses et à recadrer le bassin.

La [falaise](dessin/ile.cjs) ménage une ouverture sur les nuages. Le [lac](dessin/eau.cjs) est continu sous la chaussée. Le petit pont de nacre reste indépendant de la voie. Le [shader du lac](lac.gdshader) projette la silhouette de la piste sur l’eau. La [scène](observatoire.gd) actualise la projection si la piste se déplace et retire l’ombre si on la masque. Les reflets passent sous le pont.

## Réemploi

Dans le [plan](dessin/plan.json), `arriere` et `decor` placent les éléments derrière et devant le plateau. Une entrée contient le nom du dessin, les coordonnées de son ancrage et, si nécessaire, une échelle commune ou deux échelles horizontale et verticale. Déplacer, retirer ou répéter les sujets dans ces listes ne demande aucun nouveau calcul des textures.

- L’[observatoire](dessin/terrasse.cjs) emporte son escalier, son banc, sa lampe et son axe de visée. `lunette` règle le pivot local, l’angle, l’amplitude en degrés et la période en secondes.
- [La bibliothèque et le lecteur](dessin/lisiere.cjs) ont deux ancrages distincts. La [page](feuillet.gd) reste attachée au livre du lecteur. En déplaçant la façade, vérifier la hauteur du seuil et les pieds du lecteur.
- Le [lotus et les feuilles](dessin/lotus.cjs) flottent autour de leurs ancrages. Les [rides et les filets de la chute](reflets.gd) suivent les dimensions de cette étude. Si les bassins changent de forme, adapter leurs positions et les rives du pont.

## Recalculer et contrôler

Les textures statiques sont fournies. Après modification des dessins, les recalculer en double définition depuis la racine du projet avec Node.js et `@napi-rs/canvas` 0.1.100.

```sh
node atelier_luma/labo_observatoire/dessin/calculer.cjs
godot --headless --path . --import
```

Avec un affichage graphique, lancer les vérifications puis générer le comparateur fixe. Les images et `Observatoire.html` sont écrits dans `build/labo-observatoire/`. Comparer `Terrain.png`, `Traversee.png` et `Appuis.png` pour contrôler le déplacement de l’ombre. La vue animée est dans Godot.

```sh
godot --path . --script res://atelier_luma/labo_observatoire/verifier.gd
node atelier_luma/labo_observatoire/dessin/apercu.cjs
```
