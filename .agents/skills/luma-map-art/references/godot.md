# Du modèle à une carte jouable

Travailler depuis la racine contenant `project.godot`. Après une copie neuve ou une recompilation de textures, lancer `godot --headless --path . --import`. Les captures demandent un affichage. Les exemples ci-dessous utilisent la [carte validée](perseides.md), son [niveau](../../../../scenes/niveau_01_bis.tscn) et sa [scène de carte](../../../../scenes/perseides.tscn).

## Établir le dessin et les données

Garder un original opaque de comparaison hors des textures chargées par le jeu. Pour une création libre, construire un croquis jouable avec les voies et les socles, puis en faire une illustration de référence. Fixer la largeur et la hauteur natives, l’origine en haut à gauche et le sens des axes. Préparer les données suivantes à partir du pack ou du dessin.

| Donnée | Usage |
| --- | --- |
| Image de référence | Comparer le niveau sans interface, à cadrage et phase d’animation identiques. |
| Calques RGBA et manifeste | Relever pour chaque élément le coin haut gauche, les dimensions, le pivot, le groupe, l’ordre de dessin et la visibilité. |
| Terrain nu et masques | Reconstruire les surfaces cachées, isoler les reflets, les rives et le premier plan. |
| Un axe ordonné par voie | Relever les points du portail à la serre avec des échantillons rapprochés dans les courbes. Déclarer les portails et les vagues d’ouverture. |
| Centres de construction | Associer chaque centre de croix à un socle réel et à son identifiant. Distinguer le pivot du socle du centre de son image avec ombre. |

Avec une image aplatie, reconstituer le terrain derrière tout élément qui disparaît et isoler les pièces manipulables. Masquer puis réafficher la piste, les croix et les accès pour repérer les silhouettes résiduelles. Les mesures d’un pack sont utiles même si sa scène de démonstration ne contient aucune logique de jeu.

## Caler la projection et le trajet

Partir d’une scène héritée de [carte.tscn](../../../../scenes/carte.tscn) et d’un [niveau jouable](../../../../scenes/niveau.tscn). Pour une refonte, définir une géométrie neuve avec des points d’appui et des échelles adaptés à l’illustration.

- **Cadre.** `MapView.cadrage_integral = true` conserve le panorama au zoom initial et limite le recul à cette vue. Le repère logique de [TerrainCamera](../../../../scripts/presentation/map/terrain_camera.gd) mesure 1 920 × 1 080. Pour une source qui couvre exactement ce cadre, convertir chaque point par `p * Vector2(1920.0 / W, 1080.0 / H)`. Si le rapport de forme diffère sensiblement, choisir une échelle uniforme et prolonger le décor. Appliquer le même décalage aux points, aux pivots et aux masques.
- **Parents.** Pour un point d’écran dans le canevas de la vue initiale, utiliser `chemin.to_local(p)` pour la courbe et `socles.to_local(p)` pour les socles. Convertir les poignées relatives avec la seule partie linéaire de la transformation. Sur la 1 bis, la carte est à 0,6 et `Decor` et `Chemin` à 1/0,6. Leurs échelles se compensent. Le parent `Socles` reste à 1, donc ses positions locales sont les coordonnées logiques divisées par 0,6.
- **Angle et combat.** Ajuster `Chemin.projection_y` aux distances longitudinales et aux ellipses de portée. Les points sont déjà projetés dans le dessin. Les aplatir une deuxième fois décalerait les créatures. Calibrer `echelle_tours` sur une vraie tour et un groupe de créatures. Les valeurs 0,68 et 1,15 sont propres aux Perséides.

### Passer des relevés aux courbes de Bézier

Si le modèle contient déjà des courbes fidèles, utiliser leurs poignées. Pour des relevés bruts, [tracer.cjs](../scripts/tracer.cjs) lit un JSON avec `dimensions_px`, `path_px` et, en option, `pads_px`. Chaque valeur de point est une paire `[x,y]`. Fournir un fichier par voie. La sortie JSON va sur la sortie standard et laisse la scène intacte. Pour les exemples de la 1 bis, définir `pack` comme le chemin du dossier externe `LUMA_1D`.

