# Labo de la Citadelle · Failles et ponts

Double-cliquer sur **Labo des failles.command** à la racine du projet. Dans Godot 4.7, ouvrir [labo.tscn](labo.tscn) et lancer la scène avec F6. La [carte sans interface](failles.tscn) fonctionne seule. Il s’agit d’une étude visuelle sans vagues, sauvegarde ou lien avec la campagne.

| Commande | Effet |
| --- | --- |
| **1**, **2**, **3** | Afficher la reconstruction, le comparateur à glissière ou la référence. La référence est toujours à gauche dans le comparateur. |
| **V** | Alterner entre les deux tracés au même zoom. |
| **T** | Isoler le terrain puis rétablir les calques visibles. |
| **Espace maintenu** | Examiner momentanément l’image fournie. |
| **Molette**, **double clic**, **glisser** | Zoomer ou déplacer la vue. |
| **0**, **R**, **Tab** | Recentrer, tout réinitialiser ou masquer la barre. |

## Ce que vérifie la variante

Dans [plan.json](dessin/plan.json), les deux côtés du U passent de 690 et 980 à 645 et 1 027. Le tablier remonte de 578 à 538. Les piles s’allongent de 40 pixels et le parapet se redresse. La coulée, les rives et le premier plan gardent leurs coordonnées. Les mêmes 15 `BuildSlot` sont réutilisés. Les emplacements 3, 4, 6, 9, 10, 11, 12 et 14 changent de position avec leur ombre.

La variante est dessinée à partir des paramètres du virage et des déplacements choisis pour cette étude. La traversée suppose une piste horizontale et une faille verticale au droit du pont. Les dimensions et le style de l’arche sont propres à ce type de passage. Pour une traversée oblique ou une carte jouable, repartir des courbes et des intersections de `Chemin` dans la scène concernée.

## Réemploi

- [ile.gd](../commun/ile.gd) assemble le fond du jeu, le portail, la serre et les socles. [failles.gd](failles.gd) orchestre les couches du labo et garde l’identité des tours pendant le changement de tracé.
- [pinceaux.cjs](../commun/pinceaux.cjs), [roche.cjs](../commun/roche.cjs) et [details.cjs](../commun/details.cjs) fournissent les masques, la lumière, les pans de basalte et les accessoires utilisés aussi dans le [labo des terrasses](../labo_citadelle/LISEZ-MOI.md).
- [corniche.cjs](../commun/corniche.cjs) dessine une marche basse. Les profils `haut` et `bas` relient les mêmes pans par des segments ou des courbes indépendantes. Rapprocher ces profils pour que la marche rejoigne le sol. La teinte dépend de l’orientation du pan. Le reflet peut être froid (valeur négative), chaud (positive) ou absent (zéro). [corniches.cjs](dessin/corniches.cjs) contient les profils propres aux deux virages et aux accès.
- [sol.cjs](dessin/sol.cjs), [ravin.cjs](dessin/ravin.cjs) et [faille.cjs](dessin/faille.cjs) définissent les volumes propres à cette île. [front.cjs](dessin/front.cjs) recouvre le pied de l’arche. Garder les parties de relief qui passent devant le chemin sur un plan distinct.
- [piste.cjs](dessin/piste.cjs) calcule les deux bords du U et les marques. [Le pinceau commun](../commun/piste.cjs) applique l’émail. [pont.cjs](../commun/pont.cjs) place l’arche sous la chaussée et les deux parapets au-dessus. [controle.cjs](dessin/controle.cjs) vérifie une enveloppe elliptique de chaque socle par rapport à la piste et aux autres emplacements.
- [calculer.cjs](dessin/calculer.cjs) précalcule les calques au double du format 1 672 × 941. Les PNG et les cadres sont fournis. En ouvrant le labo, Godot charge les deux tracés et alterne leur visibilité. Aucune peinture de terrain ne se fait en cours d’affichage. La référence est réservée à la comparaison.

## Reproduire les rendus

Après modification du dessin, exécuter depuis la racine du projet avec Node.js et `@napi-rs/canvas` 0.1.100 accessible à Node.

```sh
node atelier_luma/labo_failles/dessin/calculer.cjs
godot --headless --path . --import
```

Pour les captures et le comparateur hors ligne, utiliser un affichage graphique. Cette étape fonctionne avec les calques fournis.

```sh
godot --path . --script res://atelier_luma/labo_failles/verifier.gd
node atelier_luma/labo_failles/dessin/apercu.cjs
```

Dans `build/labo-failles/`, ouvrir `Failles.html` ou les captures en pleine définition. `Passage.png` montre le terrain, la reconstruction et la variante dans cet ordre. `Virage.png` et `Virage-terrain.png` montrent le coude près de la serre à 5×, avec et sans la piste et les accessoires. Le contrôle compare les pixels du terrain nu entre les deux réglages et vérifie les changements de position, les ombres et la visionneuse.
