# Travailler dans LUMA

Les commandes partent du dossier contenant `project.godot`. Sur une copie neuve, importer les ressources avec Godot 4.7 avant d’exécuter les scripts. Les captures demandent un affichage graphique. Une simple discussion ou une évaluation d’images fournies ne demande aucune écriture dans le projet.

## Maquette ou reproduction

Isoler chaque étude dans son propre dossier sous `atelier_luma/`. Réserver l’image fournie à la comparaison. La scène doit se reconstruire indépendamment du modèle. Conserver les vraies pièces du jeu quand elles correspondent au modèle. Distinguer une piste de maquette fixe d’une piste jouable calculée depuis les courbes.

Consulter les labos de la fiche du biome s’ils existent. Avant de reprendre un outil de [dessin partagé](../../../../atelier_luma/commun/pinceaux.cjs), repérer les couleurs, les profils de paroi et les ombres qu’il impose. Adapter la matière localement. Après une modification partagée, recalculer et contrôler les études utilisatrices avec leurs guides et leurs scripts de vérification.

### Corriger une corniche en dents de scie

Sur une pointe presque horizontale, empiler des silhouettes décalées vers le bas peut faire apparaître un cran par copie. Dessiner le revers en une seule forme, puis le dessus. Pour une lèvre qui s’effile, rapprocher le revers de la crête jusqu’à leur pointe commune. Garder l’épaisseur ailleurs. Une cassure franche peut au contraire montrer toute la tranche.

Avec une `Curve2D`, échantillonner le bord projeté. Pour chaque point `p`, calculer le pied par `p + Vector2.DOWN * epaisseur * poids`. Faire varier le poids de 0 à 1 le long du raccord. Relier les deux lignes dans un `Polygon2D` en parcourant le pied en sens inverse, sans doubler la pointe. À fort zoom, vérifier le contour sur le vide puis le raccord avec la surface. Le [cas des Bambous](biome-couchant.md#retouches-vérifiées-dans-le-labo-du-couchant) applique ce principe aux points de contrôle de courbes précalculées.

### Localiser les écarts

Pour une reproduction au même cadrage, comparer deux vues opaques de même taille, sans barre d’outils, avec les mêmes calques et à phase d’animation fixe. Dans un labo animé, figer le mouvement et appeler `placer(0.)` si la scène le propose. Pour comparer le modèle au dessin, prendre la capture de la scène autonome. Le volet partagé mélange les deux images.

Le [diagnostic Godot](../scripts/ecarts.gd) peut s’appliquer aux deux vues conservées dans la fiche. Choisir un fichier de sortie libre.

```sh
skill=.agents/skills/luma-map-art
images="$skill/references/images/couchant"
mkdir -p build/luma-map-art
godot --headless --path . --script "res://$skill/scripts/ecarts.gd" -- \
  "$images/bambous.png" "$images/bambous-labo.png" build/luma-map-art/ecarts-bambous.png
```

Le noir indique des pixels identiques. Les écarts absolus sont amplifiés × 2,7 dans le PNG. Deux contours proches invitent à vérifier la position ou la largeur. Une plage uniforme suggère une différence de teinte ou d’éclairage. Revenir aux deux vues pour savoir dans quel sens corriger. Une moyenne RVB faible peut masquer un défaut local, comme un pied de plante suspendu. Juger le raccord à l’œil.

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
- `a_verifier_pres_interface` signale les voies et les socles proches des limites jouables en tenant compte de la largeur de piste et de la cible tactile. Le zoom au geste ou au clavier laisse les côtés libres. Regarder aussi les tours construites et les créatures en mouvement.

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

### Relier un motif à la géométrie du jeu

Avant de transposer une planche, vérifier ce que dessine [Chemin](../../../../scripts/presentation/map/chemin.gd). Avec un profil, les lits et leurs ponts sont générés quand `relief_dynamique()` est vrai, donc avec `relief_actif` et sans `relief_precalcule`. Si `illustration_active` est vrai, examiner aussi la texture de piste ou son intégration au précalcul. Modifier la palette du profil ne recolore pas cette texture.

- **Pont.** [Pont.trouver](../../../../scripts/presentation/map/terrain/pont.gd) déduit de chaque croisement la pose projetée, la demi-longueur et la demi-largeur. Pour obtenir les quatre coins du tablier dans le repère de Chemin, appliquer `pont.pose * Vector2(x, y)` en combinant les deux signes de `pont.demi_longueur` sur X et de `pont.demi_largeur` sur Y. Comparer les ordonnées des milieux des deux bords longs pour identifier le côté proche sur une traversée de face. Pour descendre une pile à la verticale de l’image, ajouter la hauteur après projection. Le [tablier de remplacement](../../../../scripts/presentation/map/terrain/cours.gd) est une texture étirée sur le rectangle de la traversée. Une arche profonde, une chaîne pendante ou un masque de rive qui en sort demandent un dessin complémentaire calé sur les mêmes appuis. Vérifier les deux diagonales sur une traversée oblique.
- **Chute et décor mobile.** [Berge](../../../../scripts/presentation/map/terrain/berge.gd) centre la chute d’eau ou de lave à la fraction `lit.chute` de la longueur du lit. Sa hauteur dépend de la largeur. Pour un haut rideau, placer séparément la lèvre et l’impact. Un groupe directement sous `Decor` peut suivre le centre de la chute avec [ancrage.gd](../../../../scripts/presentation/map/terrain/ancrage.gd), le même `lit` et une `fraction` négative si la chute existe. En mode dynamique, son décalage suit la tangente puis la normale. Hors de ce mode, l’ancrage au lit conserve sa position fixe. Pour un autre groupe lié à un socle, choisir son identifiant seul et placer le pivot au contact du sol.

### Contrôle après modification

Pour une retouche visuelle, reprendre les mêmes variables et la même sélection. Chaque nouvelle itération utilise des noms de sortie distincts. Pour une nouvelle carte, contrôler la géométrie créée avec Cartographie sans comparer à une carte inexistante.

```sh
godot --path . --audio-driver Dummy --minimized --script "$etude" -- "$n" \
  "captures=$d/apres" "comparer=$d/avant.json" "rapport=$d/apres.json"
godot --headless --path . --script res://tests/terrains.gd
godot --headless --path . --script res://tests/escales.gd
```

Une modification partagée demande aussi la vérification des autres cartes concernées. Pour le rapport complet, exécuter `tests/cartographie.gd` sans numéro. En cas de changement voulu du parcours ou des placements, appliquer les contrôles complémentaires de [AGENTS.md](../../../../AGENTS.md). Une mesure technique seule ne permet pas de conclure sur l’aspect en jeu.