```sh
skill=.agents/skills/luma-map-art
travail=$(mktemp -d)
source="$pack/01-reference/1D-La-Pluie-des-Perseides.json"
node "$skill/scripts/tracer.cjs" "$source" > "$travail/trace.json"
```

Le calcul ajuste les longueurs des poignées le long de tangentes partagées. Il reprojette les échantillons puis subdivise près du plus grand écart. L’argument facultatif après le fichier fixe des indices intérieurs à conserver, en ordre croissant à partir de zéro, sans les deux extrémités. Choisir les passages contraints et les changements de direction du nouveau dessin.

La sortie `points` suit l’ordre Godot de `Curve2D._data`, avec une poignée entrante relative, une poignée sortante relative et une position par point. `point_count` donne le nombre de points. Les positions et `socles_ecran` utilisent le cadre logique plein écran décrit ci-dessus. Adapter les transformations si le parent diffère. Pour une source d’un autre format, convertir d’abord les données dans le cadre logique choisi. Vérifier visuellement les interpolations entre relevés, en particulier les épingles. `ecart_max_px` mesure l’erreur aux relevés dans le repère fourni.

Pour reproduire exactement la courbe validée, utiliser les appuis de cette seule illustration.

```sh
node "$skill/scripts/tracer.cjs" "$source" \
  11,41,58,76,100,133,164,197,217,240,264,281,307,327,353,377,393,406,426,432,442 \
  > "$travail/trace-1-bis.json"
```

Les 448 relevés donnent 31 points avec un écart maximal de 0,135 px aux relevés, avant arrondi dans la scène. L’axe va de (1480, 651) à (182, 637). Placer `Chemin.curve` et les éventuelles `Chemin.voies` avant de caler la texture de piste.

## Assembler le décor

Le [compilateur des Perséides](../../../../atelier_luma/terrains/perseides/calculer.cjs) connaît les 67 sprites et les 8 supports du pack 1D. Pour une nouvelle composition, adapter les groupes et les rectangles au manifeste local. Conserver les sources modifiables et les textures nécessaires au jeu séparément. Pour vérifier la compilation du seul pack 1D, rendre `pngjs` 7 accessible à Node.js et choisir un dossier temporaire.

```sh
node atelier_luma/terrains/perseides/calculer.cjs "$pack" "$travail/textures"
```

1. **Calques fixes.** Composer le ciel, l’horizon, le plateau, les rives et l’eau. Résoudre les contacts translucides à la définition native. Vérifier la règle d’arrondi de l’export. Le pack 1D arrondit une seule fois à l’écriture. Les [packs 1G à 1I](../../../../atelier_luma/terrains/perseides/nacre.cjs) arrondissent après chaque superposition. Sur les Perséides, le calque de correction 26 passe après les bassins et avant la lune et les météores. Le garder tout au-dessus modifiait leur couleur. Le pixel de raccord autour des silhouettes évite les coutures au filtrage. Refaire les contacts locaux si un objet bouge.
2. **Piste.** Pour un ruban illustré séparé, placer `illustration` dans `cadre_illustration` et régler localement `relief_actif = false` comme sur la 1 bis. Dans Godot, relever `chemin.Empreinte.signature(chemin.courbes(), chemin.largeur / absf(chemin.scale.x), chemin.projection_y)` après vérification de l’alignement. Reporter dans `signature_illustration` et vérifier `illustration_active`. Si le dessin diverge d’une courbe modifiée, corriger la piste avant de signer. [Chemin](../../../../scripts/presentation/map/chemin.gd) sait régénérer le tracé. Pour des traversées dynamiques, utiliser `Chemin.cours`, `relief_actif = true` et un `relief_precalcule` vide. Laisser les croisements placer les ponts.
3. **Objets interactifs.** Instancier [socle.tscn](../../../../scenes/socle.tscn) par emplacement. Dans `Support/Croix`, la croix disparaît à l’aperçu ou à l’achat, le support et son ombre restent. Vérifier la réapparition à la vente. Placer les pivots de `Acces/Entree` et `Acces/Sortie` au niveau du seuil. Si la serre a sa propre perspective et son éclairage peint, `serre_fixe` évite le remplacement de sa texture et le double halo.
4. **Animation.** Suivre les signaux `partie_liee` et `animate` de [MapView](../../../../scripts/presentation/map/map_view.gd). Le [script des lacs](../../../../scripts/presentation/map/perseides.gd) remet le temps à zéro en préparation et le fige à la pause. Le [shader](../../../../scripts/presentation/map/perseides.gdshader) vérifie le masque alpha au départ et au-delà du déplacement pour laisser les rives fixes. Employer un matériau local à chaque scène.
5. **Hors cadre.** Prolonger les plans, les ombres et les formes coupées au-delà de l’original. Donner au masque la même extension et le même pivot qu’au terrain. Les [bords des Perséides](../../../../atelier_luma/terrains/perseides/bords.cjs) ajoutent 320 px par côté et 160 px en haut et en bas. Le décalage de l’image vaut donc (−320, −160) en pixels source. Vérifier que les portails, les rochers ou les astres ne se répètent pas.

