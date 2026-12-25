# Architecture et tests

[Les points d’entrée et tests ciblés](ARCHITECTURE.md#points-dentrée-et-tests-ciblés) associent chaque fonctionnalité à ses fichiers et scénarios. Après l’import Godot, lancer par exemple `tests/verifier.sh reprise checkpoint`. `tests/isolation.sh` vérifie le domaine et l’application dans un projet vierge.

# Histoire et dialogues

- Toute nouvelle séquence narrative (dialogue, transmission radio, cinématique ou étape dirigée par l’histoire) doit respecter le réglage `GameSession.skip_story`, accessible dans les paramètres sous « Skip story ».
- Vérifier ce réglage avant d’ouvrir une séquence. S’il est actif, avancer directement à la suite jouable, appliquer les conséquences de progression prévues et éviter les attentes, sons narratifs ou actions obligatoires de la séquence ignorée.
- Les boutons Ville et Skins restent verrouillés tant que le prologue n’est pas terminé (première victoire sur la carte 1), y compris lorsque « Skip story » est actif et dans le menu de défaite, puis s’ouvrent automatiquement dès la première victoire. Utiliser `GameSession.services_unlocked` pour ce contrôle.
- Vérifier le déroulement avec le réglage activé et désactivé, y compris après un changement de carte, un chargement de sauvegarde et une nouvelle partie.

# Cartes de LUMA

- Pour une nouvelle carte ou un nouveau tracé, donner la priorité aux routes et aux placements de tours sur toute la surface jouable. [Mesurer les marges](.agents/skills/luma-map-art/references/godot.md#mesurer-la-place-des-routes) sur les côtés et en bas avec l’interface visible. Adapter le relief et les accessoires aux voies. Justifier les grandes bandes laissées libres par un besoin de jeu ou de lisibilité.
- Pour créer, retoucher ou évaluer l’aspect d’une carte, utiliser le skill du dépôt [`luma-map-art`](.agents/skills/luma-map-art/SKILL.md) et ouvrir ses références visuelles. En cas de demande purement technique ou d’équilibrage, conserver la direction artistique existante.
- Composer directement les scènes Godot de la campagne. Les exemples et commandes sont dans [Une carte](ARCHITECTURE.md#une-carte). Les numéros de l’atlas viennent de `scenes/campagne.tscn`.
- Pour établir l’état initial, capturer la scène locale sans forcer le relief. Pour prévisualiser les modules de terrain, passer `relief=oui` à `tests/cartographie.gd`. Pour déployer un nouveau décor sur une carte, régler `Chemin.relief_actif` dans sa scène locale.
- Pour une retouche visuelle, conserver les courbes et leurs poignées, les vagues d’ouverture, la projection, les transformations du plateau, l’ordre et la position des socles. Enregistrer un rapport de `tests/cartographie.gd` avant la retouche puis le comparer après. Pour un rééquilibrage, mesurer les écarts de longueur et de couverture voulus.
- Les `Curve2D` de `Chemin` et de ses voies pilotent le jeu et le rendu. Séparer le fond, les cours d’eau ou failles, les terrasses et les accessoires. Laisser les traversées générer leurs ponts. Pour déplacer un socle, conserver son identifiant et ceux des portails. Vérifier les sauvegardes quand la géométrie change.
- Contrôler les conflits avec `tests/cartographie.gd`, lancer `tests/terrains.gd` et `tests/escales.gd`, puis examiner les captures des cartes concernées en préparation et en combat. Vérifier aussi `tests/portail.gd`, `tests/reprise.gd` et `tests/biomes.gd` après un changement de parcours ou de placement.
