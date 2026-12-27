# LUMA · Comparer les 21 études

Double-cliquer sur **Labo - Avant-après.command** à la racine du projet, ou ouvrir [labo.tscn](labo.tscn) dans Godot 4.7 et appuyer sur **F6**. Le volet de gauche montre la référence. Celui de droite montre la reconstruction animée dans Godot. Glisser la ligne pour les comparer au même cadrage. Le labo s’ouvre sur **04 · À la dérive**. Le menu donne accès aux 21 planches.

| Action | Commande |
| --- | --- |
| Choisir une image | Cliquer sur le titre en bas à gauche ou utiliser **←** et **→** |
| Voir la reconstruction, comparer, voir la référence | **1**, **2**, **3** |
| Montrer brièvement la référence | Maintenir **Espace** |
| Figer ou relancer le mouvement | **P** |
| Examiner le relief | **T**, puis **T** pour retrouver les calques précédents |
| Zoomer ou déplacer la vue | Molette ou pincement, puis glisser en dehors de la ligne |
| Recentrer, réinitialiser, masquer la barre | **0**, **R**, **Tab** |

| Numéros du labo | Tracés et repères | Fiche du skill |
| --- | --- | --- |
| 01 à 06 | [Banquise céleste](glace/dessin/plan.json) | [Glace](../../.agents/skills/luma-map-art/references/biome-glace.md) |
| 07 à 13 | [Citadelle de l’éclipse](citadelle/dessin/plan.json) | [Citadelle](../../.agents/skills/luma-map-art/references/biome-citadelle.md) |
| 14 à 21 | [Jardins du couchant](couchant/dessin/plan.json) | [Couchant](../../.agents/skills/luma-map-art/references/biome-couchant.md) |

Le [labo de l’étang](../labo_couchant/LISEZ-MOI.md) reste indépendant. Les numéros ci-dessus suivent l’ordre des études, sans correspondance avec celui de la campagne.

## Origine et limites

La première version de ces trois séries provient d’une copie locale antérieure de l’atelier. Les calques ont été recalculés à partir du code. La [visionneuse](labo.gd) charge les PNG fournis depuis le skill. Les [scènes autonomes](carte.gd) assemblent uniquement leurs calques, les mouvements, les socles et les accès. On peut les lancer individuellement avec **F6**.

Les tracés et les ponts sont dessinés pour chaque maquette. Les socles utilisent les textures du jeu. Leurs couleurs, certains volumes et les accessoires peuvent différer des illustrations. Les mouvements sont des propositions. Avec **T**, les éléments intégrés au relief restent visibles. Ce labo n’ouvre aucune partie et ne modifie aucune carte de campagne.

### 04 · À la dérive

La [nouvelle maquette](glace/derive.tscn) conserve le [tracé, les chevrons, les accès et les neuf socles](glace/dessin/plan.json). Le [dessin](glace/dessin/derive.cjs) sépare le ciel et l’eau, les appuis et les plaques, les glaces flottantes, les nuages proches, les sapins, la piste et les chaperons des ponts. La scène anime les éclats de l’eau et applique une [palette locale](glace/socle_derive.gdshader) aux socles de glace. Le portail et la serre reprennent les formes de [l’atelier de la Citadelle](../labo_citadelle/dessin/chaines/acces.cjs) avec des reflets et des pieds adaptés à la neige.

Dans la vue **T**, suivre les deux pieds de chaque arche. En rétablissant la piste, vérifier que les deux rangées de blocs laissent le chevron entier. La [fiche Banquise](../../.agents/skills/luma-map-art/references/biome-glace.md#à-la-dérive) conserve la planche, le rendu et le terrain isolé.

## Refaire les captures

Les calques sont déjà fournis. Après une modification de scène, lancer ce contrôle depuis la racine avec un affichage graphique.

```sh
godot --path . --audio-driver Dummy --minimized --script res://atelier_luma/labo_etudes/verifier.gd
```

Le [contrôle](verifier.gd) parcourt les 21 références, teste les commandes et compare deux instants du rendu. Il écrit les captures fixes et le comparateur local dans `build/labo-etudes/index.html`. Ce dernier lit aussi les originaux du dépôt. Le laisser dans son dossier.

## Redessiner les calques

Chaque plan utilise un repère de 855 × 481 unités. Le [précalcul](dessin.cjs) dessine les couches à quatre pixels par unité puis vérifie les contacts de la piste avec la surface utile des socles et les motifs opaques du calque de décor. Les reliefs, les appuis et les ombres restent à examiner visuellement.

Après modification d’un dessin, utiliser Node.js avec `@napi-rs/canvas` 0.1.100, puis refaire les captures. Par exemple pour les Jardins, installer la dépendance dans le dossier de travail si elle manque.

```sh
npm install --prefix build/labo-etudes/outils @napi-rs/canvas@0.1.100
export NODE_PATH="$PWD/build/labo-etudes/outils/node_modules"
node atelier_luma/labo_etudes/couchant/dessin/preparer.cjs
godot --headless --path . --import
```

Remplacer `couchant` par `glace` ou `citadelle` pour les autres séries. Après une modification commune, redessiner les trois.
