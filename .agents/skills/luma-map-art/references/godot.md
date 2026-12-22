# Travailler dans LUMA

Les commandes partent du dossier contenant `project.godot`. Sur une copie neuve, importer les ressources avec Godot 4.7 avant d’exécuter les scripts. Les captures demandent un affichage graphique. Une simple discussion ou une évaluation d’images fournies ne demande aucune écriture dans le projet.

## Maquette ou reproduction

Isoler chaque étude dans son propre dossier sous `atelier_luma/`. Réserver l’image fournie à la comparaison. La scène doit se reconstruire indépendamment du modèle. Conserver les vraies pièces du jeu quand elles correspondent au modèle. Distinguer une piste de maquette fixe d’une piste jouable calculée depuis les courbes.

Consulter les labos de la fiche du biome s’ils existent. Avant de reprendre un outil de [dessin partagé](../../../../atelier_luma/commun/pinceaux.cjs), repérer les couleurs, les profils de paroi et les ombres qu’il impose. Adapter la matière localement. Après une modification partagée, recalculer et contrôler les études utilisatrices avec leurs guides et leurs scripts de vérification.

## Carte jouable

Suivre [Une carte](../../../../ARCHITECTURE.md#une-carte) et les règles du dépôt. Dans [campagne.tscn](../../../../scenes/campagne.tscn), suivre le numéro vers `niveau_XX.tscn`, puis sa ressource `map`. Lire les courbes, les transformations du décor et de ses parents. Le dessin de campagne utilise 1 920 × 1 080. Pour convertir les positions des socles vers le décor, utiliser `decor.to_local(socle.global_position)` dans une instance. Ne pas supposer que tous les niveaux ont la même échelle.

### Mesurer la place des routes

Examiner les voies et les socles en vue d’ensemble avec le bandeau supérieur, les achats et le zoom. Pour relever les marges d’une ou plusieurs scènes, lancer la commande suivante. Sans numéro, elle lit toute la campagne en mémoire.

```sh
godot --headless --path . --script res://atelier_luma/commun/emprise.gd -- 29
```

Le [diagnostic commun](../../../../atelier_luma/commun/emprise.gd) mesure les axes issus de `BoardLayout` dans le repère de l’écran, avec la caméra à 1×. Il fonctionne aussi sur une instance de labo via `mesurer(carte)`. [L’étude graphique](../scripts/etude.gd) écrit un fichier `NN-emprise.json` à côté des vues. Le rapport de Cartographie reste séparé.

- `marges_axe_px` mesure la distance minimale des axes aux bords gauche, droit et bas de `BoardLayout.TERRAIN`, accès inclus. Une valeur faible peut correspondre à un simple départ.
- `trajets_dans_les_bandes_px` estime la longueur cumulée projetée dans les 100 pixels latéraux et, par tiers, à partir de la ligne 760. Les abords du départ et de l’arrivée (55 et 45 px) et les conflits avec l’interface sont exclus. Un tronçon commun compte pour chaque voie. Les bandes peuvent se recouper. Ces repères viennent de [l’annotation de la 29](images/citadelle/fracture-29-emprise.png). Ils servent à repérer une bande à explorer, sans imposer de quota.
- `a_verifier_pres_interface` signale les voies et les socles proches des commandes de zoom ou des limites jouables en tenant compte de la largeur de piste et de la cible tactile. Regarder aussi les tours construites et les créatures en mouvement.

Sur une composition nouvelle, essayer de prolonger une ou plusieurs voies dans les espaces délaissés. Contrôler la silhouette des terrains, le maintien des socles, la largeur entière des pistes et les traversées. Si le parcours change, comparer séparément longueurs, tronçons sans couverture, couverture par emplacement et résultats en combat. Deux routes de longueur égale peuvent offrir des temps de tir différents.

### Retouche visuelle d’une carte existante

Avant les modifications, par exemple pour la 27, lancer cette étude. Conserver le chemin de sortie affiché pour la suite.

```sh
n=27
etude=res://.agents/skills/luma-map-art/scripts/etude.gd
mkdir -p build
d=$(mktemp -d "$PWD/build/art-$n-XXXXXX")
printf '%s\n' "$d"
godot --path . --audio-driver Dummy --minimized --script "$etude" -- "$n" \
  "captures=$d/avant" "rapport=$d/avant.json"
```

[etude.gd](../scripts/etude.gd) étend [Cartographie](../../../../tests/cartographie.gd) et reprend ses vérifications, sa session sans sauvegarde et son combat simulé avec une Luciole. Il produit sept vues par niveau. Ouvrir les fichiers correspondant aux contrôles suivants.

| Vue | Ce qu’il faut regarder |
| --- | --- |
| `27-relief.png` | Le sol après masquage des éléments indépendants. Les ombres, détails et découpes déjà précalculés restent visibles. Les rivières dynamiques sont conservées. |
| `27-plateau.png` | Rythme des volumes, circulations, accès, place des socles, sans interface. |
| `27-ouest.png`, `27-centre.png`, `27-est.png` | Raccords, arêtes, sens des ombres, contacts avec les socles à 2,5×. |
| `preparation/27.png`, `combat/27.png` | Lecture dans le jeu, portails, tours, ennemis et marques de direction. |

L’option `relief=oui` active les modules disponibles en mémoire pour une étude distincte. Sans option, l’étude respecte la scène. `mode=terrain` de Cartographie seul conserve la piste. Le script du skill la masque aussi quand elle est dessinée sous le terrain par `Collines`.

### Adapter la composition

Garder les identifiants, les ordres et les courbes sous le contrôle de la scène. Si la géométrie existante limite une falaise, raccourcir le flanc, prolonger son sommet ou déplacer la masse vers un espace plus large. Ne modifier le gameplay que si la demande le prévoit.

- Pour une rivière ou une faille, suivre `Chemin.cours` et les traversées calculées. Examiner la carte cible avec les modules actifs. Pour étudier uniquement le calcul des traversées, voir [Pétales](../../../../scenes/petales.tscn) et [Pont](../../../../scenes/pont.tscn). Vérifier la jonction des berges, la portée du tablier et les débouchés au zoom.
- Pour les reliefs précalculés, consulter [Reliefs](../../../../atelier_luma/terrains/reliefs.gd) et, si disponible, le module correspondant au profil dans `atelier_luma/terrains/biomes/`. Une `crete` est une ligne ouverte de gauche à droite avec une hauteur par point. Elle ne représente pas à elle seule tous les volumes d’un relief. Si le dessin demande des flancs inclinés, des retours ou des occultations, conserver ces intentions dans la méthode de rendu choisie.
- Garder le dessin éditable séparé du PNG de jeu. `atelier_luma/terrains/recompiler.sh essai griffes` produit uniquement un calque de travail pour la 27. Sans composition locale, cet essai utilise le sol du biome. Il ne modifie pas la scène et l’étude ne le charge pas automatiquement. Pour une intégration demandée, suivre la procédure de précalcul de l’architecture, puis vérifier les signatures du terrain et de la piste.

### Contrôle après modification

Pour une retouche visuelle, reprendre les mêmes variables et la même sélection. Chaque nouvelle itération utilise des noms de sortie distincts. Pour une nouvelle carte, contrôler la géométrie créée avec Cartographie sans comparer à une carte inexistante.

```sh
godot --path . --audio-driver Dummy --minimized --script "$etude" -- "$n" \
  "captures=$d/apres" "comparer=$d/avant.json" "rapport=$d/apres.json"
godot --headless --path . --script res://tests/terrains.gd
godot --headless --path . --script res://tests/escales.gd
```

Une modification partagée demande aussi la vérification des autres cartes concernées. Pour le rapport complet, exécuter `tests/cartographie.gd` sans numéro. En cas de changement voulu du parcours ou des placements, appliquer les contrôles complémentaires de [AGENTS.md](../../../../AGENTS.md). Une mesure technique seule ne permet pas de conclure sur l’aspect en jeu.
