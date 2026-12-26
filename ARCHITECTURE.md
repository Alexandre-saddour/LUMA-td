# Développer LUMA

[Le niveau du jardin](scenes/niveau_01.tscn) réunit deux éléments indépendants. La **carte** fournit le chemin, les socles, leur occupation initiale, le décor et le thème. La **définition du niveau** fournit les règles, les vagues et le catalogue des tours. Plusieurs niveaux peuvent partager une carte ou réutiliser les mêmes espèces.

[**Équilibrage du 24 décembre**](EQUILIBRAGE_2026-12-24.md) · [Rapport interactif des dix profils](EQUILIBRAGE_2026-12-24.html) · [Tier list des tours et modules](EQUILIBRAGE_2026-12-24.html#tiers)

Le [rapport antérieur](EQUILIBRAGE.html) et ses [tableaux](EQUILIBRAGE.md) précèdent la refonte des chemins et l’allongement des vagues.

## Points d’entrée et tests ciblés

Après `godot --headless --import`, passer les noms de la dernière colonne à [tests/verifier.sh](tests/verifier.sh). Par exemple, `tests/verifier.sh reprise checkpoint` vérifie la reprise et le retour au début d’une carte. Le script s’arrête aussi sur une erreur de script Godot avec code de sortie nul.

| Changement | Lire en premier | Scénarios |
| --- | --- | --- |
| Sauvegarde en cours de vague | [RunSnapshot](scripts/infrastructure/run_snapshot.gd), puis `capture_state` et `restore_state` de l’objet concerné | `reprise checkpoint specialisations_combat` |
| Effectifs, formations, PV et plafond des recettes | [BiomeRoster](scripts/domain/definitions/biome_roster.gd), [mesures par carte](tests/support/calendrier.gd), [pilote](tests/support/joueur.gd) | `pression boutique` puis [campagnes complètes](tests/simuler.sh) |
| Campagne, prologue, nouvelle partie | [CampaignProgress](scripts/application/campaign_progress.gd), [PlayerProfile](scripts/application/player_profile.gd) | `skip_story campagne admin succes` |
| Commandes de ville et achats | [CityActions](scripts/application/city_actions.gd), [Research](scripts/domain/research.gd) | `ville technologies modules usine` |
| Vie de la ville | [Ambiance](ville/archipel/vie/ambiance.gd), [habitants](ville/archipel/vie/habitants.gd), [mécanismes](ville/archipel/vie/mecanismes.gd) | `vie_ville dessins_ville ressources_ville ville navettes calques zoom_ville reconstruction skins_ville transitions` |
| Reconstruction des lieux | [Ville](ville/ville.gd), [carte](ville/archipel/carte.gd), [animation](ville/archipel/reconstruction.gd), [son](scripts/presentation/audio.gd) | `reconstruction audio ville zoom_ville skins_ville campagne skip_story` |
| Permissions et navigation | [SessionFlow](scripts/application/session_flow.gd), [MenuNavigation](scripts/presentation/menu_navigation.gd) | `architecture partie transitions` |
| Cadence d’affichage, pause et préférences | [DisplayCadence](scripts/presentation/display_cadence.gd), [Niveau](scripts/niveau.gd), [MapView](scripts/presentation/map/map_view.gd), [Preferences](scripts/infrastructure/preferences.gd) | `cadence pause partie transitions ecrans_larges skip_story reprise` |
| Clavier, tactile, atlas | [LevelControls](scripts/presentation/level_controls.gd), [MenuControls](scripts/presentation/hud/menu_controls.gd), [MapAtlas](scripts/presentation/hud/map_atlas.gd), [aperçus](scripts/presentation/hud/preview_cache.gd) | `partie pilotes atlas apercus defilement zoom` |
| Sélection et portée | [Panneau de tour](scripts/presentation/hud/tower_panel.gd), [jauges](scripts/presentation/hud/tower_status.gd), [portée](scripts/presentation/map/portee.gd), [pointillés](scripts/presentation/map/anneau_portee.gd) | `indications ciblage pause zoom ecrans_larges` |
| Centre et bâtiments | [ResearchTree](scripts/presentation/hud/research_tree.gd), [laboratoire](scripts/presentation/hud/laboratory_panel.gd), [atelier](scripts/presentation/hud/workshop_panel.gd), [usine](scripts/presentation/hud/factory_list.gd), [sons](scripts/presentation/audio.gd) | `recherche modules usine audio ecrans_larges` |
| Constellations | [Collection de skins](scripts/domain/skin_collection.gd), [recherche](scripts/domain/research.gd), [porteurs et liaisons](scripts/domain/constellations.gd), [pistes](scripts/domain/ground_path.gd) | `constellations modules modules_combat labo_modules succes boutique galerie reprise checkpoint` |
| Boutique et portraits | [SkinShop](scripts/presentation/hud/skin_shop.gd), [galerie](scripts/presentation/hud/shop_gallery.gd), [illustrations](scripts/presentation/hud/shop_art.gd), [portraits des pilotes](scripts/presentation/hud/pilot_pictures.gd) | `boutique galerie vignettes skins_ville usine` |
| Sons de la ville, de la boutique et des menus | [Lecture](scripts/presentation/audio.gd), [commandes et échantillons](scripts/presentation/menu_audio.gd), [ville](ville/ville.gd), [boutique](scripts/presentation/hud/skin_shop.gd) | `audio boutique galerie ville reconstruction transitions succes_ui` |
| Sons du combat et des bilans | [Tirs et impacts](scripts/presentation/combat_audio.gd), [musique et alertes](scripts/presentation/audio.gd), [étoiles](scripts/presentation/hud/menus.gd), [échantillons](assets/audio/combat) | `sons_combat audio partie pose_tours tour_cassee skip_story` |
| Déblocage et relecture des succès | [Catalogue](scripts/domain/definitions/achievement_catalog.gd), [bandeau](scripts/presentation/hud/achievement_toast.gd), [cérémonies](scripts/presentation/vfx/succes/ceremony.gd), [collection](scripts/presentation/hud/achievements_panel.gd) | `succes succes_ui` |
| Pose des tours | [Acteur](scripts/presentation/actors/tour.gd), [planches](scripts/presentation/style/tower_rigs.gd), [assemblage](scripts/presentation/vfx/pose/montage.gd), [démarrages](scripts/presentation/vfx/pose/demarrage.gd) | `planches pose_tours visee tour_cassee minuit zoom recif comete givre reprise` |
| Tir, impact, effets différés | [attaques](scripts/domain/attacks), [ModuleImpact](scripts/domain/module_impact.gd), [effets dans le temps](scripts/domain/module_effects.gd), [modules en combat](scripts/presentation/vfx/module_fx.gd), [lots de particules](scripts/presentation/vfx/batch.gd) | `modules_combat synergies effets_modules lots_effets specialisations_combat labo_attaques labo_modules` |

Pour contrôler le rendu réel, lancer `godot --fixed-fps 60 --script res://tests/support/captures_hud.gd -- build/hud` avec un affichage disponible. Le scénario crée cinq PNG en 1 920 × 1 080 avec un profil temporaire. Utiliser deux dossiers sur la même machine pour comparer avant et après avec `diff -qr build/avant build/apres`.

## Organisation

| Emplacement | Responsabilité |
| --- | --- |
| [scripts/domain](scripts/domain) | Règles des combats, géométrie au sol, transactions et progression. |
| [scripts/domain/definitions](scripts/domain/definitions) | Types des ressources, catalogues des recherches et des succès, données de campagne. |
| [scripts/application](scripts/application) | Commandes de jeu, navigation, profil du joueur et point de reprise. |
| [scripts/presentation](scripts/presentation) et [ville](ville) | Entrées, carte, acteurs, sons, textes, effets et menus. |
| [scripts/infrastructure](scripts/infrastructure) | Configuration locale, sérialisation des parties et lecture des anciennes sauvegardes. |
| [scripts/luma.gd](scripts/luma.gd) et [scripts/niveau.gd](scripts/niveau.gd) | Chargement des ressources, création des sessions et branchement de la scène. |

La présentation et la sauvegarde utilisent l’application, qui s’appuie sur le domaine. Le domaine et l’application peuvent fonctionner ensemble sans scène de jeu, fichiers de contenu, horloge système ou stockage. [Luma.new_session](scripts/luma.gd) fournit la campagne et l’horloge des succès. Les tests peuvent appeler directement `GameSession.new(data, clock)` avec des données en mémoire.

[GameSession](scripts/application/game_session.gd) reçoit les commandes du joueur et fait avancer la simulation par pas de 1/60 s. Chaque tentative a sa propre `Simulation`. Les définitions chargées sont partagées. Garde les compteurs, points de vie et temps de recharge dans les objets de la partie. [PlayerProfile](scripts/application/player_profile.gd) regroupe l’or, la ville, les collections, les succès, les records et les choix de ciblage qui suivent le joueur entre deux cartes.

### Changer l’interface ou le moteur

[SessionFlow](scripts/application/session_flow.gd) garde l’activité en cours et les retours possibles, y compris pour un joueur simulé. Une activité suspend la partie. [Luma](scripts/luma.gd) fournit [MenuNavigation](scripts/presentation/menu_navigation.gd) pour ajouter les paramètres, l’atlas, la confirmation de nouvelle partie et le choix de l’écran visible en arrière-plan. Un autre client peut fournir sa propre navigation. Les commandes publiques passent par `GameSession`.

- **Affichage** — Lire l’état de la partie et écouter [MatchEvents](scripts/domain/match_events.gd) et les signaux de la session. Par exemple, [le bandeau du HUD](scripts/presentation/hud/notices.gd) transforme `refused`, `model_selected` et `tower_placed` en messages temporaires. Une animation ne déclenche jamais les dégâts.
- **Carte** — Fournir un `BoardLayout` avec les points des voies, les socles et leurs identifiants. [MapView.layout](scripts/presentation/map/map_view.gd) fait cette conversion pour les scènes Godot. Conserver l’ordre et la précision des points pour relire les parties en cours.
- **Succès** — Le [dessin partagé](scripts/presentation/vfx/succes/medal.gd) associe chaque catégorie à son script d’animation. La collection affiche la pose finale. Pour changer les [silhouettes](scripts/presentation/vfx/succes/motifs.gd), régénérer la planche avec `godot --headless --path . --script res://atelier_luma/succes.gd`, puis relancer l’import Godot et `tests/verifier.sh succes_ui`. Les [accessoires](assets/succes/accessoires.svg) sont dessinés séparément pour pouvoir pivoter et se déployer.
- **Navigation** — Fournir les numéros disponibles à `configure_destinations`. L’interface appelle `request_level` puis, si nécessaire, `confirm_level`. La scène reçoit `level_requested`, vérifie `can_enter` et transmet le profil à la nouvelle session avec `inherit_from`. Pour une nouvelle partie, `inherit_from(previous, true)` conserve les réglages et démarre avec un profil neuf. Utiliser `services_unlocked` pour l’accès à la ville et aux skins, y compris avec `skip_story`.
- **Données et stockage** — Pour une autre source de contenu, construire [CampaignData](scripts/domain/definitions/campaign_data.gd) avec les identifiants des niveaux, les espèces, les règles de la ville et la tour Luciole. [Preferences](scripts/infrastructure/preferences.gd) et [RunSnapshot](scripts/infrastructure/run_snapshot.gd) assurent la compatibilité des sauvegardes Godot.

Un portage hors de Godot demande encore de traduire le GDScript et de remplacer les types et services du moteur, notamment `Resource`, les vecteurs, les tableaux compacts et les signaux. Le [scénario en mémoire](tests/architecture.gd) sert de référence pour vérifier le comportement du portage.

Depuis la racine, `tests/isolation.sh` crée un projet Godot temporaire avec le domaine, l’application et ce scénario uniquement. Il vérifie une partie complète, la progression, le changement de carte et la nouvelle partie. Pour lancer le même scénario dans le projet courant, utiliser `godot --headless --script res://tests/architecture.gd`.

## Ajouter du contenu dans l’éditeur

### Un niveau

1. Duplique [content/levels/jardin.tres](content/levels/jardin.tres) ou crée une ressource `LevelDefinition`. Donne-lui un **id** stable et unique, un numéro et un titre. Le champ `number` fixe la position dans l’atlas. Le champ `id` sert de clé de sauvegarde dans `user://citadelle.cfg`. Conserve-le quand tu déplaces un niveau. Le bois des lanternes, désormais en position 7, conserve par exemple `niveau_5`. Les douze nouvelles cartes ont des clés tirées de leur nom de scène, comme `niveau_huit`.
2. Règle la vie, le budget et la revente. Ordonne les références dans **Towers**. Les tours déjà posées sur la carte doivent y figurer.
3. Pour la campagne, choisis le **Roster** du biome. Pour écrire les vagues à la main, laisse **Roster** vide. Dans **Waves**, chaque `WaveDefinition` contient des groupes `SpawnGroup`. Choisis une ressource **Species**, la quantité, l’intervalle entre deux apparitions et le délai avant le groupe. L’intervalle suit aussi la dernière créature. **Power** multiplie les points de vie des espèces qui l’acceptent. **Reward** est le bonus d’or ajouté au butin de la vague en cas de réussite.
4. Crée une scène héritée de [scenes/campagne.tscn](scenes/campagne.tscn) pour la campagne ou de [scenes/niveau.tscn](scenes/niveau.tscn) pour un niveau indépendant. Ajoute une instance de carte puis affecte le nœud à **Carte** et la ressource à **Level** sur la racine. Enregistre et lance avec **F6**. [niveau_01.tscn](scenes/niveau_01.tscn) donne un exemple complet.
5. Dans **Destinations** de la scène de campagne, associe le numéro du niveau au chemin de sa scène. Ce registre est partagé entre les 30 niveaux. L’atlas donne accès au registre entier. Après une victoire, **Continuer** ouvre la carte suivante dans l’ordre des numéros. Le bouton disparaît sur la dernière carte. Après une défaite, **Réessayer** relance la carte et **Ma ville** ouvre la ville si les services sont débloqués.

Une modification d’une tour ou d’une espèce externe est visible dans tous les niveaux qui la référencent. Duplique aussi cette ressource si le changement doit rester local.

### Cartes et bestiaire

À la première ouverture, [MapAtlas](scripts/presentation/hud/map_atlas.gd) centre le niveau en cours dans une rangée horizontale triée par numéro, dans la limite des deux extrémités. Le décalage continu détermine le dessin, la partie cliquable de chaque carte et la position du curseur de la barre de défilement. Les flèches latérales avancent d’une carte. Après un glissement, le bestiaire conserve sa fiche tant que le centre de la carte sélectionnée reste visible.

Un clic sur une planète ou **Maj + ← →** cale la rangée sur le premier des cinq niveaux du biome. Les trois aperçus visibles dépendent de `VISIBLE_CARDS`, le regroupement et le compteur de `MAPS_PER_BIOME`. Les étoiles viennent des records enregistrés par identifiant de niveau. Le bestiaire lit la définition du niveau. La session valide les droits de visite.

[La scène de niveau](scripts/niveau.gd) demande les images visibles, puis prépare au plus une voisine par image après la transition, quand la rangée est immobile. Les pages éloignées sont libérées. À la fermeture, l’atlas conserve les images visibles et la sélection.

La confirmation d’une visite autorisée lance le chargement de la seule scène jouable choisie. Quand la carte sélectionnée dans l’atlas change de biome, le niveau prépare ensuite la boucle musicale et la fanfare de victoire. Une annulation libère les références déjà acquises. À la validation, la scène suivante conserve les pistes préparées jusqu’à la prise en charge par [le lecteur audio](scripts/presentation/audio.gd), qui charge les pistes manquantes si la validation a été rapide. [Le suivi des chargements](scripts/presentation/background_load.gd) restitue à Godot les requêtes des scènes, pistes et planches au fil des trames, y compris si le niveau a changé. La racine du jeu récupère les dernières requêtes quand l’application s’arrête.

[Le lecteur](scripts/presentation/hud/preview_cache.gd) charge dans `assets/atlas/apercus.bin` une base de 832 × 468 et, si nécessaire, le rectangle de la serre équipée. Chaque rectangle contient le résultat du dessin de tous les calques à cet emplacement. Une archive manquante, périmée ou corrompue, ou une apparence sans miniature, déclenche le rendu original de la carte dans un `SubViewport` en `UPDATE_ONCE`.

Après un changement de carte, de décor, de serre ou de dessin du plateau, régénérer les aperçus avec un affichage disponible avant d’exporter. [Le générateur](atelier_luma/apercus.gd) compare chaque variante composée au rendu intégral. Les empreintes des sources sont contrôlées dans le projet. Le paquet distribué contient les scènes converties et vérifie la version, l’index et les blocs d’images.

```sh
godot --headless --import
godot --audio-driver Dummy --fixed-fps 60 --disable-vsync --script res://atelier_luma/apercus.gd
tests/verifier.sh apercus atlas defilement checkpoint campagne
```

[Bestiary](scripts/domain/bestiary.gd) parcourt les groupes de chaque vague et cumule les effectifs par espèce, même pour plusieurs groupes de la même espèce dans une vague. Le calcul des points de vie utilise `Species.health_at`, comme la simulation. Le portrait correspond à **Right** dans le thème de la carte. Pour modifier le conseil, édite **Guide** dans la [ressource de l’espèce](content/species) sur deux lignes au maximum. **Role**, **Rule**, **Strategy** et **Alternative** fournissent le rôle et la fiche détaillée. Le dictionnaire **Portraits** de chaque apparence permet de feuilleter les poses et renforts dans l’atlas.

### Les îles de la Citadelle

Les [30 niveaux](content/levels) sont répartis en [six biomes](content/biomes). Chaque ressource [BiomeRoster](scripts/domain/definitions/biome_roster.gd) contient quatre ou cinq espèces dans l’ordre de découverte, puis le boss. Quand la liste compte six entrées, la deuxième espèce (`companion`) rejoint la première dès la vague 2 de la première carte. `LevelDefinition.discovery` désigne la fiche sélectionnée à l’ouverture de l’atlas et `discoveries` toutes les nouveautés de la carte.

`_accompany` remplace les premières créatures d’un groupe de l’espèce initiale sans décaler les apparitions suivantes. Carapace arrive seule au Jardin puis par deux sur le Sillon. Ensuite, les groupes de Carapace, Bouchon et Duvet comptent trois créatures. Le [test de pression](tests/pression.gd) vérifie les rencontres, les effectifs et les budgets de la campagne.

Le numéro de carte définit les espèces locales accessibles. `visitors` choisit les renforts programmés des biomes antérieurs et `final_power` calibre les PV hors boss. Les cartes 1 à 4 commencent par l’espèce à découvrir. Sur la cinquième, le boss arrive une seule fois, vers la fin de la quinzième vague. Le calendrier produit des ressources propres à la carte, communes à la simulation et au bestiaire. Les identifiants de sauvegarde restent indépendants de cet ordre.

[MobState](scripts/domain/mob_state.gd) conserve les états et les temps de recharge d’une créature. [Encounters](scripts/domain/encounters.gd) gère les champs, les soins et les renforts. Les wagons et les bourgeons gardent une référence à leur chef. Les deux fleurs de Duolys partagent les mêmes PV et ne comptent que pour une seule entrée.

À la première blessure, Pogo accélère pendant 0,6 seconde en suivant sa voie et Bouchon attire les tirs directs pendant deux secondes. Duvet gagne une couche de laine à quatre puis à huit secondes. Chaque couche absorbe 20 % des dégâts. La première blessure fige la protection. Les champs `injured`, `phase`, `phase_end`, `spawned_at` et `charges` permettent de [reprendre le combat](tests/reprise.gd) sans réinitialiser ces capacités.

Les deux valeurs **Shortcut** indiquent le départ et l’arrivée de référence du saut de Sautille en fractions de piste. À chaque apparition, `Encounters` décale les deux points de la même distance, jusqu’à une seconde de marche à vitesse normale. Le tirage dépend de la carte, de la vague et du numéro de la créature. L’écart entre deux départs consécutifs dans une vague vaut au moins un quart de la plage de variation.

Sautille parcourt au moins 90 % de l’approche prévue et atterrit au plus tard à 85 % du parcours. Si le point de départ prévu atteint déjà cette limite, il poursuit son chemin à pied.

`WaveRun.reinforcements` suit les renforts réels sans modifier la liste des apparitions programmées. Les passagers d’un véhicule détruit apparaissent après la résolution des impacts du pas de simulation. Une vague se termine quand son compteur est complet et le chemin vide, y compris les voleurs qui repartent vers le portail.

Chaque terrain hérite de [ile.tscn](scenes/ile.tscn). Les [illustrations](assets/atlas) sont locales. Chaque biome fournit une île, une planète et un socle. Le détail du décor, les accessoires et le tracé dépendent de la carte. La planète et les particules suivent l’horloge du jeu.

La racine applique le facteur `kpad` de l’atlas aux acteurs et aux socles. **Decor** et **Chemin** appliquent son inverse pour conserver le cadre 1 920 × 1 080. [TerrainCamera](scripts/presentation/map/terrain_camera.gd) centre la zone `CADRE_ILE` de 1 800 × 700 pixels entre les commandes et l’agrandit uniformément selon le format de la fenêtre. La serre et les portails tiennent dans cette zone. Le zoom du joueur s’applique ensuite à cette vue d’ensemble. Les coordonnées de simulation et le HUD restent stables.

Les 1 204 socles ont des coordonnées locales. Les 80 trajets de la campagne mesurent au moins 8 000 unités au sol. Sur une carte à plusieurs entrées, la plupart des socles à portée d’une voie lui sont propres avec une Luciole au premier rang. Sur chaque carte, [le test des portails](tests/portail.gd) vérifie qu’au moins un socle couvre deux voies avec une Luciole de rang 1, ou deux tronçons séparés de la même voie si le portail est unique.

La `Curve2D` de [Chemin](scripts/presentation/map/chemin.gd) définit la voie principale. **Chemin → Voies** contient jusqu’à trois ressources [Voie](scripts/presentation/map/voie.gd), classées par vague d’ouverture. Chaque courbe va de son portail à la même porte de serre. [PathSampler](scripts/presentation/map/path_sampler.gd) échantillonne chaque segment en 90 pas et fournit les points à [GroundPath](scripts/domain/ground_path.gd), qui calcule les distances au sol. [Portee](scripts/presentation/map/portee.gd) utilise ces mêmes trajectoires pour les flèches animées et les tronçons à portée.

[ile.tscn](scenes/ile.tscn) conserve le rendu d’origine par défaut avec `Chemin.relief_actif = false`. Les cartes 3 et 26 utilisent chacune leur propre relief précalculé. Le jeu affiche la texture `illustration` de la carte tant que `signature_illustration` correspond aux courbes, à la projection et à la largeur de piste. Après une retouche du tracé, la piste se redessine automatiquement sans activer les reliefs. Conserver la signature de l’illustration d’origine tant que le dessin reste inchangé.

Pour le dessin dynamique, [Empreinte](scripts/presentation/map/terrain/empreinte.gd) réunit les Bézier dans un même masque de distance. Cette union évite les coutures aux carrefours. Avec `relief_actif = true` et sans précalcul, le [shader de relief](scripts/presentation/map/terrain/relief.gdshader) ajoute les talus et les ombres. Les collines, les terrasses et les cours de la scène deviennent visibles. Les [profils de terrain](content/terrains) partagent une palette par biome.

Les [cours d’eau, coulées et failles](scripts/presentation/map/terrain/cours.gd) ont chacun leur courbe. [Pont](scripts/presentation/map/terrain/pont.gd) trouve les intersections avec chaque voie, calcule l’orientation et la longueur du tablier dans le plan du sol puis le projette à l’écran. Un passage qui disparaît perd son pont. Une nouvelle traversée en reçoit un. Les animations d’eau et de lave suivent le temps de simulation. Les [terrasses](scripts/presentation/map/terrain/terrasse.gd) suivent un groupe de socles ou utilisent un contour libre. La hauteur du décor reste purement visuelle.

`Simulation` répartit les apparitions à tour de rôle entre les portails ouverts. Les renforts héritent du trajet du porteur et la rotation se poursuit au prochain ennemi programmé. La priorité de tête compare la distance restante jusqu’à la serre. Les portails de la prochaine vague s’activent dès sa préparation.

Les 27 cartes à plusieurs portails activent `Portee.guider_avant_depart`. Avant la première vague, les chevrons de chaque entrée ouverte suivent `GroundPath.sample` avec le temps de simulation. Une pause fige les chevrons et le cercle de portée prend la priorité sur eux. Le test `escales.gd` échantillonne chaque voie tous les quatre pixels de sol et vérifie que le dessin de la piste couvre chaque point.

### Ville

[La scène de la ville](ville/ville.tscn) se superpose à la carte en cours. `GameSession.can_visit_city` autorise les préparatifs et les résultats. Pendant une vague, ouvrir la pause conserve l’état `wave` et le verrouillage de la ville. La session contrôle l’accès à l’écran et vérifie à nouveau cet état avant la réparation.

[Luma](scripts/luma.gd) extrait de [archipel.tres](ville/archipel/archipel.tres) les règles des cinq îles et de leurs 44 lieux pour [CityState](scripts/domain/city_state.gd). [La carte de la ville](ville/archipel/carte.gd) retrouve les dessins et les positions par identifiant. La clé `collection/ville` de `user://citadelle.cfg` contient les identifiants des lieux réparés. La méthode `build` vérifie la découverte de l’île et l’état du lieu avant de débiter `coutOr`. Après chaque réparation ou relecture, `_rebuild` parcourt le plan dans l’ordre des escales. Elle vérifie les prérequis `needs`, ignore les doublons et recalcule le revenu `orParVague` et le bonheur. Les 75 points des lieux et les cinq bonus de 5 déterminent l’une des six expressions de la planète.

`income_per_wave` additionne le revenu des lieux (`site_income`) et le bonus de bonheur (`happiness_income`). Chaque seuil de `HAPPINESS_THRESHOLDS` atteint ou dépassé ajoute `GOLD_PER_THRESHOLD` pièces par vague réussie. Les seuils de 25, 50, 75 et 100 points sont indépendants des expressions de la planète. Le calcul se fait à partir des réparations, y compris au chargement du profil et après une défaite. Seule la fin d’une vague réussie déclenche le versement.

[CityView](ville/ville.gd) gère les contrôles de la ville, les fiches et le bilan. [La carte](ville/archipel/carte.gd) associe au même lieu son bâtiment, ses accessoires et ses habitants. Elle superpose les deux états du terrain selon la proportion de lieux restaurés. Le dessin suit les profondeurs du plan. La sélection parcourt les mêmes éléments dans l’ordre inverse, en testant leur transparence.

Après une réparation validée, la carte anime le lieu, puis fait revenir ses habitants. Le nouvel état est utilisable et sauvegardé dès la validation. Le chargement d’une sauvegarde ne relance aucun chantier. Le prologue déclenche lui-même le montage du phare, sauf avec **Skip story**. Une intervention sur la caméra annule le retour automatique au cadrage précédent.

[La distribution des animations](ville/archipel/reconstruction.gd) attribue un spectacle fixe à chacun des 44 identifiants. Le phare possède sa propre ouverture. Les autres lieux utilisent le [plan de lumière](ville/archipel/chantier/plan.gd), l’[étoile filante](ville/archipel/chantier/etoile.gd), la [livraison orbitale](ville/archipel/chantier/livraison.gd), les [Mécanos](ville/archipel/chantier/mecanos.gd) ou les [Bâtisseurs](ville/archipel/chantier/batisseurs.gd). Le tirage local à l’installation varie les trajectoires et les étincelles sans consommer l’aléatoire du jeu. Les [gestes de fin](ville/archipel/chantier/finales.gd) dépendent du lieu. La courbe [AssemblyMotion](scripts/presentation/vfx/assembly_motion.gd) est partagée avec les tours de l’usine.

En ville, seule la [piste stéréo](assets/audio/chantier) du chantier accompagne la réparation, y compris pour le phare. Le son `build` reste réservé à la pose des tours. À la première image visible, `debut_chantier` lance la piste à la position donnée par `chantier.temps`. Le signal `fin_chantier` arrête la lecture, y compris si le joueur interrompt les travaux. En cas de changement du rythme d’un spectacle, recaler le WAV correspondant dans `SONS`.

Un seul `SubViewport` temporaire reçoit les pièces. La carte conserve l’ordre de dessin des habitants et du mobilier de part et d’autre du bâtiment. Les acteurs et les traînées peuvent dépasser du cadre. Lors d’un changement de spectacle, vérifier les indices des prises dans `mecanos.gd` ou le groupe de toiture dans `batisseurs.gd`, y compris pour les apparences alternatives.

Les [plans de reconstruction](ville/archipel/plans_reconstruction.gd) regroupent les formes du SVG dans leur ordre de peinture. Chaque triplet donne l’indice de la dernière forme incluse, le départ en millisecondes et le mouvement. [La découpe](ville/archipel/pieces_reconstruction.gd) prépare en arrière-plan les pièces du dessin sélectionné. Si l’ordre des formes d’un bâtiment ou d’une apparence change, ajuster son plan puis lancer `tests/verifier.sh reconstruction`. Le test compare les 62 assemblages aux dessins complets.

[L’ambiance de la ville](ville/archipel/vie/ambiance.gd) avance à 30 images par seconde lorsque l’archipel est visible, hors chantier. Les [promenades](ville/archipel/vie/habitants.gd) déplacent ensemble les figurants, leur ombre et la zone de sélection. Les [mécanismes](ville/archipel/vie/mecanismes.gd) réutilisent les plans de reconstruction. Chaque indice de `FINS` termine un calque en regroupant les pièces solidaires. Le clic est ramené dans le repère du calque au repos pour tester sa transparence. Lors d’une modification des dessins, vérifier aussi les [activités des lieux](ville/archipel/vie/activites.gd) dans le repère 200 × 200 du bâtiment et les [effets du paysage](ville/archipel/vie/paysage.gd) dans celui de l’archipel.

Les six pièces des promeneurs forment un tableau de textures. Le [filtre des habitants](ville/archipel/vie/habitants.gdshader) utilise une tranche différente pour chaque pièce afin de conserver les marges et les niveaux de détail. Les [pointillés](ville/archipel/pointilles.gd) partagent un seul disque anticrénelé. Dans le port sans bâtiment réparé, les ruines passent sur un calque fixe une fois les déplacements et les fondus terminés. Le premier achat rétablit le tri complet avant le chantier. Avec une sortie graphique, lancer aussi `godot --fixed-fps 60 --script res://tests/dessins_ville.gd` pour contrôler les six couches et les liaisons visibles sur chaque île.

La molette conserve le point sous le curseur et cumule les crans pendant le mouvement. Le zoom de la partie reste indépendant. [Le moteur de rendu](ville/archipel/illustrations.gd) anticipe le cadrage final de la fiche. Il garde une vue d’ensemble pour la mini-carte et affiche les détails disponibles pendant le trajet. Le sol utilise des tuiles de 512 pixels aux densités ×2, ×4 et ×8, avec une marge de quatre pixels. Les bâtiments et leurs apparences gardent des textures individuelles.

[Le lecteur](ville/archipel/textures.gd) décompresse les blocs demandés en arrière-plan. La carte envoie les textures détaillées au GPU une fois par image avec un budget de 1,8 ms, contrôlé après chaque transfert. [Le filtre](ville/archipel/nettete.gdshader) affine les détails sur 130 ms. Au-delà de 26 millions de pixels de détails, les textures les moins récemment utilisées quittent le cache en premier. La vue demandée reste prioritaire. Quitter la ville libère les détails.

Pour actualiser les 222 SVG ou le plan, modifie le dossier du pack contenant `archipel.json` et `svg/`, puis lance [le script de compilation](ville/archipel/recompiler.gd) depuis la racine du jeu.

```sh
godot --headless --path . --script res://ville/archipel/recompiler.gd -- "/chemin/vers/LUMA-Sprites-PC"
```

Le script vérifie les dessins et crée `ville/archipel/archipel-nouveau.tres`. Après vérification, remplace `archipel.tres` par cette ressource. Après toute modification des SVG, régénère les textures puis vérifie la ville.

```sh
godot --headless --path . --script res://ville/archipel/preparer_textures.gd
godot --headless --path . --script res://ville/archipel/preparer_pieces.gd
tests/verifier.sh ressources_ville zoom_ville calques reconstruction vie_ville
```

Les fichiers indexés `ville/archipel/textures.bin` et `ville/archipel/pieces.bin` accompagnent `archipel.tres` dans le dépôt et dans l’export LUMA. Le pack source peut rester à l’extérieur du projet. Le [générateur du second pack](ville/archipel/preparer_pieces.gd) conserve les 62 découpes des chantiers, les mécanismes et leurs masques, les zones de clic et les calques des habitants. Il extrait aussi les textures de densité intermédiaire et ajoute les mipmaps des tuiles dont le bloc de base compressé occupe au plus un octet pour dix pixels.

Relancer `preparer_pieces.gd` après un changement de version de Godot, de plans de reconstruction ou des groupes `FINS`. Le [lecteur](ville/archipel/preparations.gd) contrôle la version, les sources et les paramètres de chaque entrée demandée. Incrémenter `VERSION` si l’algorithme de découpe ou de rasterisation change. En cas d’absence ou de désaccord, le jeu retrouve ses calculs à partir des SVG et de `textures.bin`. Avant distribution, [le contrôle des ressources](tests/ressources_ville.gd) compare chaque entrée aux originaux, bits des masques et mipmaps inclus.

Après réparation, le signal `batiment_clique` permet à [LevelControls](scripts/presentation/level_controls.gd) d’ouvrir le menu de chaque bâtiment stratégique selon `GameSession.CITY_MENUS`. Le Centre correspond à `port-13`, l’Usine à `port-10` et le Laboratoire à `port-14`. L’Atelier des modules ouvre le menu `workshop`. Il conserve l’identifiant `port-8` de l’ancienne Résidence des ateliers pour reprendre les réparations enregistrées.

[Le catalogue](scripts/domain/definitions/research_catalog.gd) définit les 21 recherches techniques, les 10 études génétiques, les [56 modules](MODULES.txt) et les 9 modèles de tours. `CityState.repair_requirement` indique le prérequis manquant pour chaque réparation. Mécanique d’armement permet de réparer l’Usine. Assemblage modulaire révèle le Laboratoire et l’Atelier et permet de les réparer dans l’ordre souhaité, indépendamment de l’Usine. Luciole est disponible sans recherche. Le [Centre](scripts/presentation/hud/research_tree.gd) organise la navigation. Les panneaux du laboratoire, de l’atelier et de l’usine utilisent [les éléments de dessin communs](scripts/presentation/hud/research_canvas.gd) et gardent leurs sélections locales. [CityActions](scripts/application/city_actions.gd) vérifie le bâtiment, puis [Research.learn](scripts/domain/research.gd) valide les prérequis et débite le portefeuille une seule fois. La ville attribue Harmonie de l’archipel (`M103`) à 100 de bonheur, y compris au chargement d’un ancien profil. La réinitialisation du Centre conserve les études génétiques et les modules.

Le champ `req` d’un module peut référencer une technologie, une étude validée ou un module déjà fabriqué. Par exemple, Point de fusion (`M083`) demande Braises persistantes (`M001`) et Régénération cellulaire (`GEN_05`). Le filtre **Fabricables** vérifie aussi le solde. Le [test des modules](tests/modules.gd) parcourt les 55 chemins de fabrication en retirant chaque prérequis à tour de rôle. Il vérifie que les recherches suffisent à débloquer au moins un modèle compatible et que le schéma détaillé affiche chaque étape une seule fois.

Les seuils de la famille **Constellations** sont définis par `Research.CONSTELLATIONS`. [SkinCollection](scripts/domain/skin_collection.gd) normalise les achats avant la restauration des modules et des montages. `Research.discovered` contrôle les paliers de 5, 15, 25 et 35 skins de tours pour l’Atelier. Les modèles classiques et les autres rayons ne comptent pas.

[Constellations](scripts/domain/constellations.gd) attribue chaque exemplaire à une seule tour, en privilégiant le montage du socle puis l’ordre de construction. Les porteurs, les bonus et le fil sont recalculés après un changement de plateau, de montage, de skin ou de voies ouvertes et à la reprise. `GroundPath.crossings` détermine les distances de franchissement sur chaque voie ouverte. Le déplacement et les reculs comparent les deux extrémités de chaque pas à ces distances. Un saut suit la trajectoire réelle. Les dégâts du fil utilisent les statistiques courantes des deux tours et sont arrondis au point de vie à l’impact.

`GameSession` suit les signaux `spawned` et `killed`. La présence d’une espèce dans `collection/eliminations` ouvre sa fiche du bestiaire. `Research.learn` lance une seule étude, enregistrée sous `collection/etude_active`, et démarre son compteur à zéro. Seules les éliminations de la cible après paiement le font progresser, jusqu’au seuil. `GameSession.validate_study` exige le retour au laboratoire et inscrit alors l’étude dans `collection/genetique`. Au chargement d’un ancien profil, les compteurs des études non achetées reviennent à zéro et les rencontres restent connues.

Après une défaite, `LevelCheckpoint` conserve les rencontres et la progression de l’étude déjà payée à l’entrée. Il annule les lancements remboursés et restaure le solde, les recherches techniques, les études validées, les modules et les deux choix par modèle enregistrés dans `collection/montage`.

`GameSession.equip_module` vérifie l’accès à l’Atelier. `Simulation.equip_module` contrôle les emplacements débloqués à l’Usine (`CityState.module_slots`), la possession, le modèle, le socle et les doublons. Une tour peut conserver sa propre paire pour la carte. `TowerState.prepare_wave` fige les modules et réinitialise les compteurs. [Les tirs directs](scripts/domain/attacks/direct.gd) et [les impulsions](scripts/domain/attacks/pulse.gd) choisissent les cibles touchées. [ModuleImpact](scripts/domain/module_impact.gd) calcule les modificateurs, les marques et les réactions à une élimination. [Les effets différés](scripts/domain/module_effects.gd) suivent le temps de simulation. Les dégâts passent par `Combat.hit` pour respecter protections, décès et butins. Ricochet et Excédent réutilisent `DirectAttack._strike` depuis la victime avec un tracé et un signal `relayed` propres. Les deux effets peuvent se suivre une fois chacun sur chaque branche. Les éclats et les explosions passent par `ModuleImpact.secondary`. `ModuleEffects.area` résout les réactions en chaîne dans une file. Une charge est consommée avant son explosion, Éclatement mémorise le seuil franchi et Dernier souffle exige une mort. Les dégâts périodiques peuvent déclencher ces réactions sans se réappliquer eux-mêmes. `TowerShop` suit les remises et les montants réellement investis.

`CityState.STRATEGIC` associe chaque bâtiment stratégique à son lieu. `HudLayout.CITY_TABS` définit l’ordre des quatre bâtiments dans la boutique et dans **Mes skins**. Chaque entrée de `SkinCollection.VARIANTS` associée à un bâtiment propose Lagon, Canopée et Éclipse. Par exemple, `atelier_lagon` utilise le dessin `skins.lagon` de `port-8`. Le prix commun des douze variantes est `SkinCollection.BUILDING_PRICE`. Le choix reste enregistré même si le lieu est en ruine. La boutique et les menus utilisent les mêmes dessins que la carte.

Les [illustrations du Centre](assets/recherche/centre) regroupent les médaillons, les icônes de recherche et le décor de l’atelier. La [fiche de droite](scripts/presentation/hud/research_sheet.gd) remonte les prérequis de chaque modèle dans les trois domaines et ne compte qu’une fois les étapes communes. Le suivi et l’historique de navigation restent locaux au Centre.

Le catalogue et l’usine partagent les prérequis de `Research.TOWERS` et les portraits de `HudCanvas`. `Research.CATALOG` classe les neuf modèles par catégorie. `CityState.FACTORY_TOWERS` reprend l’ordre de `PLAYABLE_TOWERS`, indépendamment de la carte. Pour les huit modèles payants, `CityState.needs_research` vérifie la présence du Centre et les études manquantes avant l’achat.

`CityState.owns_model` donne l’état d’acquisition. `PLAYABLE_TOWERS` liste les neuf modèles jouables. Le joueur commence avec Luciole et chaque modèle peut recevoir dix améliorations (portée, vitesse de tir, niveau maximal et deux emplacements de modules). `CityState.upgrade_locked` bloque l’achat des deux emplacements tant que l’Atelier est en ruine ou que la collection de modules est vide. Les emplacements acquis sont conservés au chargement. Le bandeau et `TowerShop.build` consultent `can_build_tower` avant la sélection et la construction. Les tours supplémentaires propres à un niveau personnalisé conservent leurs règles.

[FactoryList](scripts/presentation/hud/factory_list.gd) distingue le modèle consulté dans la fiche de droite (`model`) de celui du socle (`displayed_model`). Jusqu’à l’achat, le bandeau et le catalogue de l’Usine masquent le portrait sous un cadenas. La fiche indique le nom et les prérequis, puis propose l’achat une fois les recherches terminées. Le socle conserve la dernière tour sélectionnée parmi les modèles acquis. `HudLayout.arrange_factory` répartit les portraits sur toute la largeur disponible. Les flèches et la molette suivent le même ordre.

[Le lecteur audio](scripts/presentation/audio.gd) choisit les sons de l’Usine, du Centre technique, du Laboratoire et de l’Atelier selon le menu actif. Le changement de page coupe les lectures du bâtiment quitté. La pose d’une pièce suit `AssemblyMotion.IMPACT` et la dernière pièce déclenche le verrouillage. Les notes et le passage de la comète suivent les deux cascades de [ResearchReveal](scripts/presentation/hud/research_reveal.gd). Le signal `study_ready` reste réservé au combat.

[MenuAudio](scripts/presentation/menu_audio.gd) distingue l’ouverture d’un écran du retour au parent. L’ambiance de l’archipel tourne en boucle dans `city` et baisse pendant un chantier. Après le débit dans `GameSession.confirm_skin`, `MenuAudio.skin_purchase` choisit la musique à partir du skin acheté. Les tours partagent un thème, les pilotes un autre, la serre et chaque bâtiment personnalisable ont chacun le leur. Un seul lecteur continue au retour de `purchase` vers `skins` et s’arrête à la sortie de la boutique. Un aperçu, une annulation ou un changement d’équipement ne relance pas la musique.

[CombatAudio](scripts/presentation/combat_audio.gd) place les tirs à l’écran à partir des coordonnées de la tour. Les explosions de Comète et d’Artillerie suivent le signal `exploded` à l’arrivée du projectile. Les limites de simultanéité et de cadence utilisent le temps réel de présentation, y compris à vitesse ×5. Les alertes disposent de lecteurs indépendants et baissent temporairement les nouveaux tirs. La musique en boucle se met en pause sous les menus. Le bilan interrompt le combat et chaque étoile gagnée déclenche une note au début de son animation. Le retour à un bilan déjà consulté reste silencieux.

Au démarrage de la simulation, [le lecteur audio](scripts/presentation/audio.gd) utilise `LevelDefinition.biome` pour choisir dans `BIOMES` la boucle de combat, la fanfare de victoire et les trois transpositions du carillon. Une carte indépendante sans biome connu reprend le thème de la Lune de nacre. La boucle Ogg suit le volume Musique et garde sa position lors d’une nouvelle tentative. La victoire et les étoiles suivent le volume Sons. Pour ajouter un biome, renseigner ses deux chemins et les trois intervalles en demi-tons, puis vérifier `audio` et `sons_combat`.

La clé `collection/usine` associe les modèles achetés à leurs paliers de portée, de cadence, de niveau maximal et d’emplacements de modules. Une entrée vide indique un modèle acheté sans améliorations. Luciole reçoit une entrée lors du premier palier. Les achats et les améliorations restent acquis après une réinitialisation des recherches. Les skins restent indépendants des déblocages.

[BiomeRoster](scripts/domain/definitions/biome_roster.gd) construit 8, 8, 12, 12 puis 15 vagues par biome. Les effectifs de base sont triplés, avec un seul boss par finale. Sur les cartes 3, 4, 6 et 7, `APPROACH` donne les multiplicateurs de puissance par vague jouée. `FINISH` règle la durée du défilé, la vitesse et le titre de la dernière vague. Les escortes supplémentaires sont comptées ensuite. Dès la troisième carte, les vagues ordinaires alternent cinq formations selon la carte et le biome. Les premières rencontres et les épreuves spéciales gardent leur calendrier. `WaveRun` fait varier les intervalles en respectant la durée `WaveDefinition.spawn_span`. Un seul calendrier règle les apparitions, indépendamment des éliminations. Une durée de zéro conserve les intervalles écrits à la main. La vague ne donne qu’une prime et qu’un versement de ville. Les conditions particulières sont des attributs de `WaveDefinition`. À l’apparition des groupes, `Simulation` applique la vitesse, l’armure et la régénération. Les renforts ne reçoivent pas ces bonus. Le choix du joueur et le nombre de modèles ne modifient pas les vagues.

`Combat.hit` soustrait l’armure avec un plancher d’un dégât. Sur la vague 6 de la carte 26, `MobState.impact_armor` ajoute aux 40 points fixes un supplément de 0 à 205 points, proportionnel à la vitesse effective entre 1,5 et 3 fois la vitesse de base. Le signal `MatchEvents.damaged` expose la puissance après protections et la perte effective de PV.

`BiomeRoster.GOLD` fixe le montant maximal hors ville de chaque carte. La génération réserve le butin de tous les groupes et 5 or par vague, puis répartit le solde entre les primes avec `WEIGHTS`. Les fuites et vols restent à la charge du joueur. [Le test de pression](tests/pression.gd) vérifie que le butin et les primes tiennent dans chaque enveloppe, que les visiteurs sont connus et que les départs restent distincts.

Les vagues Floraison soignent les ennemis par dixièmes de seconde. `MobState.heal` applique la réduction de Blessure profonde avec arrondi à l’entier supérieur, limite le soin aux PV manquants et émet `inhibited` si la récupération est bloquée. [Le test de Floraison](tests/support/floraison.gd) compare quatre défenses sur les cartes 22, 27 et 29. [Les campagnes avec erreurs](tests/support/campagnes.gd) enregistrent ensuite les achats, les déblocages et les dépenses avec un départ à zéro. [Le pilote](tests/support/joueur.gd) partage les transactions du parcours historique. [La procédure complète](tests/simuler.sh) rejoue les dix profils, les témoins et les combats isolés.

Le signal `MobState.healed` indique les PV effectivement récupérés et précise si la blessure a diminué le gain. Il couvre aussi la récupération progressive de Sablot. [L’animation de soin](scripts/presentation/vfx/soin.gd) regroupe les gains rapprochés et abrège les indications sur les groupes. Les éclats de Carillon annoncent la sonnerie. Les croix apparaissent sur les bénéficiaires du soin. Dans le labo, les deux premiers arrêts de « Voir l’effet » sur M022 montrent le soin réduit puis le soin après expiration de la blessure.

À chaque construction ou réparation validée, `MatchEvents.built` signale la tour à [MapView](scripts/presentation/map/map_view.gd). [Le montage en jeu](scripts/presentation/vfx/pose/montage.gd) choisit la chorégraphie selon le préfixe de `TowerSkin.code` du skin équipé. Les Petits Pilotes et toute collection absente de `COLLECTIONS` utilisent la courbe de l’Usine et le [plan lumineux](scripts/presentation/vfx/pose/plan.gdshader). Pour personnaliser une famille, dériver [Famille](scripts/presentation/vfx/pose/famille.gd), y animer les pièces et les deux plans d’effets, puis enregistrer le script sous son préfixe. Cette sélection concerne uniquement la partie.

Les six familles de la boutique verrouillent leurs pièces en 0,59 s. Un [reflet](scripts/presentation/vfx/pose/reflet.gdshader) traverse la silhouette et chaque modèle garde son [effet de démarrage](scripts/presentation/vfx/pose/demarrage.gd). Le temps de présentation s’arrête en pause et reste indépendant de la vitesse de la vague. Dès le premier tir, le canon retrouve sa visée et son recul, les effets de famille passent derrière lui et le châssis termine sa pose en accéléré. Une reprise ou un changement d’apparence conserve la tour assemblée.

Les neuf [définitions de tour](content/towers) contiennent chacune cinq rangs. Les méthodes de `CityState` calculent la portée, la période de tir, le plafond et les dégâts à partir des paliers du profil. La portée de base est multipliée par le coefficient de portée et la période de base divisée par le coefficient de cadence. [TowerState](scripts/domain/tower_state.gd) consulte ces valeurs au moment du tir et de l’amélioration. L’aperçu au sol et l’effet de Givre reprennent la même portée. Les ressources partagées restent intactes. La revente rembourse uniquement les dépenses sur le socle.

Pour Artillerie, le rayon de visée vaut `INF` aux cinq rangs et la période de base reste à 1,8 s. Le palier `range` enregistré dans le profil est appliqué par `TowerState.blast_radius` au souffle de l’obus et au Tapis de bombes. `TowerState.distance_reference` fournit à Longue course un seuil fini de 3 000 unités. Le projectile garde ce seuil et son rayon en vol, y compris à la reprise. Dans le rapport JSON, une portée illimitée est codée par `null`.

Au cinquième rang, les neuf tours jouables déclarent chacune deux identifiants dans `TowerRank.specializations`. Pour ce rang, `Simulation.improve` exige une branche. `TowerShop` valide le choix et le solde avant de modifier le rang, le prix payé et `TowerState.specialization` dans la même transaction. Une ancienne partie au rang 5 sans branche conserve le droit de choisir à coût nul.

`Combat` sélectionne les deux cibles de Tir double selon la même priorité, en excluant les doublons de PV partagés. Un départ simultané sur deux cibles déclenche une seule fois le son, la recharge et les compteurs. Travail d’équipe consulte `MobState.is_weakened` au départ du tir et ajoute `TowerRank.TEAMWORK_PERCENT` une seule fois avant les protections. Les [tests de spécialisation](tests/specialisations.gd) couvrent achats, reprise, ciblage et expiration des malus.

`TowerState.upgrade_cost` calcule la remise d’Achats groupés sur chaque rang éligible jusqu’à la spécialisation. Le débit et le montant remboursable utilisent ce prix arrondi au supérieur. `TowerShop` efface les remises à la revente et en fin de vague. La sauvegarde enregistre le montant payé et le droit à la prochaine remise.

Poste isolé, Tir par salves et Chambre de réserve enregistrent les prochains départs dans `TowerState.counters`. Une seule recharge démarre par cycle (`shots`). Les compteurs de Point d’orgue et d’Alternateur (`rounds`) avancent à chaque départ. Quand deux modules doublent l’attaque, un quatrième départ combine leurs effets sans reprogrammer de copie. Chaque départ passe par `Combat._fire`, recalcule la visée, émet `fired` pour le recul, le son et les effets visuels, puis appelle `TowerAttack.fire` avec sa propre puissance de base. Les copies bénéficient des spécialisations et des effets à l’impact des modules équipés. Les projectiles conservent leur destination, leur rayon, leur puissance et le module à l’origine du tir pendant le vol et après reprise.

Poste isolé choisit un second ennemi aux PV distincts et vérifie encore sa présence à portée et l’absence de voisin au départ. La salve retrouve ses cibles par identifiant. La réserve est disponible sur les neuf modèles. Après 3 s sans tirer, elle répète l’attaque de base à 200 %, privilégie un autre ennemi et conserve les deux branches de Tir double. Elle peut elle-même être répétée. Les capacités automatiques conservent leur horloge. Pour Cercle de feu, chaque copie de la zone continue a ses propres contacts, fractions de dégâts et protections. Le rendu lui ajoute une couronne de flammes.

`Combat.apply_wind` calcule le ralentissement de la tempête avant le déplacement puis aux nouvelles positions avant les tirs. Le plus fort ralentissement s’applique. La sauvegarde conserve les malus temporaires et recalcule le vent à la reprise. La prison conserve le souffle sur toutes les cibles à portée, y compris les ennemis déjà gelés. Les priorités de ciblage déterminent uniquement la victime du gel. Le gel déclenche sa propre recharge de 3 s dans `TowerState.ability_ready_at` et émet `imprisoned` dès qu’une cible peut être gelée. Le souffle garde sa cadence et son événement `fired`. Les dates de début et de fin du gel restent dans `MobState.marks`. La cible reste accessible aux tirs. La durée dépend de `TowerRank.FREEZE_DURATION` et de la résistance de l’espèce.

[Brasier et Cercle de feu](scripts/domain/attacks/blast_effects.gd) partagent les modificateurs de zone de Comète. Le projectile mémorise le choix au départ. Chaque projectile latéral de Tir de réglage garde son décalage et crée son propre brasier. Le brasier et ses quatre impacts sont sauvegardés dans `_pools`, avec les identifiants des victimes ayant déjà consommé leurs pulsations par Point de fusion. `Simulation.delayed_sources` conserve les tours des effets différés jusque dans la sauvegarde, y compris après une vente. Le feu peut déclencher une flaque de Réaction acide d’une autre tour. Les mines et les capacités de zone retrouvent les effets de leur modèle via `BlastEffects.at`. Le cercle applique les dégâts à chaque pas aux ennemis à portée, en proportion du temps passé dans la zone. Le blindage réduit la puissance avant cette répartition. Les modules de tir et les perles gardent la cadence de la tour. Les fractions de dégâts par ennemi sont sauvegardées dans `TowerState.counters`. Le [rendu des flammes](scripts/presentation/vfx/rank_five/fire.gd) suit les tours, les zones et l’horloge de la partie.

Pour le Sniper, `Combat.hit` reçoit la source des dégâts, y compris les ricochets. Les marques différées retrouvent leur tour à la reprise. `TowerState.kills` survit aux changements de vague. Œil du ciel utilise une portée infinie pour le ciblage et la portée normale finie pour les bonus de distance et le dessin du tir.

Les interruptions de soins et de pouvoirs sont distinctes des tirs de la Tour inhibitrice. Transfert conserve par source les échéances des inhibitions et renouvelle le bonus des tours dans le rayon. Inversion passe par la résolution des pertes de PV pour attribuer une seule élimination et un seul butin. Les [tests de combat](tests/specialisations_combat.gd) vérifient quatorze spécialisations et la reprise en pleine vague.

Le [calendrier des capacités](scripts/domain/abilities.gd) utilise le temps de simulation. Le délai de recharge de chaque tour est indépendant des tirs et des changements de vague. La bombe magnétique et le tapis conservent leurs points au sol et l’indice de la prochaine frappe dans la sauvegarde. Le [rendu](scripts/presentation/vfx/abilities.gd) réutilise les mêmes données. Le déplacement contraint par un barrage ou un aimant est résolu sur la voie de la cible avant de tester son arrivée.

Court-circuit vérifie le champ ou les charges du porteur avant la neutralisation. Les obus d’Empalement restent attachés à la victime. Le projectile de Bombe écrasante mémorise sa capacité à traverser les protections au départ du tir et applique la réduction des soins à chaque cible touchée.

Le [tracé du Railgun](scripts/domain/attacks/rail_shot.gd) est fixé avant le signal `fired`. Rebond mural utilise les limites locales de `BoardLayout`, indépendantes du zoom. Les deux segments peuvent frapper le même ennemi, qui compte une fois pour Dernier maillon et Rang serré. Tir guidé suit la voie de la cible vers son portail. `GroundPath.toward_portal` trouve la première intersection avec le cercle de portée dans le plan du sol. Le [rendu](scripts/presentation/vfx/rank_five/rail.gd) anime la trajectoire après la résolution instantanée du tir direct.

### Progression et boutique

[GoldWallet](scripts/domain/gold_wallet.gd) conserve le solde unique. [GameSession](scripts/application/game_session.gd) réutilise la même instance lors d’une relance et la transmet au niveau suivant. La simulation et [TowerShop](scripts/domain/tower_shop.gd) partagent cette instance avec [SkinCollection](scripts/domain/skin_collection.gd) pour les achats. Un nouveau profil commence à 0. Le montant `start_gold` sert aux simulations lancées sans profil et sans portefeuille.

`MobState.loot` applique le butin de l’espèce aux ennemis programmés et le fixe à zéro pour les renforts. Les vols débitent immédiatement le solde et le revenu de vague. La mort du porteur restitue la somme une seule fois. À la fin de chaque vague réussie avec au moins une élimination en campagne, boss compris, `Simulation._end_wave()` verse le bonus `WaveDefinition.reward` et `CityState.income_per_wave`. Le montant de la ville est figé dans `WaveRun.city_income` avant les signaux de fin de vague ou de victoire. `WaveRun.income` inclut tous les gains. Le bilan additionne les versements réels sur la carte.

Les emplacements de chaque carte gardent la valeur par défaut `libre` de `BuildSlot.depart`. Avant le lancement de la vague 1 (`wave == 0`), tant que le nombre de tours posées reste inférieur au nombre de portails actifs en vague 1 (`board.open_portals(1)`) et qu’aucun modèle débloqué n’est abordable, `TowerShop.can_build` autorise la pose à crédit. `TowerShop.build` débite le prix entier. Le solde négatif est sauvegardé tel quel et les gains le remboursent via `GoldWallet.credit`. Dès que la vague 1 est lancée, aucun prêt n’est plus accordé pour le reste des vagues. Les autres achats et les vols restent limités à l’or disponible.

La Luciole offerte du jardin (`LevelDefinition.fallback_tower`) reste prioritaire sur le prêt avant la vague 1. Si le joueur démarre ou relance la carte avec une dette antérieure (`wallet.balance + spent < 0`), `TowerShop.fallback_tower` propose le modèle débloqué le moins cher sans nouveau débit, jusqu’à une tour par portail actif en vague 1. La revente se calcule sur la somme réellement payée.

[Preferences](scripts/infrastructure/preferences.gd) enregistre dans `user://citadelle.cfg` le profil et l’instantané de la partie active avec [RunSnapshot](scripts/infrastructure/run_snapshot.gd). En l’absence de ce profil, la campagne démarre avec les valeurs par défaut, sans reprise de progression ni de réglages. Les anciens fichiers `user://archipel.cfg` et `user://jardin.cfg` restent intacts. Le niveau, les vagues, les tours, les ennemis, les projectiles et les effets de combat sont reconstruits au chargement sans rejouer leurs transactions.

Chaque objet définit ses valeurs persistantes dans `capture_state` et les vérifie dans `restore_state`. Une clé historique comme `_next` reste stable si la variable change de nom. `RunSnapshot` relie les acteurs par identifiant et adapte les anciens fichiers. `TowerShop` attribue un `build_id` par construction. Une revente suivie d’une reconstruction sur le même socle conserve ainsi la source d’un tir en vol. Quand `shop.last_build_id` manque, le chargement convertit les anciens identifiants Godot. Le [fichier de référence d’Opale](tests/fixtures/opale_v4.cfg) provient de la version précédente du code. [Le scénario de reprise](tests/reprise.gd) rejoue sa vague et vérifie le résultat.

En version 7, le champ `previous_round` identifie la finale de la clairière qui commence par les Pom. Cette formation est de nouveau celle de la campagne. Si le champ est absent dans une sauvegarde de version 7 prise pendant cette finale, `WaveRun.keep_order` conserve les Filous en tête pour cette vague et recale le prochain départ. Les tests de [pression](tests/pression.gd) couvrent les deux ordres et les reprises successives.

La version 6 de [RunSnapshot](scripts/infrastructure/run_snapshot.gd) recale les départs de la dernière vague des cartes 3, 4, 6 et 7 lors de la reprise d’une partie de version 5. Les créatures déjà apparues gardent leur état. [Pression](tests/pression.gd) contrôle la reprise de la vague, les identifiants des cinq socles déplacés et le solde.

La version 5 de [RunSnapshot](scripts/infrastructure/run_snapshot.gd) conserve les revenus des vagues terminées avant la modification des escortes. Sur une vague en cours, elle garde le nombre de départs déjà traités et ne recale l’horloge que si celle-ci est sortie de l’intervalle entre deux départs du nouveau calendrier.

Depuis la version 4, [LayoutSnapshot](scripts/infrastructure/layout_snapshot.gd) enregistre les identifiants des socles et des portails, la longueur et une empreinte géométrique de chaque voie. Au chargement, une tour retrouve son socle même si son indice a changé. Un socle ajouté est libre. Une suppression rembourse une seule fois la somme payée pour la tour occupante, après validation de la reprise. Un changement de courbe conserve la progression relative des créatures et recale les impacts des capacités sur la nouvelle voie. La reprise échoue si un portail encore utilisé a disparu ou est fermé. Prévoir une migration explicite dans ce cas.

Les versions 1 à 3 retrouvent les tours par indice. Pour les anciens tracés de version 3, l’identifiant du niveau et le nombre de socles permettent de retrouver les longueurs précédentes. Pour les versions 1 et 2, le chargement recale aussi le calendrier sur le dernier départ. Les instantanés de version 1 reprennent sur la piste principale, à la formation correspondante ou à la suivante si elle a disparu.

Le profil et la simulation sont écrits ensemble par remplacement atomique du fichier. Les achats, les ventes, les changements d’apparence, les lancements et les fins de vague, les interruptions et un intervalle de cinq secondes pendant le combat déclenchent la sauvegarde. Les records sont propres à chaque niveau. Après confirmation de **Nouvelle partie**, `reset_progress()` efface la partie active, la collection et les records, écrit explicitement un solde nul et préserve les options audio, d’arrière-plan et d’affichage. Le jeu recharge la scène initiale.

Dans **Pause → Paramètres → Cadence d’affichage**, cliquer, toucher ou utiliser les flèches sur la ligne sélectionnée pour changer de mode. Seule la préférence `parametres/mode_affichage` persiste. Automatique (`auto`) part de la fréquence de l’écran jusqu’à 120 FPS puis observe les images dessinées en vague au premier plan. Fluidité (`fluidite`) et Économie d’énergie (`eco`) conservent leurs plafonds de 120 et 60 FPS. Le jeu respecte la limite externe et la synchronisation verticale. Les menus et transitions plafonnent à 60 FPS, la pause au repos à 15. La simulation garde son pas de 1/60 s.

Après une transition, `GameHud.covers_battle()` indique à `Niveau` si l’écran recouvre entièrement le combat. `CityView.recouvrir()` conserve la visite et le cadrage de l’archipel sous les panneaux opaques. En pause ou sous ces panneaux, `MapView` garde le dernier dessin du plateau tant que son état reste identique. Pour une nouvelle commande qui modifie ce dessin à temps constant, vérifier les signaux et les champs suivis par `MapView.actualiser()` et appeler `MapView.invalider()` si nécessaire. Le test `pause` contrôle les changements entre deux pas de jeu.

Au début de chaque tentative, `GameSession.start` prend un [instantané de la progression](scripts/application/level_checkpoint.gd), une fois le solde initial déterminé. La copie inclut les recherches du Centre et les paliers imbriqués de l’usine. Elle est enregistrée avec la partie et récupérée lors de sa reprise. Seule la perte du dernier cœur restaure cet état dans les objets partagés, avant la sauvegarde du profil. La carte et l’atlas réappliquent les apparences. Le décompte de `RETRY_DELAY` secondes avance uniquement sur le bilan de défaite. À son terme, le signal `started` relie la nouvelle simulation à la scène. Les changements de carte, la relance volontaire et la victoire gardent la progression courante.

### Effets des attaques

Chaque [tour](scripts/presentation/actors/tour.gd) dessine son aura derrière ses propres sprites. Pour les douze spécialisations de [Auras.SIGNES](scripts/presentation/vfx/auras.gd), un maillage réunit les arcs, les traits anticrénelés et les polygones nets des étoiles, des flammes et de l’éclair. La planche fournit seize tailles de référence. Le rayon et la trajectoire varient en continu. Les tours translucides et les autres motifs gardent le dessin direct, comme les icônes de choix. La disposition des étoiles de rang se recalcule au changement de rang ou de style. Les cinq étoiles d’harmonie suivent toujours le temps de simulation.

Après modification des [emblèmes](scripts/presentation/vfx/specialization.gd), des teintes ou du format de la planche, régénérer `assets/auras.png` hors jeu avec un affichage. Le test graphique compare les tours au dessin direct.

```sh
godot --minimized --audio-driver Dummy --script res://atelier_luma/auras.gd
godot --headless --import
tests/verifier.sh auras
godot --minimized --audio-driver Dummy --script res://tests/auras.gd
```

Le [suivi des modules](scripts/presentation/vfx/module_status.gd) lit les mêmes compteurs, marques et échéances pour les icônes de la carte et le bandeau de la tour sélectionnée. À chaque pas de combat, `ModuleEffects.track` évalue les conditions de voisinage sur les cibles à portée, y compris pendant la recharge. Le signal `MatchEvents.module_triggered` fournit les positions et le rayon des impacts ponctuels. Les [effets visuels](scripts/presentation/vfx/module_fx.gd) suivent `Simulation.time`. À la reprise, les effets durables se reconstruisent à partir de la partie enregistrée. Les éclats des coups passés ne sont pas rejoués.

Le [test de combat des modules](tests/modules_combat.gd) compare chaque modèle compatible avec et sans le module dans la même situation. Pour ajouter un module conditionnel, préparer dans `trial` les cibles et les tirs nécessaires à son déclenchement. Contrôler aussi le retour à l’état inactif si la condition dure plusieurs pas.

Le [test des synergies](tests/synergies.gd) exécute toutes les paires compatibles sur chaque modèle et ses spécialisations. Il vérifie les départs, les jauges et le décompte des éliminations. Dans le labo, **C** choisit un partenaire commun aux deux simulations. Son interrupteur rejoue les deux essais au même instant.

[Effets](scripts/presentation/map/effets.gd) relève la pose du canon, le recul et les cibles au signal `fired`. [Le rendu des attaques](scripts/presentation/vfx/attack_fx.gd) suit le temps de simulation et réduit l’intensité des éclats qui se superposent. Chaque [lot de particules](scripts/presentation/vfx/batch.gd) envoie au moteur un maillage par plan. La couleur des sommets transmet les paramètres du shader. Les champs au sol se dessinent sous les acteurs dans `Portee`. Les traînées, les particules et les éclats se dessinent devant les acteurs et sous les gains.

[Le suivi des vols](scripts/presentation/map/comete.gd) est commun à Comète et à l’Artillerie. Le projectile fournit la cible, la durée de vol et le rayon de l’impact. Chaque vol mémorise les positions traversées sur la carte à environ 120 échantillons par seconde de simulation. Quand la cible tourne, les points précédents restent en place. [Le rendu des projectiles](scripts/presentation/vfx/projectile_fx.gd) distingue le point d’impact en hauteur de la zone touchée au sol.

Le [shader du noyau](scripts/presentation/map/comete.gdshader) dessine la boule et sa couronne. Le [shader de la traînée](scripts/presentation/map/comete_sillage.gdshader) anime un ruban le long des positions enregistrées. La distance parcourue fixe la coordonnée longitudinale du ruban. Les couleurs des sommets transmettent l’âge local des flammes, le temps de vol, la variation et l’opacité. Les braises se détachent le long du trajet. Tous ces effets suivent l’horloge de la simulation, y compris en pause et à vitesse accélérée.

Au cinquième rang, Luciole et le Sniper gardent le tir du rang 4. Travail d’équipe colore le tir en rouge si la cible est affaiblie au départ. Pour Tableau de chasse, le signal `scored` colore en rouge le tir qui a obtenu l’élimination. Pour Empalement, seul le signal `detonation` sur la cible déclenche le tir puissant. Bombe magnétique garde l’impulsion du rang 4 entre les déclenchements de sa capacité et pendant son animation.

Les autres [tirs directs](scripts/presentation/vfx/rank_five/direct.gd), [projectiles](scripts/presentation/vfx/rank_five/flight.gd), [impulsions](scripts/presentation/vfx/rank_five/pulse.gd) et [souffles de Givre](scripts/presentation/map/givre.gd) utilisent des motifs procéduraux supplémentaires au rang 5. L’indice `RANG_CINQ` vaut 4, quel que soit le plafond de recherche actuel. Les [champs](scripts/presentation/vfx/rank_five/field.gdshader) et les [motifs de premier plan](scripts/presentation/vfx/rank_five/signature.gdshader) reçoivent leur forme par décalage des UV, leur progression et leur phase par la couleur des sommets. La couverture des zones voisines module leur opacité.

Le [labo des attaques](atelier_luma/labo_attaques.gd) instancie `carte.tscn` et une simulation locale. Ses cibles réutilisent les acteurs de Pom et de Perline. Les effets de déplacement, le tapis et le tir guidé utilisent une piste dédiée. Tableau de chasse remplace chaque cible éliminée. La Tour inhibitrice utilise une cible blessée qui se soigne et se régénère. La relecture reconstruit un tir isolé avec la même cible, y compris pour l’Artillerie. Le [scénario de test](tests/labo_attaques.gd) parcourt les 315 combinaisons de modèle, d’apparence et de rang, puis les 63 variantes de spécialisation supplémentaires. Il vérifie aussi que la touche **M** restitue la géométrie des effets après un aller-retour entre les rangs 4 et 5. Le labo reste dans `atelier_luma`, hors de l’export du jeu.

Le [labo des modules](atelier_luma/labo_modules.gd) lit les modèles compatibles dans `Research.MODULES`. [Chaque essai](atelier_luma/essai_module.gd) prépare les positions, les états initiaux, les renforts et les séquences de tirs. `Simulation.step` résout le combat au pas du jeu. Deux simulations locales, avec et sans le module étudié, fournissent à la [barre de lecture](atelier_luma/commandes_modules.gd) les périodes d’activité, les déclenchements et les écarts mesurés. Une troisième joue la scène choisie dans `MapView`. Un retour en arrière la reconstruit avec son historique de projectiles et de voyants. Le [test du labo](tests/labo_modules.gd) parcourt les couples du catalogue et vérifie aussi les commandes, les effets visibles, le témoin et la relecture.

### Tours modulaires

Chaque thème associe les dix tours à leurs ressources de base dans **Towers**. [SkinCollection](scripts/domain/skin_collection.gd) définit l’ordre des familles D, A, E, I, C, J, H. Le suffixe `_D` désigne **Les petits pilotes**, inclus par défaut. Les six autres familles coûtent 250 pièces chacune pour les neuf modèles visibles. Lors de la lecture du profil, les anciens identifiants du Bois, de Minuit et du Récif deviennent respectivement `_A`, `_E` et `_I` sur les mêmes modèles.

[GameSkin](scripts/presentation/style/game_skin.gd) charge les [variantes payantes](content/styles/tours_modulaires) à la demande. [MapView](scripts/presentation/map/map_view.gd) applique chaque sélection à une copie locale du dictionnaire des tours. Les acteurs, les aperçus de construction et les cartes du HUD partagent ces ressources. Les définitions de combat restent indépendantes des achats.

Les [63 planches de combat](assets/skins/tours_modulaires) du lot **LUMA 512** ont chacune une ressource de même nom. Les planches PNG sont importées avec compression sans perte (`compress/mode=0`) et mipmaps. Dès la deuxième image de jeu, [la préparation des planches](scripts/presentation/style/tower_rigs.gd) charge une ressource à la fois pour les tours disponibles ou réparables. Elle donne la priorité au modèle choisi ou survolé et conserve au plus neuf références pour les acteurs et les fantômes de construction. Un changement d’apparence remplace la référence concernée. Les marges des `AtlasTexture` restituent la cellule de 512 × 512 px, ancrée en (256, 436). [TowerSkin](scripts/presentation/style/tower_skin.gd) divise la largeur visible `width + rang × growth` par `profile_pixels` pour retrouver l’échelle des pièces. Le premier rang correspond à l’indice zéro.

Le [rendu](scripts/presentation/actors/tour.gd) superpose les pièces selon l’ordre de chaque pose. Les sept tireurs ont huit directions, de l’est au nord-est dans le sens horaire. Les vues SO, O et NO retournent toute la cellule. Les positions `origins` et les vecteurs `kicks` incluent déjà cette réflexion. Le mobile et sa lumière additive suivent le recul pendant 0,18 s. Les soutiens utilisent la pose fixe en jeu. Leurs vues sud et nord restent disponibles sur la planche.

Les tours IEM et inhibitrice émettent une onde depuis leur cœur. [Givre](content/styles/givre.tres) conserve le [souffle de glace](scripts/presentation/map/givre.gd) avec Neutralisation individuelle. Le [bloc de glace](scripts/presentation/vfx/rank_five/ice_block.gd) suit la créature gelée. Avec Ralentissement constant, les [rafales](scripts/presentation/vfx/rank_five/blizzard.gd) suivent le rayon de la tour. Les deux effets utilisent l’horloge de la simulation. L’import ignore le calque d’émission de Givre.

Pour renouveler les apparences, conserver les deux dossiers téléchargés hors du projet et exécuter ces commandes depuis sa racine. [L’importeur](atelier_luma/importer_tours.gd) lit les JSON de version 3 et le catalogue HD, copie les PNG, reconstruit les vignettes et enregistre les poses dans les ressources Godot. Les JSON et le script de démonstration du lot restent hors de l’export.

```sh
godot --headless --path . --script res://atelier_luma/importer_tours.gd -- "$HOME/Downloads/LUMA-Tours-512-Modulaires" "$HOME/Downloads/LUMA-Tours-HD 2"
godot --headless --path . --import
godot --headless --path . --script res://tests/visee.gd
```

Les PNG des serres mesurent 1 312 × 1 104 px. Le sprite `Acces/Sortie/Serre_01` est ancré sur la porte avec `centered = false` et un décalage de (−456, −920). Une échelle horizontale négative place la porte du bon côté du chemin. L’ombre est un sprite indépendant. Un changement de skin ne touche qu’à la texture.

**Outfits** référence les tenues du Guide et les [quatre serres](assets/skins/serres). `GameSkin.pilot_texture` utilise aussi les quinze WebP du [kit de pilotes](assets/pilotes/portrait.gd) pour le bandeau et la sélection du pilote. La [scène de prévisualisation](assets/pilotes/portrait.tscn) reste disponible dans l’éditeur.

[HudCanvas](scripts/presentation/hud/hud_canvas.gd) dessine les bandeaux et les menus dans le repère 1 920 × 1 080. Les [icônes](assets/hud) et la [police Nunito Bold](assets/Nunito.ttf) sont communes au combat, à la ville et à la boutique. Les portraits et les illustrations des tours proviennent du thème équipé. [HudLayout](scripts/presentation/hud/hud_layout.gd) partage les rectangles de commande entre le dessin et la gestion des entrées.

[SkinShop](scripts/presentation/hud/skin_shop.gd) utilise le repère du jeu de 1 920 × 1 080 pour le rendu et les zones actives de `HudLayout`. La sélection est mémorisée par groupe. La comparaison conserve le modèle de tour en changeant de collection. Quand un aperçu ou une confirmation est ouvert, seuls ses boutons sont actifs. [La galerie](scripts/presentation/hud/shop_gallery.gd) lit les prix, le solde et l’équipement de la session. `GameSession.select_skin` et `confirm_skin` gardent la responsabilité des achats et de la sauvegarde.

Dans l’onglet Tours, la liste des familles reste ancrée à gauche et la grille des neuf tours à droite. L’aperçu reste centré entre les deux panneaux quand l’écran change de format. La coche indique l’apparence équipée pour le modèle choisi. Le nom complet provient de `SkinCollection.FAMILIES`.

[Les fiches](scripts/presentation/hud/shop_art.gd), le catalogue et les cartes du HUD partagent [une planche de vignettes](assets/boutique/bleu_nuit/tours.webp) issue des portraits 512 px. Les cellules de 192 px suivent `CityState.ALL_TOWERS` en colonnes et `SkinCollection.FAMILIES` en lignes. Pour changer cet ordre, relancer l’import complet afin de mettre aussi à jour les régions des icônes.

[HudCanvas](scripts/presentation/hud/hud_canvas.gd) utilise les [portraits HD](assets/skins/tours_hd) pour les grandes images. Le dessin et le pied sont exprimés en coordonnées normalisées dans le carré source. Le carré projeté à l’écran détermine la résolution. Un portrait de 1 024 px avec mipmaps occupe environ 5,33 Mio en RGBA8. Au-delà de 1 024 pixels physiques, le portrait de 2 048 px prend le relais (16 Mio sans mipmaps). La boutique libère les portraits quand la sélection change ou à sa fermeture et en conserve au plus deux en comparaison.

Les autres onglets emploient les [30 portraits illustrés](assets/boutique/pilotes), les quatre PNG de la serre et les aperçus des bâtiments de `CityView`. La boutique charge les [décors et pictogrammes Bleu Nuit](assets/boutique/bleu_nuit) selon la famille et la tenue affichées.

Les listes et l’inventaire utilisent les niveaux réduits des portraits des pilotes. [Le cache des portraits](scripts/presentation/hud/pilot_pictures.gd) prépare les images HD une à une pendant la visite et conserve jusqu’à trois tenues. La sélection, la comparaison et l’agrandissement disposent de l’image originale dès leur premier dessin. Les 30 portraits WebP sont importés avec compression sans perte (`compress/mode=0`) et mipmaps. Si la sélection devance la prélecture, la boutique charge le portrait demandé immédiatement. La fermeture libère ces références. Les sprites du HUD et du prologue restent indépendants.

Après une modification des [sources des portraits](scripts/presentation/hud/menu_thumbnails.gd), des icônes de tours ou de `assets/recherche/hud/planet-icone.svg`, importer le projet puis régénérer [les vignettes](assets/boutique/vignettes.res) avec `godot --headless --script res://atelier_luma/vignettes.gd`. Cette ressource contient aussi les 63 silhouettes verrouillées de l’usine et la planète du laboratoire. Relancer l’import, puis `tests/verifier.sh vignettes galerie usine` avant export.

`SkinCollection.PILOTS` associe chaque tenue classique à un nom. Le Guide conserve ses identifiants historiques `pilote`, `pilote_lunaire` et `pilote_amanite`. Pour les autres pilotes, l’identifiant contient aussi le personnage, par exemple `pilote_zelie` et `pilote_zelie_lunaire`. Une tenue classique peut figurer dans `equipped` sans apparaître dans les achats. Tous les pilotes partagent un emplacement, indépendant de la serre.

Le portrait du HUD ouvre le menu `pilots`. `GameSession.select_pilot` accepte uniquement les identifiants de personnages et rétablit la dernière tenue du pilote choisi. Les achats restent dans le menu `skins`. La sauvegarde et le point de départ conservent le pilote actif et ses tenues mémorisées dans `pilot_outfits`. Au chargement, seules les tenues achetées pour le personnage correspondant sont retenues.

### Transitions entre les écrans

[ScreenTransition](scripts/presentation/hud/screen_transition.gd) suit les changements de menu et de sélection à chaque image. Le [shader](scripts/presentation/hud/screen_transition.gdshader) combine le dernier rendu avec la vue qui s’ouvre. La capture reste sur le GPU et disparaît à la fin du mouvement. Pour une transition entre deux niveaux, l’atlas transmet au nouveau niveau le cadre de la vignette choisie.

Les ouvertures lumineuses reprennent le rectangle, l’arrondi et l’ancrage du bouton dans `HudLayout.ButtonShape`. Au retour, le jeu recalcule sa position avec les marges actuelles. Les raccourcis clavier utilisent les mêmes contours.

En jeu, le volet de droite recouvre la carte. [TerrainCamera](scripts/presentation/map/terrain_camera.gd) réduit l’échelle de 5 % autour du centre de la vue et rétablit le cadrage du joueur à la fermeture.

Pendant la pause et le choix du pilote, le [filtre de pause](scripts/presentation/hud/pause_filter.gdshader) grise progressivement le terrain avant le dessin de l’interface. Les portraits et les commandes gardent leurs couleurs. Le filtre et [ExtendedSky](scripts/presentation/map/extended_sky.gd) partagent la progression `field_depth` pour synchroniser la désaturation avec la parallaxe du ciel, de la planète, des particules et des astéroïdes.

Pour ajouter un écran, choisis son mouvement dans `_navigate`. Pour les vues internes d’un même menu, expose la sélection dans `_details` et traite le changement dans `_browse`. Lance `godot --script res://tests/transitions.gd` pour vérifier les retours rapides, le changement de format et la continuité de la première image.

### Une carte

La carte est une scène Godot. Pour la campagne, partir d’une scène héritée de [ile.tscn](scenes/ile.tscn) et la relier à son niveau dans [le registre](scenes/campagne.tscn). Pour activer les modules dynamiques sur une seule carte, régler `relief_actif = true` et laisser `relief_precalcule` vide sur son nœud `Chemin`. Dans ce mode, [Petales](scenes/petales.tscn) montre la rivière, le pont de bois et la cascade et [Pont](scenes/pont.tscn) une faille à trois traversées. [Plaine](tests/plaine.tscn) illustre la version minimale avec un thème et un chemin simple.

**Proportions sur l’île.** La scène [ile.tscn](scenes/ile.tscn) fixe `echelle_tours` à 1,4 dans le repère du jeu. [MapView](scripts/presentation/map/map_view.gd) applique cette échelle aux tours et aux créatures pour conserver leurs proportions sur chaque île. Dans l’illustration de 1 920 × 1 080, le minimum de 0,50 leur garantit une largeur de 60 pixels pour Luciole et de 34 pixels pour Pom avant le cadrage et le zoom. Les socles libres gardent leur propre minimum de 0,335. Les aperçus, les clics, les barres de vie et les points de tir et d’impact suivent les dimensions des acteurs. La largeur des pistes et les distances de combat restent indépendantes du rendu.

Pour régler les accès dans la scène, diviser 0,365 pour `Acces/Entree` et 0,40 pour `Acces/Sortie` par l’échelle de la carte. Garder au minimum 1 en valeur absolue et conserver le signe horizontal correspondant à l’orientation de la porte. Vérifier le résultat avec `tests/verifier.sh escales zoom`.

**Les trois cratères, carte 3.** [Crateres](scenes/crateres.tscn) sépare l’horizon, le [relief](content/terrains/crateres.tres), les [jardins](scenes/jardins_crateres.tscn) et la piste. La scène de campagne utilise les textures fournies. Seuls les [mouvements de l’eau et des accessoires](scripts/presentation/map/crateres.gd) dépendent de l’horloge du décor. Une modification de tracé ou de socle masque ensemble le relief et les jardins.

Pour redessiner cette carte, lancer `atelier_luma/terrains/recompiler.sh essai crateres` avec Godot, Node.js et `@napi-rs/canvas` 0.1.100. Le [calcul](atelier_luma/terrains/crateres/calculer.cjs) lit les courbes et les socles de la scène, vérifie le dégagement des bassins et des accessoires et écrit dans `build/crateres/`. Les avancées de rive suivent les socles 19 et 20. Si une voie change, adapter les [terrasses](atelier_luma/terrains/crateres/hauteurs.cjs), les [bassins](atelier_luma/terrains/crateres/bassins.cjs) et les [motifs](atelier_luma/terrains/crateres/jardins.cjs) à la main. Relancer sans `essai` pour actualiser les quatre textures, la scène des jardins et la signature du relief.

**Relief précalculé de la carte 26.** [Remparts](scenes/remparts.tscn) conserve deux textures indépendantes. Si l’illustration de la piste est à jour et que [le terrain](content/terrains/remparts.tres) active `piste_encaissee`, `Chemin` confie le dessin de la piste à `Collines`. Celui-ci dessine la piste, puis le terrain ajouré dont les parois projettent leur ombre sur ses bords. Les socles, les portails et les personnages restent indépendants. Les shaders de fabrication restent dans `atelier_luma`, exclu de l’export.

Le précalcul se partage entre trois fichiers.

- [Reliefs](atelier_luma/terrains/reliefs.gd) mesure la distance aux courbes projetées et aux socles. Le [shader du sol](atelier_luma/terrains/sol.gdshader) creuse les voies, limite la hauteur des parois dans les passages étroits et dessine les ombres en double définition.
- [Citadelle](atelier_luma/terrains/biomes/citadelle.gd) définit le contour et la palette communs au biome. Pour essayer un autre biome, créer `biomes/<dossier de l’atlas>.gd` avec son propre contour et ses couleurs.
- [Remparts](atelier_luma/terrains/remparts.gd) définit sept crêtes dans `sculpter()`. Chaque `crete()` suit la lèvre d’une falaise de gauche à droite dans le repère du décor. Les points `Vector3(x, y, hauteur)` reviennent à hauteur nulle aux extrémités. Utiliser `ancre(id, dx, dy, hauteur)` pour suivre un socle et `au_pied()` pour placer un détail sous la dernière crête.

Depuis la racine du dépôt, avec Godot et un affichage graphique, commencer par un essai. Il écrit seulement `build/<scène>-essai.png` et signale les conflits. En l’absence de composition locale, l’essai utilise le sol du biome seul.

```sh
atelier_luma/terrains/recompiler.sh essai remparts
atelier_luma/terrains/recompiler.sh essai griffes
# Actualiser le terrain de la carte 26 et vérifier la campagne
atelier_luma/terrains/recompiler.sh remparts
```

Pour intégrer une autre carte, créer `atelier_luma/terrains/<scène>.gd` héritant du biome et composer ses crêtes. Le précalcul définitif exige cette composition. Il vérifie les appuis des socles et l’ouverture des voies avant de remplacer le PNG. Conserver la texture, son fichier d’import avec mipmaps et la ressource `content/terrains/<scène>.tres`. Affecter celle-ci à `Chemin.relief_precalcule`, activer `relief_actif` sur la carte et vérifier le rendu en préparation et en combat.

Après déplacement d’une courbe ou d’un socle, le jeu masque le terrain périmé et `tests/cartographie.gd` le signale. Vérifier les ancrages et relancer le précalcul. Si le tracé a changé, régénérer aussi l’illustration de la piste et sa `signature_illustration` pour retrouver les ombres sur les bords. En attendant, le jeu dessine le tracé courant par-dessus le sol.

Pour comparer avec le visuel d’origine, utiliser `relief=non`. Pour retrouver l’essai de lave et son pont dynamique, vider `Chemin.relief_precalcule` en mémoire en conservant `relief_actif = true`, comme dans [escales.gd](tests/escales.gd).

| Élément | Comment le composer |
| --- | --- |
| Fond et végétation | Garder le centre de l’île libre pour les trajets. Ajouter les accessoires indépendants sous `Decor`. Régler la zone et l’intensité du relief de fond dans `Decor/Ile/Collines`. |
| Accessoires mobiles | Attacher [Ancrage](scripts/presentation/map/terrain/ancrage.gd) à un sprite ou un groupe directement sous `Decor`. Choisir une cible parmi `socle` ou `portail` par identifiant, ou `lit` par référence à une ressource de la carte. Sur une courbe, `fraction` choisit la position de 0 à 1 et `decalage` les distances le long et en travers du tracé. Une fraction négative suit la cascade. `degagement` réserve un rayon autour du pivot pour la vérification des pistes et des socles. Voir les deux azalées et la lanterne près de l’eau dans [Petales](scenes/petales.tscn). |
| Chemin | Définir les Bézier en coordonnées du dessin 1 920 × 1 080. Choisir `profil`, `graine` et `profondeur`. La largeur de piste est en unités de combat. La simulation copie la géométrie au démarrage, relancer le niveau pour jouer une modification. |
| Portails | Donner à chaque voie un `identifiant` unique et stable, y compris au portail principal. La propriété `ouverture` détermine la première vague active. `Acces/Entree` et `Acces/Sortie` suivent les extrémités. |
| Socles | Instancier [socle.tscn](scenes/socle.tscn) sous `Socles`. Sur les îles, diviser la position du dessin par l’échelle de la carte pour obtenir la position locale du socle. Le nom du nœud sert d’identifiant par défaut. En cas de renommage, renseigner l’ancien nom dans `identifiant`. Garder l’ordre pour le clavier et les anciennes sauvegardes. Une texture `fondation` reste visible sous la tour. |
| Terrasses | Instancier [terrasse.tscn](scenes/terrasse.tscn) directement sous `Decor`. Renseigner `supports = PackedStringArray("Socle_11", "Socle_12")` pour une plateforme qui suit ces deux repères. Ajuster `rayon`, `hauteur` et `graine`. Pour une pièce fixe, laisser `supports` vide et donner un polygone local à `contour`. La texture `sommet` est facultative. |
| Eau, lave et faille | Ajouter une ressource [Cours](scripts/presentation/map/terrain/cours.gd) à `Chemin.cours`. Définir sa courbe et sa largeur en coordonnées du dessin, sa matière et son ouvrage. `appui` prolonge chaque bout du pont sur la rive. `chute` place une cascade en fraction du parcours. Un `tablier` personnalisé se dessine de gauche à droite avec un fond transparent. |

#### Vérifier une composition

Depuis la racine du jeu, enregistrer la première mesure avant la retouche. Après une modification visuelle, comparer la campagne ou les numéros concernés à cette référence.

```sh
godot --headless --path . --script res://tests/cartographie.gd -- rapport=res://build/avant.json
godot --headless --path . --script res://tests/cartographie.gd -- comparer=res://build/avant.json rapport=res://build/apres.json
godot --headless --path . --script res://tests/terrains.gd
godot --headless --path . --script res://tests/escales.gd
```

[Cartographie](tests/cartographie.gd) lit les numéros de l’atlas. Sans sélection, elle mesure toute la campagne. Pour un rééquilibrage voulu, comparer les deux rapports pour chaque niveau et relancer les tests des portails, de la reprise et des biomes. La couverture indiquée est une estimation par pas de quatre unités au sol avec la portée de Luciole au rang 1. Le [contrôle géométrique](scripts/presentation/map/terrain/controle.gd) signale notamment un pont trop oblique, une voie longeant une rive sans pont, un support absent ou une terrasse traversée par un tracé. Déplacer la courbe du lit ou ajuster la pièce concernée pour résoudre un conflit de décor.

Les captures utilisent un affichage graphique et une session temporaire sans accès au profil. Par défaut, elles suivent le choix de chaque scène. Les options `relief=oui` et `relief=non` permettent de tester les deux rendus en mémoire. Examiner les raccords, les silhouettes, la visibilité des signes + et la lecture des flèches. Les accessoires peints peuvent masquer une partie du jeu malgré un contrôle géométrique réussi.

```sh
godot --path . --minimized --audio-driver Dummy --script res://tests/cartographie.gd -- 16 21 26 captures=res://build/cartes
godot --path . --minimized --audio-driver Dummy --script res://tests/cartographie.gd -- 16 21 26 relief=oui captures=res://build/reliefs-test
godot --path . --minimized --audio-driver Dummy --script res://tests/cartographie.gd -- 21 mode=terrain captures=res://build/terrain
godot --path . --minimized --audio-driver Dummy --script res://tests/cartographie.gd -- 21 mode=combat captures=res://build/combat
```

Sur les 30 cartes, `MapView.bind` anime `Acces/Entree/Portail_01` si le sprite utilise `portail.webp` sans matériau personnalisé. [Portail](scripts/presentation/map/portail.gd) et son [shader](scripts/presentation/map/portail.gdshader) partagent la géométrie de l’ouverture et une boucle de huit secondes. L’animation suit le temps d’affichage, se fige dans les menus et s’atténue pendant les vagues. Chaque aperçu de l’atlas est produit avec son propre matériau.

Les particules de chaque portail ouvert et celles de [Brise](scripts/presentation/map/brise.gd) utilisent chacune un [maillage indexé](scripts/presentation/vfx/plan_atlas.gd) dans l’ordre du dessin original. Après modification des [formes](scripts/presentation/vfx/formes.gd), du dégradé de lumière ou des étoiles, régénérer `assets/particules.png` hors jeu avec un affichage. Les particules utilisent le filtrage linéaire pour conserver leur anticrénelage aux petites tailles. Les étiquettes des accès fermés gardent le filtre de la carte.

```sh
godot --minimized --audio-driver Dummy --script res://atelier_luma/particules.gd
godot --headless --import
tests/verifier.sh particules
godot --minimized --audio-driver Dummy --script res://tests/particules.gd
godot --minimized --audio-driver Dummy --script res://tests/etincelles.gd
```

### Une tour ou un nouveau comportement

1. Duplique une ressource de [content/towers](content/towers). Renseigne **Id**, le nom affiché, le libellé et le résumé. Chaque `TowerRank` décrit le prix de ce rang, les dégâts, la portée et la période entre deux tirs.
2. Choisis l’attaque. `DirectAttack` frappe la cible prioritaire. `PulseAttack` frappe toutes les cibles proches et applique **Slow** pendant **Duration**. `SplashAttack` lance un projectile vers la cible prioritaire et utilise le rayon **Blast** du rang.
3. Ajoute la référence au catalogue **Towers** du niveau. Dans le dictionnaire **Towers** du thème, associe son identifiant à une ressource `TowerSkin`. Une apparence existante peut être réutilisée.
4. [TowerList](scripts/presentation/hud/tower_list.gd) affiche jusqu’à trois cartes côte à côte. À partir de quatre tours, la rangée défile entre la première et la dernière position. [HudLayout](scripts/presentation/hud/hud_layout.gd) borne le décalage et utilise les indices du catalogue pour le dessin et les clics. Les touches **1 à 9** choisissent directement les neuf premières tours du catalogue, même hors du cadre.

Pour un comportement inédit, hérite de [TowerAttack](scripts/domain/attacks/tower_attack.gd). Implémente `fire` et, si nécessaire, `supports` pour valider les rangs. Redéfinis `is_direct` si le tir suit les règles d’attraction et d’impact des coups directs. Transmets la puissance reçue dans `fire` à `ModuleImpact.apply` pour préserver les effets équipés, les protections et les récompenses sur chaque tir. [Le test DoubleHit](tests/extensions.gd) montre une attaque personnalisée. Une attaque partagée ne doit pas mémoriser l’état d’une tour particulière.

### Priorités de ciblage

La recherche **Ciblage** (`ARM_05`) dépend de **Mécanique d’armement** (`ARM_01`). Sa fiche affiche ce prérequis sans lister les tours. `TowerState.can_target` indique si l’attaque vise un ennemi. `can_configure_targeting` exige aussi que le Centre soit réparé et Ciblage acquis. Tant que le réglage est verrouillé, la session applique `FIRST` et désactive la priorité stratégique facultative. Elle conserve les préférences du profil et les réapplique aux tours en place dès l’achat.

[Combat](scripts/domain/combat.gd) choisit une cible à chaque pas de simulation parmi les ennemis vivants à portée. Le choix utilise la distance parcourue, la distance au sol de la tour à la créature ou les PV restants en valeur brute. La progression sur le chemin départage les égalités. `TowerState.target` fournit le repère visuel de la tour sélectionnée. Un projectile conserve la cible transmise à son lancement. Pour une attaque de zone sans cible principale, redéfinis `uses_target()` comme dans [PulseAttack](scripts/domain/attacks/pulse.gd).

Pour classer une espèce comme stratégique, coche **Strategic** dans sa ressource `Species`. La campagne la coche notamment pour les soutiens, les voleurs et les cibles destructibles des boss. Un Aimantin ou un Bouchon dont le champ est actif attire les tirs directs avant les autres priorités. Quand `TowerState.prioritize_strategic` est actif, `Combat._preferred` compare d’abord le statut stratégique puis le mode de la tour. Le même mode sert donc à départager plusieurs cibles stratégiques ou à choisir une cible ordinaire en leur absence. Pour Neutralisation individuelle, `TowerState.strategic_priority_fixed` impose cette priorité dès la spécialisation, y compris à la reprise d’une ancienne partie. Seul le mode de départage est configurable.

`GameSession.select_priority` et `toggle_strategic` modifient immédiatement la tour sélectionnée. Sur demande, `apply_priority_to_model` copie les deux réglages sur toutes les tours de même `TowerDefinition.id`. Les tours de départ et les nouvelles constructions en héritent. Les clés `collection/ciblage` et `collection/ciblage_strategique` de `user://citadelle.cfg` conservent les modes par modèle et les modèles avec priorité stratégique. Une défaite conserve ces préférences. Une nouvelle partie les efface. Le test [ciblage.gd](tests/ciblage.gd) utilise des espèces fictives pour vérifier les combinaisons.

### Une créature

Duplique une ressource de [content/species](content/species), choisis un identifiant unique, puis ajuste la vie, la vitesse, le butin et les cœurs retirés à la serre. **Boss** déclenche l’annonce et l’affichage prioritaire. **Scale HP** et **Slow Factor** règlent séparément la progression de la vie et la sensibilité aux ralentissements. Référence la nouvelle espèce dans un groupe et associe son identifiant à un `CreatureSkin` dans **Creatures** du thème.

**Charge Factor** vaut 1 par défaut. Une valeur supérieure multiplie la vitesse à partir de la moitié des points de vie, avant application du ralentissement. [Mycélios](content/species/mycelios.tres) utilise 1,4. Le signal `charged` déclenche le son et l’annonce au franchissement du seuil. Sa [variante de charge](content/styles/mycelios.tres) apparaît sur la carte et sur le portrait de la vague. Umbro utilise son propre seuil de 25 % après la phase de régénération.

### Un style graphique

Duplique [orbital.tres](content/styles/orbital.tres) et affecte la copie au **Skin** de la carte. Le thème regroupe la police, la palette des boutons, les images partagées, les apparences et les scènes des acteurs. Les [profils de terrain](content/terrains) colorent les pistes et les talus de la campagne. Le thème règle la surbrillance des socles et la piste des cartes simples. Les images du décor restent sur les sprites de la carte. Le tracé, les effets et le dessin de l’interface sont dans [map](scripts/presentation/map) et [hud](scripts/presentation/hud).

- Une tour peut avoir une base unique ou plusieurs bases selon son rang. Si elle possède une tête orientable, fournis huit vues dans l’ordre est, sud-est, sud, sud-ouest, ouest, nord-ouest, nord et nord-est. L’aperçu partage les calculs de pose du jeu.
- Les [80 WebP du bestiaire](assets/bestiaire) conservent leurs pivots. **Variants** associe un état à une texture de même canevas. Pour une créature, seule l’image **Right** est indispensable. Sans **Left**, le sprite est retourné. Sans **Hit**, un éclair de couleur remplace la pose de réaction.
- Pour une autre technique de rendu, remplace **Tower Scene** ou **Creature Scene** par une scène `Node2D` qui implémente `configure` et `actualiser` comme les [acteurs fournis](scripts/presentation/actors).

## Vérifier une modification

Les [commandes de test et d’export](LISEZ-MOI.md#vérifier-et-empaqueter) sont à lancer après l’import des ressources. Le test du jardin fige l’équilibrage actuel. Une nouvelle carte peut avoir son propre scénario sur le modèle de [tests/extensions.gd](tests/extensions.gd).
