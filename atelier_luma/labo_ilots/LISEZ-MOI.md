# Labo de la Citadelle · Îlots enchaînés

Double-cliquer sur **Labo des îlots.command** à la racine du projet, ou ouvrir [labo.tscn](labo.tscn) dans Godot et lancer avec F6. La [scène seule](ilots.tscn) fonctionne sans la référence. Étude visuelle hors campagne, sans vagues ni sauvegarde.

| Commande | Effet |
| --- | --- |
| **1**, **2**, **3** | Afficher la reconstruction, glisser la séparation entre les deux vues, afficher la référence. |
| **Espace maintenu** | Revoir la référence au cadrage courant. |
| **V** | Déplacer les ponts, la piste et les huit petits îlots. |
| **T** | Conserver uniquement le ciel et le terrain. Les petites îles restent visibles. |
| **Molette**, **double clic**, **glisser** | Zoomer ou déplacer la vue. |
| **0**, **R**, **Tab** | Recentrer, tout réinitialiser ou masquer les commandes. |

## Changer la composition

[Le plan](dessin/plan.json) utilise les coordonnées de la planche de 1 670 × 941 pixels. Les identifiants des socles commencent à 1. Les huit valeurs de `satellites` donnent l’échelle commune au pic, au socle et à son ombre. La variante modifie les positions 3 à 6 et 11 à 14. Les sept autres restent fixes. [La scène](ilots.gd) déplace les mêmes instances de `BuildSlot` et bascule entre deux séries de calques précalculés.

- [Les ailes](dessin/ailes.cjs) et [l’île centrale](dessin/centre.cjs) ont chacune leur silhouette. Le [basalte suspendu](../commun/basalte_suspendu.cjs) relie les sommets aux pointes exposées à la lave. Les [corniches](../commun/corniche.cjs) relient la face éclairée au pied des marches sur le plateau.
- [La chaîne](../commun/chaine.cjs) utilise deux attaches et l’ordonnée de la courbe au milieu de la portée. Les anneaux et maillons sont dessinés ensemble. Les deux chaînes disposent de textures séparées. La même [chute de lave](dessin/accents.cjs) est utilisée deux fois en miroir.
- [Les viaducs](../commun/viaduc.cjs) suivent les deux lignes droites hautes de la [piste](dessin/voie.cjs). La variante les remonte de 17 pixels et décale leur axe de 12 pixels vers l’extérieur. Le pied des tours reste à la cote 459. Le bas du U remonte de 14 pixels. Vérifier la jonction des piles avec les rives et le passage des tours à chaque nouvelle composition.
- Le dessin de la voie suppose ici deux ponts horizontaux et un U central. Les trois grandes îles sont composées pour ces deux tracés. Pour la campagne, recalculer les points d’appui et la portée à partir de la voie jouable et des bords de chaque île.

## Reproduire les rendus

Depuis la racine avec Node.js, `@napi-rs/canvas` 0.1.100 et Godot 4.7. Les deux premières commandes sont utiles après modification du plan ou du dessin. Les calques précalculés à 2× sont fournis.

```sh
node atelier_luma/labo_ilots/dessin/calculer.cjs
godot --headless --path . --import
godot --path . --script res://atelier_luma/labo_ilots/verifier.gd
node atelier_luma/labo_ilots/dessin/apercu.cjs
```

Le contrôle graphique demande un affichage. Il vérifie la position des socles et des ombres dans les deux sens, puis compare les grandes îles pixel par pixel une fois les huit petits pics masqués. Dans `build/labo-ilots/`, ouvrir `Ilots.html` ou examiner `Arche.png`, `Arche-variante.png` et `Chaine.png` à 3×. Les images du labo sont dessinées par code et assemblées avec les ressources de LUMA. Le précalcul ne lit aucune image de référence.