**Croisements à deux hauteurs.** Les [Orbites](../../../../scenes/orbites.tscn) et le [Détroit](../../../../scenes/detroit.tscn) ont deux voies indépendantes. Raccorder chaque portail à la serre sans fusionner les courbes aux intersections. Dans ces deux illustrations, trois sprites de tablier reprennent la découpe alpha de la voie B. Leurs couleurs sont déjà résolues sur la piste. Conserver `process/fix_alpha_border=false` sur ces sprites pour éviter une recoloration des bords. Régler `voie_inferieure` selon l’ordre réel des portails. La voie A passe dessous dans les deux cas, en deuxième position sur la 3 bis et en première sur la 4 bis. Les tabliers de `Chemin/Ponts` se masquent quand la signature change. Vérifier le franchissement avec les deux flux présents.

### Synchroniser le tremblement et l’onde sur la 5 bis

Le [sacre](../../../../scripts/presentation/map/couronne.gd) dure 11,7 s. Le repère `EXPLOSION` des [particules](../../../../scripts/presentation/vfx/couronne.gd) vaut 2,52 sur la chronologie interne, soit 5,04 s à l’écran. Il commande à la fois l’arrêt du tremblement, la gerbe et le départ de l’onde. Appliquer le même décalage en pixels du dessin aux éclats et au [shader du plateau](../../../../scripts/presentation/map/couronne_onde.gdshader). L’interface reste fixe et la pause fige les effets.

Vérifier le raccord dans l’aperçu puis en fin de vague 14 avec des tours. Le [test graphique](../../../../tests/couronne.gd) lancé avec le dossier du pack 1J-F suit deux croix de socles pour contrôler la poussée, le reflux et le retour au repos. Il compare aussi les deux états fixes aux images sources.

## Mesurer la place des routes

