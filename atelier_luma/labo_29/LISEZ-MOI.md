# Carte 29 · La Fracture

**Version validée le 22 décembre 2026** · [Vue complète](../../.agents/skills/luma-map-art/references/images/citadelle/fracture-29-validee.png) · [Terrain nu](../../.agents/skills/luma-map-art/references/images/citadelle/fracture-29-terrain.png) · [Détail des ponts](../../.agents/skills/luma-map-art/references/images/citadelle/fracture-29-ponts.png)

Le tracé étendu est la référence approuvée du labo. Conserver ces trois captures et le [rapport des voies et socles](parcours-valide.json) lors des prochains essais. La campagne conserve sa propre scène.

Ouvrir **Labo - Carte 29.command** à la racine du projet ou exécuter [labo.tscn](labo.tscn) avec F6 dans Godot. La maquette reprend la carte de campagne [Le sceau de braise](../../scenes/sceau.tscn) dans une instance indépendante. Elle ne lance aucune vague et ne lit aucune sauvegarde.

| Touche | Vue |
| --- | --- |
| 1 | La Fracture avec les voies étendues |
| 2 | Comparaison à cadrage identique. Faire glisser la ligne entre le tracé initial de La Fracture à gauche et les voies étendues à droite. |
| 3 ou Espace maintenu | La vue de gauche en plein cadre |
| V | Alterner entre le tracé initial et la campagne comme référence |
| T | Le relief seul, puis les calques précédents |
| Molette, double clic, glisser | Zoom et déplacement |
| Tab, R | Masquer les commandes ou réinitialiser |

Le volet de comparaison utilise [le tracé initial](fracture.png) et [la campagne](reference.png). La [première étude des îles suspendues](avant.png) reste archivée. [La scène du dessin](sceau.tscn) fonctionne sans elles. Les deux aperçus HTML produits par les commandes ci-dessous contiennent les rendus et s’ouvrent hors ligne.

## Composition

Deux fractures entaillent le plateau du château jusqu’aux chaînes. Les quatre ponts laissent voir le vide entre les rives. Les départs supérieurs se rapprochent des bords. Les deux voies basses partent vers l’extérieur et traversent les [espaces signalés par l’auteur](../../.agents/skills/luma-map-art/references/images/citadelle/fracture-29-emprise.png). Le retour à droite s’infléchit plus tôt pour dégager les commandes de zoom. Le premier plan et les bords restent disponibles pour le jeu.

Le [cadrage demandé](../../.agents/skills/luma-map-art/references/images/citadelle/fracture-29-cadrage.png) conserve les deux bords du terrain. Le [cadre du labo](sceau.gd) montre 1 920 × 919 pixels à partir de la ligne 8 du dessin. Les références, le terrain seul et les captures utilisent la même fenêtre. Le test en jeu garde la vue 1 920 × 1 080 de la campagne, avec son interface au premier plan.

Les [ailes](dessin/ailes.cjs), [le plateau central](dessin/citadelle.cjs), [les accents](dessin/accents.cjs) et les [viaducs](dessin/ouvrages.cjs) ont des dessins indépendants. Les outils de dessin communs et les pinceaux du labo des îlots fournissent notamment les voûtes, la roche, le ciel et les coulées.

Le labo conserve les quatre identifiants de voie, leur vague d’ouverture, la projection et les 60 instances de `BuildSlot`. [Les parcours](dessin/parcours.gd) et [les positions et orientations des socles](dessin/postes.json) sont propres à cette variante. Les sommets sont exprimés dans le repère du chemin. Les valeurs d’arrondi sont mesurées au sol. Le labo applique ces données sur une instance isolée avant la création de la simulation. `Chemin` dessine les nouvelles courbes directement. L’illustration de piste d’origine reste réservée à la campagne.

[Le montage](sceau.gd) attache les ombres aux éléments mobiles. Les piles et l’ombre de la voie sont sous la piste, les parapets au-dessus. Les socles reposent tous sur les plateaux. Il reste possible de déclarer des pics indépendants dans `mobiles` pour une autre étude.

## Réviser la géométrie

Après un changement de tracé ou de placement, [extraire](dessin/extraire.gd) la nouvelle géométrie. [Le profil des rives](dessin/rives.cjs) détermine la découpe des trois plateaux et la portée des ouvrages. Chaque pont se centre sur les intersections entre les deux rives et la portion droite de sa voie. [`relever`](dessin/ouvrages.cjs) trouve le segment rectiligne qui franchit les deux rives, même après l’ajout d’un virage. L’étude attend une traversée par voie. Le précalcul vérifie toute la largeur de la chaussée sur le masque des dessus du basalte et autorise le vide uniquement sous le tablier. Adapter les parois si une route croise un flanc.

Les [contrôles des assises](dessin/appuis.cjs) échantillonnent neuf points par socle fixe. La mesure de surface compte les pixels des dessus visibles des trois plateaux avant les routes, les socles et les ornements. Pour comparer à cadre constant en 1920 × 1080, elle conserve les lignes 90 à 909 et retire les 120 pixels de droite à partir de la ligne 660. Cette mesure exclut les parois. Elle ne prédit ni la longueur de route disponible ni l’équilibrage. Vérifier visuellement les raccords et la lisibilité en préparation puis en combat.

Depuis la racine du projet, avec Godot 4.7 et, pour le précalcul ou l’aperçu, Node.js avec `@napi-rs/canvas` 0.1.100 accessible. Les PNG fournis sont déjà précalculés à 2×.

```sh
godot --headless --path . --script res://atelier_luma/labo_29/dessin/extraire.gd
node atelier_luma/labo_29/dessin/calculer.cjs
godot --headless --single-threaded-scene --path . --import
godot --path . --audio-driver Dummy --script res://atelier_luma/labo_29/verifier.gd
node atelier_luma/labo_29/dessin/apercu.cjs
```

Dans `build/labo-29/`, `Avant-apres.html` compare le tracé initial de La Fracture et sa variante étendue et `Sceau.html` conserve la comparaison avec la campagne. Les captures demandent un affichage graphique.

## Vérifier dans le jeu

[Le contrôle des parcours](controle_parcours.gd) exerce la sélection des 60 emplacements, les 4 entrées, les distances arrondies, les ouvertures, la rotation des portails et la reprise sur la variante. [Le test en jeu](en_jeu.gd) capture la préparation et le combat dans la session temporaire de Cartographie. Il vérifie que les voies et les positions réellement simulées correspondent au rendu. Le contrôle [d’emprise](../commun/emprise.gd) exige ici un tronçon de 20 pixels au moins de chaque côté et dans chaque tiers du bas, hors abords des accès. Ce seuil est propre au labo de la 29.

Le contrôle suivant compare le labo au rapport validé et, séparément, la campagne à son état initial. Pour étudier un autre tracé, retirer la comparaison au rapport validé de la commande du labo et conserver le nouveau rapport à part.

```sh
mkdir -p build
d=$(mktemp -d "$PWD/build/controle-29-XXXXXX")
godot --headless --path . --script res://atelier_luma/labo_29/controle_parcours.gd
godot --headless --path . --script res://tests/cartographie.gd -- 29 "rapport=$d/origine.json"
godot --path . --audio-driver Dummy --script res://atelier_luma/labo_29/en_jeu.gd -- 29 \
  "comparer=$PWD/atelier_luma/labo_29/parcours-valide.json" \
  "rapport=$d/etude.json" "captures=$d/jeu"
godot --headless --path . --script res://tests/cartographie.gd -- 29 "comparer=$d/origine.json"
```
