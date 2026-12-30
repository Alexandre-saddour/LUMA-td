---
name: luma-map-art
description: "Créer ou refaire les cartes jouables de LUMA dans Godot selon la méthode validée sur la carte 1 bis, La pluie des Perséides. Utiliser pour la génération de maps, la direction artistique, la transposition d’une référence ou d’un pack en calques, le cadrage, le tracé, les socles et l’évaluation en combat. Hors équilibrage purement numérique."
---

# LUMA · Générer une carte jouable

**La pluie des Perséides, carte 1 bis, est la référence validée pour la refonte de toute la campagne.** Une carte à refaire est une création complète. Repartir du modèle demandé et des décisions que le joueur doit pouvoir prendre. Redéfinir ensemble la caméra, le parcours, les accès, les socles, la palette et les volumes. Le numéro de carte indique où l’intégrer. Il ne prescrit aucune silhouette, projection, quantité de socles ou position héritée.

## Voir le résultat de référence

Lire la section « Cartes de LUMA » de [AGENTS.md](../../../AGENTS.md) et la [direction artistique des Perséides](references/perseides.md). Ouvrir réellement les images fournies pour la demande. Pour voir le modèle complet, lancer ces commandes depuis la racine du jeu, avec affichage, après l’import Godot.

```sh
d=$(mktemp -d)
etude=res://.agents/skills/luma-map-art/scripts/etude.gd
godot --path . --minimized --audio-driver Dummy --script "$etude" -- \
  res://scenes/niveau_01_bis.tscn "$d/perseides" 1672 941
```

Ouvrir `01-natif.png`, `preparation/01.png` et `combat/01.png` dans le dossier produit. La [scène](../../../scenes/perseides.tscn) suffit pour obtenir ces vues, même sans le pack source. Le [panorama seul](../../../assets/atlas/nacre/perseides/terrain.png) comporte des marges et des zones normalement recouvertes. Il manque la route, les supports, les bâtiments et les roches. En l’absence d’affichage, examiner les calques disponibles et préciser quelles vues restent à vérifier.

## Choisir la composition

- **Reproduction fidèle.** L’image désignée par l’auteur fixe le point de vue, les proportions, les teintes, la disposition et les détails. Utiliser ses calques, ses masques et ses coordonnées quand ils sont disponibles. Faire coïncider les interactions avec l’image. Pour une ressemblance exacte, mesurer le rendu au format natif.
- **Création libre ou refonte.** Dessiner une composition originale dans l’esprit des Perséides. Définir les lacets, les zones de tir, l’horizon et les grands plans dès le croquis. La direction visuelle se transpose à chaque monde. Choisir ses matières, ses couleurs, son tracé et ses points d’intérêt. Les six bassins, les huit croix et le trajet de droite à gauche appartiennent à la 1 bis.
- **Critique ou maquette demandée.** Rester dans la portée demandée. Une retouche explicitement limitée au décor d’une scène suit les règles de retouche du dépôt. Une refonte autorise une nouvelle géométrie.

## Passer du dessin à la partie

Suivre le [guide de fabrication et de contrôle dans Godot](references/godot.md).

1. **Fixer le cadre.** Conserver une image maîtresse à sa définition native. Relever les limites des plans, les entrées, la sortie, le centre des croix et l’axe des voies dans le même repère. Pour une création libre, tester le parcours et les placements avec le vrai HUD avant de détailler le terrain.
2. **Construire le niveau.** Dans la scène locale, caler les `Curve2D`, les socles interactifs et les accès. Vérifier les marges, la couverture et l’alignement avec les sprites. Régler la projection et la taille des acteurs à partir du dessin.
3. **Assembler les plans.** Privilégier les éléments fournis. Créer les pièces manquantes selon le besoin. Précalculer les surfaces fixes et leurs raccords. Garder la piste, les socles, les croix, les accès et les effets manipulables. Le niveau fonctionne sans ouvrir l’illustration de comparaison.
4. **Vérifier la fidélité et le jeu séparément.** Examiner le plateau au repos sans interface, puis la préparation, le placement, le zoom et une vague avec tours et créatures. Vérifier les reflets en mouvement, la pause et la reprise. Corriger les écarts observés et reprendre les vues touchées.
5. **Rapporter les résultats.** Distinguer le rendu validé, les mesures géométriques, les essais de partie et leurs limites. Pour une refonte, expliquer les choix du nouveau parcours. Appliquer les règles de livraison du dépôt.

Pour les prochaines validations de l’auteur, consigner le choix réutilisable dans la fiche de direction et le procédé vérifié dans le guide Godot. Distinguer les choix propres à un dessin des principes communs.