Examiner les voies et les placements avec le vrai bandeau du haut et la barre d’achat. L’[outil d’étude](../scripts/etude.gd) accepte directement la scène du niveau, un **nouveau dossier** et facultativement la largeur et la hauteur natives du modèle. La [commande des Perséides](../SKILL.md#voir-le-résultat-de-référence) fonctionne hors atlas. Remplacer le chemin et les dimensions pour un autre niveau. Le script désactive la sauvegarde, le son et les séquences narratives dans son instance.

- `mesures.json` contient le résultat de [Cartographie](../../../../tests/cartographie.gd). Examiner les longueurs en unités du jeu, les sections hors portée et la couverture par socle. Sur la 1 bis, la voie mesure 5 195,71 unités pour 2 230,9 px dans l’illustration. Ces deux grandeurs servent à des contrôles différents.
- `NN-emprise.json` fournit `marges_axe_px`, `trajets_dans_les_bandes_px` et `a_verifier_pres_interface`. [Emprise](../../../../atelier_luma/commun/emprise.gd) projette les axes et écarte les abords immédiats des accès du calcul des bandes. Pour une création libre, explorer les marges qui permettraient un tir supplémentaire ou un choix d’implantation. Justifier les espaces conservés. Sur la 1 bis, 209 px à gauche, 220 à droite et 155 en bas laissent lire les deux portes et les bassins du premier plan.
- `NN-plateau.png`, `NN-relief.png` et les zooms `ouest`, `centre` et `est` permettent d’inspecter les raccords. `preparation/NN.png` et `combat/NN.png` montrent l’interface et la première vague après neuf secondes. Entre deux groupes, la capture attend la créature suivante pendant trois secondes au maximum. L’essai automatique place une Luciole au premier socle. Adapter le scénario de test si une nouvelle règle de départ l’empêche.

Pour une carte déjà inscrite dans [campagne.tscn](../../../../scenes/campagne.tscn), on peut aussi fournir le numéro à `etude.gd` avec `captures=…` et `rapport=…`. La sélection `1` désigne le Jardin. Pour voir la 1 bis, fournir son chemin. L’[inventaire des profils](../scripts/biome.gd) accepte `-- tous` et renvoie la direction commune. Prendre l’état initial sans forcer le relief. Utiliser `comparer=…` pour une retouche à géométrie constante. Pour une nouvelle géométrie, évaluer les écarts voulus et la jouabilité.

## Localiser les écarts

Comparer deux vues opaques de mêmes dimensions, sans interface et au repos. `NN-natif.png` provient du niveau complet affiché dans un `SubViewport` avec le repère logique de 1 920 × 1 080. Contrôler le fichier issu du moteur, indépendamment de la composition hors ligne.

```sh
original="$pack/01-reference/1D-La-Pluie-des-Perseides.png"
godot --headless --path . --script res://.agents/skills/luma-map-art/scripts/ecarts.gd -- \
  "$original" "$d/perseides/01-natif.png" "$d/ecarts.png"
godot --path . --minimized --audio-driver Dummy --script res://tests/perseides.gd -- "$original"
```

[Écarts](../scripts/ecarts.gd) compte les pixels différents, mesure le maximum et la moyenne par canal, puis amplifie les écarts × 2,7 dans le PNG de diagnostic. Un double contour indique souvent un pivot ou une échelle à reprendre. Une plage uniforme suggère une teinte ou un ordre de calques. Un liseré fin peut venir de l’alpha, des arrondis ou d’un raccord. Réserver la mention « identique pixel par pixel » à un décompte nul. Le second test vérifie strictement la 1 bis. Pour une composition originale, juger la qualité visuelle à taille de jeu et en miniature.

## Valider en partie

Lancer `tests/verifier.sh perseides` pour vérifier le modèle. Adapter [ce scénario](../../../../tests/perseides.gd) à la carte créée. Tester les deux seuils, le clic et le toucher après zoom, l’aperçu de portée, la construction, les tirs, la pause, la reprise et une partie complète. Vérifier aussi les écrans larges et hauts, notamment 2 500 × 1 080 et 1 920 × 1 200 en conditions de jeu. Le rendu natif de comparaison ne simule pas leurs marges.

Pour un essai indépendant, suivre [niveau_bis.gd](../../../../scripts/niveau_bis.gd) pour isoler sauvegarde et statistiques. Les [essais des cartes 2 à 4 bis](../../../../tests/cartes_bis.gd) contrôlent aussi les sauvegardes simultanées et les voies multiples. Pour une carte de campagne, suivre [Une carte](../../../../ARCHITECTURE.md#une-carte) pour le raccordement. Exécuter les contrôles du [dépôt](../../../../AGENTS.md#cartes-de-luma), dont `terrains`, `escales` et, si la géométrie change, `portail`, `reprise` et `biomes`. Examiner chaque échec séparément.
