# Développer LUMA

[Le niveau du jardin](scenes/niveau_01.tscn) réunit deux éléments indépendants. La **carte** fournit le chemin, les socles, leur occupation initiale, le décor et le thème. La **définition du niveau** fournit les règles, les vagues et le catalogue des tours. Plusieurs niveaux peuvent partager une carte ou réutiliser les mêmes espèces.

## Organisation

| Emplacement | Responsabilité |
| --- | --- |
| [scripts/domain](scripts/domain) | Simulation, géométrie au sol, transactions, attaques, progression et résultat. |
| [scripts/domain/definitions](scripts/domain/definitions) | Types des ressources de jeu. Les instances éditables se trouvent dans [content](content). |
| [scripts/application/game_session.gd](scripts/application/game_session.gd) | Commandes du joueur, sélection, confirmation de vente, pause, vitesse et pas fixe de 1/60 s. |
| [scripts/presentation](scripts/presentation) | Entrées Godot, affichage de la carte, acteurs, effets, son, interface et menus. |
| [scripts/infrastructure/preferences.gd](scripts/infrastructure/preferences.gd) | Lecture et écriture de la configuration locale. |
| [scripts/niveau.gd](scripts/niveau.gd) | Assemblage des dépendances de la scène, validation et branchement des signaux. |

Le domaine utilise les types de données de Godot, notamment `Resource`, `Vector2` et `Curve2D`. Il peut tourner sans arbre de scènes, son, textures ou fichiers de préférences. La présentation lit les états et écoute les [signaux de la partie](scripts/domain/match_events.gd). Une animation ne déclenche jamais les dégâts.

Les ressources chargées sont partagées. Garde les compteurs, points de vie et temps de recharge dans les objets de la partie. Chaque redémarrage crée une nouvelle `Simulation`, ses tours, ses créatures et ses calendriers de vagues.

## Ajouter du contenu dans l’éditeur

### Un niveau

1. Duplique [content/levels/jardin.tres](content/levels/jardin.tres) ou crée une ressource `LevelDefinition`. Donne-lui un **id** stable et unique, un numéro et un titre. Le champ `number` fixe la position dans l’atlas. Le champ `id` sert de clé de sauvegarde dans `user://citadelle.cfg`. Conserve-le quand tu déplaces un niveau. Le bois des lanternes, désormais en position 7, conserve par exemple `niveau_5`. Les douze nouvelles cartes ont des clés tirées de leur nom de scène, comme `niveau_huit`.
2. Règle la vie, le budget et la revente. Ordonne les références dans **Towers**. Les tours déjà posées sur la carte doivent y figurer.
3. Pour la campagne, choisis le **Roster** du biome. Pour écrire les vagues à la main, laisse **Roster** vide. Dans **Waves**, chaque `WaveDefinition` contient des groupes `SpawnGroup`. Choisis une ressource **Species**, la quantité, l’intervalle entre deux apparitions et le délai avant le groupe. L’intervalle suit aussi la dernière créature. **Power** multiplie les points de vie des espèces qui l’acceptent. **Reward** est le bonus d’or ajouté au butin de la vague en cas de réussite.
4. Crée une scène héritée de [scenes/campagne.tscn](scenes/campagne.tscn) pour la campagne ou de [scenes/niveau.tscn](scenes/niveau.tscn) pour un niveau indépendant. Ajoute une instance de carte puis affecte le nœud à **Carte** et la ressource à **Level** sur la racine. Enregistre et lance avec **F6**. [niveau_01.tscn](scenes/niveau_01.tscn) donne un exemple complet.
5. Dans **Destinations** de la scène de campagne, associe le numéro du niveau au chemin de sa scène. Ce registre est partagé entre les 30 niveaux. Le menu de pause donne accès au registre entier par l’atlas. Les écrans de résultat affichent aussi deux raccourcis vers les cartes voisines.

Une modification d’une tour ou d’une espèce externe est visible dans tous les niveaux qui la référencent. Duplique aussi cette ressource si le changement doit rester local.

### Cartes et bestiaire

À la première ouverture, [MapAtlas](scripts/presentation/hud/map_atlas.gd) centre le niveau en cours dans une rangée horizontale triée par numéro, dans la limite des deux extrémités. Le décalage continu détermine le dessin, la partie cliquable de chaque carte et la position du curseur de la barre de défilement. Les flèches latérales avancent d’une carte. Après un glissement, le bestiaire conserve sa fiche tant que le centre de la carte sélectionnée reste visible.

Chaque aperçu utilise un `SubViewport` actualisé sur changement de skin. [La scène de niveau](scripts/niveau.gd) charge les ressources des deux cartes voisines en arrière-plan et prépare leurs aperçus quand la rangée est immobile. Seul le nœud de carte de chaque autre niveau entre dans l’arbre. Les aperçus éloignés sont libérés dès qu’ils quittent la zone visible et ses deux voisines. Un clic sur une planète ou **Maj + ← →** cale la rangée sur le premier des cinq niveaux du biome. Les trois aperçus visibles dépendent de `VISIBLE_CARDS`, le regroupement et le compteur de `MAPS_PER_BIOME`. Les étoiles viennent des records enregistrés par identifiant de niveau.

[Bestiary](scripts/domain/bestiary.gd) parcourt les groupes de chaque vague et cumule les effectifs par espèce, même pour plusieurs groupes de la même espèce dans une vague. Le calcul des points de vie utilise `Species.health_at`, comme la simulation. Le portrait correspond à **Right** dans le thème de la carte. Pour modifier le conseil, édite **Guide** dans la [ressource de l’espèce](content/species) sur deux lignes au maximum. **Role**, **Rule**, **Strategy** et **Alternative** fournissent le rôle et la fiche détaillée. Le dictionnaire **Portraits** de chaque apparence permet de feuilleter les poses et renforts dans l’atlas.

### Les îles de la Citadelle

Les [30 niveaux](content/levels) sont répartis en [six biomes](content/biomes). Chaque ressource [BiomeRoster](scripts/domain/definitions/biome_roster.gd) contient les quatre espèces puis le boss dans l’ordre de découverte. Le numéro de carte définit les espèces accessibles. Les cartes 1 à 4 commencent par l’espèce à découvrir. Sur la cinquième, le seul boss arrive dans la douzième vague. Le calendrier produit des ressources propres à la carte, communes à la simulation et au bestiaire. Les identifiants de sauvegarde restent indépendants de cet ordre.

[MobState](scripts/domain/mob_state.gd) conserve les états et les temps de recharge d’une créature. [Encounters](scripts/domain/encounters.gd) gère les champs, les soins et les renforts. Les deux valeurs **Shortcut** du Huit et du Croissant donnent les fractions de longueur de la piste au départ et à l’arrivée du saut unique de Sautille. Les wagons et les bourgeons gardent une référence à leur chef. Les deux fleurs de Duolys partagent les mêmes PV et ne comptent que pour une seule entrée.

`WaveRun.reinforcements` suit les renforts réels sans modifier la liste des apparitions programmées. Les passagers d’un véhicule détruit apparaissent après la résolution des impacts du pas de simulation. Une vague se termine quand son compteur est complet et le chemin vide, y compris les voleurs qui repartent vers le portail.

Chaque terrain hérite de [ile.tscn](scenes/ile.tscn). Les [illustrations](assets/atlas) sont locales. Chaque biome fournit une île, une planète et un socle. Le détail du décor, les accessoires et le tracé dépendent de la carte. La planète et les particules suivent l’horloge du jeu.

La racine applique le facteur `kpad` de l’atlas aux acteurs et aux socles. **Decor** et **Chemin** appliquent son inverse pour conserver le cadre 1 920 × 1 080. [TerrainCamera](scripts/presentation/map/terrain_camera.gd) multiplie l’échelle initiale par le zoom. Les coordonnées de simulation et le HUD restent stables. Sur les îles issues du premier atlas, les deux ajustements de position en pixels du cadre concernent le socle 08 des Aiguilles d’or (884, 278) et le 06 du Pont de givre (966, 632).

**Chemin → Illustration** affiche le tracé et les flèches du SVG. La `Curve2D` reprend ses points et ses poignées de Bézier pour le combat. Pour modifier le parcours à la main, vide **Illustration** afin d’activer le dessin dynamique de [chemin.gd](scripts/presentation/map/chemin.gd). [Portee](scripts/presentation/map/portee.gd) échantillonne la trajectoire de la simulation pour surligner les portions à portée de tir.

Les six cartes à croisements activent `Portee.guider_avant_depart`. Avant la première vague, les chevrons suivent `GroundPath.sample` avec le temps de simulation. Une pause fige les chevrons et le cercle de portée prend la priorité sur eux. Le test `escales.gd` échantillonne la route tous les quatre pixels de sol et vérifie que le dessin de la piste couvre chaque point.

### Ville

[La scène de la ville](ville/ville.tscn) se superpose à la carte en cours. `GameSession.can_visit_city` autorise les préparatifs et les résultats. Pendant une vague, ouvrir la pause conserve l’état `wave` et le verrouillage de la ville. La session contrôle l’accès à l’écran et vérifie à nouveau cet état avant la réparation.

[CityState](scripts/domain/city_state.gd) lit les cinq îles et leurs 44 lieux dans [archipel.tres](ville/archipel/archipel.tres). La clé `collection/ville` de `user://citadelle.cfg` contient les identifiants des lieux réparés. La méthode `build` vérifie la découverte de l’île et l’état du lieu avant de débiter `coutOr`. Après chaque réparation ou relecture, `_rebuild` parcourt le plan dans l’ordre des escales. Elle vérifie les prérequis `needs`, ignore les doublons et recalcule le revenu `orParVague` et le bonheur. Les 75 points des lieux et les cinq bonus de 5 déterminent l’une des six expressions de la planète.

`income_per_wave` additionne le revenu des lieux (`site_income`) et le bonus de bonheur (`happiness_income`). Chaque seuil de `HAPPINESS_THRESHOLDS` atteint ou dépassé ajoute `GOLD_PER_THRESHOLD` pièces par vague réussie. Les seuils de 25, 50, 75 et 100 points sont indépendants des expressions de la planète. Le calcul se fait à partir des réparations, y compris au chargement du profil et après une défaite. Seule la fin d’une vague réussie déclenche le versement.

[CityView](ville/ville.gd) gère les contrôles de la ville, les fiches et le bilan. [La carte](ville/archipel/carte.gd) associe au même lieu son bâtiment, ses accessoires et ses habitants. Elle superpose les deux états du terrain selon la proportion de lieux restaurés. Le dessin suit les profondeurs du plan. La sélection parcourt les mêmes éléments dans l’ordre inverse, en testant leur transparence. [Le moteur de rendu](ville/archipel/illustrations.gd) crée les textures à la résolution de l’écran et découpe les gros plans du sol en tuiles. Le zoom de la partie reste indépendant.

Pour actualiser les 216 SVG ou le plan, modifie le dossier du pack contenant `archipel.json` et `svg/`, puis lance [le script de compilation](ville/archipel/recompiler.gd) depuis la racine du jeu.

```sh
godot --headless --path . --script res://ville/archipel/recompiler.gd -- "/chemin/vers/LUMA-Sprites-PC"
```

Le script vérifie les dessins et crée `ville/archipel/archipel-nouveau.tres`. Après vérification, remplace `archipel.tres` par cette ressource et relance les tests de la ville. Le jeu exporté embarque le plan et les SVG. Le dossier du pack peut rester à l’extérieur du projet.

Après réparation, le signal `batiment_clique` permet à [LevelControls](scripts/presentation/level_controls.gd) d’ouvrir le menu de chaque bâtiment stratégique selon `GameSession.CITY_MENUS`. Le Centre correspond à `port-13`, l’Usine à `port-10` et le Laboratoire à `port-14`. L’Atelier des modules ouvre le menu `workshop`. Il conserve l’identifiant `port-8`, le coût, le bonheur et le revenu de l’ancienne Résidence des ateliers pour reprendre les réparations enregistrées.

[Research](scripts/domain/research.gd) définit les 21 recherches techniques, les 10 études génétiques, les 65 modules et les 10 modèles de tours. Mécanique d’armement coûte 1 or et permet de réparer l’Usine. Luciole est disponible sans recherche. Les menus `tech`, `lab` et `workshop` partagent [ResearchTree](scripts/presentation/hud/research_tree.gd). La session vérifie le bâtiment, puis `Research.learn` valide les prérequis et débite le portefeuille une seule fois. La réinitialisation du Centre conserve les études génétiques et les modules.

`GameSession` suit les signaux `spawned` et `killed`. Dans `collection/eliminations`, zéro indique une rencontre et le compteur plafonne au seuil demandé. Les observations persistent après une défaite. `LevelCheckpoint` restaure le solde et les achats enregistrés sous `collection/recherches`, `collection/genetique` et `collection/modules`. Aucun module ne modifie encore le combat.

`CityState.STRATEGIC` associe chaque bâtiment stratégique à son lieu. `HudLayout.CITY_TABS` définit l’ordre des quatre bâtiments dans la boutique et dans **Mes skins**. Chaque entrée de `SkinCollection.VARIANTS` associée à un bâtiment propose Lagon, Canopée et Éclipse. Par exemple, `atelier_lagon` utilise le dessin `skins.lagon` de `port-8`. Le prix commun des douze variantes est `SkinCollection.BUILDING_PRICE`. Le choix reste enregistré même si le lieu est en ruine. La boutique et les menus utilisent les mêmes dessins que la carte.

Les [illustrations du Centre](assets/recherche/centre) regroupent les médaillons, les icônes de recherche et le décor de l’atelier. La [fiche de droite](scripts/presentation/hud/research_sheet.gd) remonte les prérequis de chaque modèle dans les trois domaines et ne compte qu’une fois les étapes communes. Le suivi et l’historique de navigation restent locaux au Centre.

Le catalogue et l’usine partagent les prérequis de `Research.TOWERS` et les portraits de `HudCanvas`. `CityState.FACTORY_TOWERS` ordonne les dix fiches indépendamment des tours définies par le niveau. Luciole est disponible dès le départ. Pour les neuf autres modèles, `CityState.needs_research` vérifie la présence du Centre et les études manquantes avant l’achat.

`CityState.owns_model` donne l’état d’acquisition, y compris pour les sept modèles hors combat. `PLAYABLE_TOWERS` limite les améliorations et la pose à Luciole, Givre et Comète parmi les modèles du catalogue. Le bandeau et `TowerShop.build` consultent `can_build_tower` avant la sélection et la construction. Les tours supplémentaires propres à un niveau personnalisé conservent leurs règles.

[FactoryList](scripts/presentation/hud/factory_list.gd) affiche deux fiches à la fois dans le cadre `Menus/Usine`. Elle partage avec le bandeau de jeu le défilement horizontal de [CardRow](scripts/presentation/hud/card_row.gd). Chaque liste garde sa propre position. `HudLayout.arrange_factory` réserve les actions d’achat et d’amélioration aux fiches entièrement visibles. Dès qu’un glissement commence, `LevelControls` annule le clic associé.

La clé `collection/usine` associe les modèles achetés à leurs paliers de portée, de cadence et de niveau maximal. Une entrée vide indique un modèle acheté sans améliorations. Luciole reçoit une entrée lors du premier palier. Les achats et les améliorations restent acquis après une réinitialisation des recherches. Les skins restent indépendants des déblocages.

Les trois [définitions de tour](content/towers) contiennent chacune cinq rangs. Les méthodes de `CityState` calculent la portée, la période de tir et le plafond à partir des paliers du profil. La portée de base est multipliée par le coefficient de portée et la période de base divisée par le coefficient de cadence. [TowerState](scripts/domain/tower_state.gd) consulte ces valeurs au moment du tir et de l’amélioration. L’aperçu au sol et l’effet de Givre reprennent la même portée. Les ressources partagées restent intactes. La revente rembourse uniquement les dépenses sur le socle.

### Progression et boutique

[GoldWallet](scripts/domain/gold_wallet.gd) conserve le solde unique. [GameSession](scripts/application/game_session.gd) réutilise la même instance lors d’une relance et la transmet au niveau suivant. La simulation et [TowerShop](scripts/domain/tower_shop.gd) partagent cette instance avec [SkinCollection](scripts/domain/skin_collection.gd) pour les achats. Un nouveau profil commence à 0. Le montant `start_gold` sert aux simulations lancées sans profil et sans portefeuille.

`MobState.loot` applique le butin de l’espèce aux ennemis programmés et le fixe à zéro pour les renforts. Les vols débitent immédiatement le solde et le revenu de vague. La mort du porteur restitue la somme une seule fois. À la fin de chaque vague réussie, boss compris, `Simulation._end_wave()` verse le bonus `WaveDefinition.reward` et `CityState.income_per_wave`. Le montant de la ville est figé dans `WaveRun.city_income` avant les signaux de fin de vague ou de victoire. `WaveRun.income` inclut tous les gains. Le bilan additionne les versements réels sur la carte.

Les emplacements de chaque carte gardent la valeur par défaut `libre` de `BuildSlot.depart`. Seul le jardin définit `fallback_tower` avec l’identifiant `luciole`. Si tous les socles sont libres et que le solde est inférieur au prix de chaque tour, `TowerShop.build_cost` ramène son prix à zéro. L’interface et la construction utilisent le même prix. La revente se calcule sur la somme réellement payée.

[Preferences](scripts/infrastructure/preferences.gd) enregistre dans `user://citadelle.cfg` l’or, les skins possédés et les choix actifs. En l’absence de ce profil, la campagne démarre avec les valeurs par défaut, sans reprise de progression ni de réglages. Les anciens fichiers `user://archipel.cfg` et `user://jardin.cfg` restent intacts. Les achats, les ventes, les changements d’apparence, les fins de vague et les interruptions de partie déclenchent la sauvegarde. Les records sont propres à chaque niveau. Après confirmation de **Nouvelle partie**, `reset_progress()` efface la collection et les records, écrit explicitement un solde nul et préserve les options audio. Le jeu recharge la scène initiale.

À chaque démarrage, `GameSession.start` prend un [instantané de la progression](scripts/application/level_checkpoint.gd) en mémoire, une fois le solde initial déterminé. La copie inclut les recherches du Centre et les paliers imbriqués de l’usine. Seule la perte du dernier cœur restaure cet état dans les objets partagés, avant la sauvegarde du profil. La carte et l’atlas réappliquent les apparences. Le décompte de `RETRY_DELAY` secondes avance uniquement sur le bilan de défaite. À son terme, le signal `started` relie la nouvelle simulation à la scène. Les changements de carte, la relance volontaire et la victoire gardent la progression courante.

[Comète](scripts/presentation/map/comete.gd) suit les tirs dont le thème porte l’effet `comet`. Le projectile fournit la cible, la durée de vol et le rayon de l’impact. Chaque vol mémorise les positions traversées sur la carte à environ 120 échantillons par seconde de simulation. Quand la cible tourne, les points précédents restent en place.

Le [shader du noyau](scripts/presentation/map/comete.gdshader) dessine la boule et sa couronne. Le [shader de la traînée](scripts/presentation/map/comete_sillage.gdshader) anime un ruban le long des positions enregistrées. La distance parcourue fixe la coordonnée longitudinale du ruban. Les couleurs des sommets transmettent l’âge local des flammes, le temps de vol, la variation et l’opacité. Les braises se détachent le long du trajet. Tous ces effets suivent l’horloge de la simulation, y compris en pause et à vitesse accélérée.

La [tour de Givre classique](content/styles/givre.tres) utilise une région de la planche du Centre pour sa base et son icône.

Les thèmes fournissent les tours classiques dans **Towers**. **Forest** conserve les identifiants historiques des achats du bois (`luciole`, `givre`, `comete`). **Midnight** et **Reef** ajoutent respectivement les suffixes `_minuit` et `_recif`. La boutique utilise les noms et l’ordre de `GameSkin.tower_collections()` pour créer ses onglets. Pour chaque tour, `SkinCollection.current` renvoie l’achat équipé ou une chaîne vide pour le classique. [MapView](scripts/presentation/map/map_view.gd) applique cette sélection sur une copie locale du dictionnaire des tours. Les sprites, les aperçus de construction et les cartes du HUD lisent les mêmes ressources. Les définitions de combat restent indépendantes des achats.

Les ressources de [Jardin de minuit](content/styles/minuit) et de [Récif enchanté](content/styles/recif) conservent leurs illustrations de 1 024 × 1 024 pixels en boutique et dans les aperçus de placement. Pour Luciole et Comète, le socle est une région du PNG original. La tête reprend les huit vues de la collection du bois. Les shaders de [Belle-de-nuit](scripts/presentation/actors/belle_de_nuit.gdshader), de [Perle du lagon](scripts/presentation/actors/perle.gdshader) et des [deux Comètes](scripts/presentation/actors/comete.gdshader) adaptent les couleurs et les motifs. La [lentille](scripts/presentation/actors/lentille.gdshaderinc) de Perle du lagon, Éclipse et Nautile est prélevée dans le PNG du skin.

Pour chacune des huit apparences de Luciole et Comète, `head_lenses` situe la lentille dans chaque vue en coordonnées relatives, à partir de l’est et dans le sens horaire. `TowerSkin.shot_origin` projette ce point à la taille du rang actuel. Chaque tête garde la direction du tir (`shot_aim`) pendant l’éclat, puis suit la cible courante (`aim`). Le départ du laser suit le recul de la tête. Les projectiles de Comète conservent leur point de lancement.

Les PNG des serres mesurent 1 312 × 1 104 px. Le sprite `Acces/Sortie/Serre_01` est ancré sur la porte avec `centered = false` et un décalage de (−456, −920). Une échelle horizontale négative place la porte du bon côté du chemin. L’ombre est un sprite indépendant. Un changement de skin ne touche qu’à la texture.

**Outfits** référence les tenues du Guide et les [quatre serres](assets/skins/serres). `GameSkin.pilot_texture` utilise aussi les quinze WebP du [kit de pilotes](assets/pilotes/portrait.gd) pour le bandeau et la sélection du pilote. La [scène de prévisualisation](assets/pilotes/portrait.tscn) reste disponible dans l’éditeur.

[HudCanvas](scripts/presentation/hud/hud_canvas.gd) dessine les bandeaux et les menus dans le repère 1 920 × 1 080. Les [icônes](assets/hud) et la [police Nunito Bold](assets/Nunito.ttf) sont communes au combat, à la ville et à la boutique. Les portraits et les illustrations des tours proviennent du thème équipé. [HudLayout](scripts/presentation/hud/hud_layout.gd) partage les rectangles de commande entre le dessin et la gestion des entrées.

[SkinShop](scripts/presentation/hud/skin_shop.gd) utilise le repère du jeu de 1 920 × 1 080 pour le rendu et les zones actives de `HudLayout`. La sélection est mémorisée par groupe. La comparaison conserve le modèle de tour en changeant de collection. Quand un aperçu ou une confirmation est ouvert, seuls ses boutons sont actifs. [La galerie](scripts/presentation/hud/shop_gallery.gd) lit les prix, le solde et l’équipement de la session. `GameSession.select_skin` et `confirm_skin` gardent la responsabilité des achats et de la sauvegarde.

[Le dessin des fiches](scripts/presentation/hud/shop_art.gd) utilise les [18 portraits illustrés](assets/boutique/pilotes) et les [trois WebP du bois](assets/boutique/illustrations) et les quatre PNG de la serre. Les tours de Jardin de minuit et Récif enchanté ont des décors séparés. Les aperçus des bâtiments proviennent de `CityView`. Les [décors et pictogrammes Bleu Nuit](assets/boutique/bleu_nuit) sont locaux. La boutique charge le fond correspondant à la collection ou à la tenue affichée.

Pour les tours du bois, [Illustration](scripts/presentation/style/illustration.gd) construit une `MeshTexture` au chargement. Les contours et le cadre sont exprimés en pixels du WebP. Les [ressources du bois](assets/bois) réutilisent les découpes par symétrie pour la pose sud-ouest et par superposition pour la croissance des cristaux de Givre. Sur Luciole et Comète, les poses sud-est et sud-ouest affichent les couleurs de la fiche. Le [shader du bois](scripts/presentation/actors/bois.gdshader) harmonise les six autres orientations avec ces deux poses.

`SkinCollection.PILOTS` associe chaque tenue classique à un nom. Le Guide conserve ses identifiants historiques `pilote`, `pilote_lunaire` et `pilote_amanite`. Pour les autres pilotes, l’identifiant contient aussi le personnage, par exemple `pilote_zelie` et `pilote_zelie_lunaire`. Une tenue classique peut figurer dans `equipped` sans apparaître dans les achats. Tous les pilotes partagent un emplacement, indépendant de la serre.

Le portrait du HUD ouvre le menu `pilots`. `GameSession.select_pilot` accepte uniquement les identifiants de personnages et rétablit la dernière tenue du pilote choisi. Les achats restent dans le menu `skins`. La sauvegarde et le point de départ conservent le pilote actif et ses tenues mémorisées dans `pilot_outfits`. Au chargement, seules les tenues achetées pour le personnage correspondant sont retenues.

### Une carte

1. Crée une scène héritée de [scenes/carte.tscn](scenes/carte.tscn). Choisis un **Skin**, par exemple [orbital.tres](content/styles/orbital.tres).
2. Sur **Chemin**, crée une `Curve2D` avec au moins deux points distincts. **Projection Y** est partagée par les déplacements, les portées et les zones d’effet. Si tu ajoutes les nœuds `Acces/Entree` et `Acces/Sortie`, ils suivront les extrémités.
3. Sous **Socles**, instancie [scenes/socle.tscn](scenes/socle.tscn) pour chaque emplacement. Règle **Depart** et **Orientation**. Leur ordre détermine les indices et la navigation au clavier.
4. Place le décor derrière le chemin ou devant les effets selon le résultat voulu. Les calques **Portee**, **Acteurs** et **Effets** sont fournis par la scène de base. La parallaxe du jardin est facultative.

Une [carte minimale](tests/plaine.tscn) sert au test des extensions. La simulation reçoit une copie de la géométrie au démarrage. Pour tester une modification de la carte, relance la scène du niveau.

Sur les 30 cartes, `MapView.bind` anime `Acces/Entree/Portail_01` si le sprite utilise `portail.webp` sans matériau personnalisé. [Portail](scripts/presentation/map/portail.gd) et son [shader](scripts/presentation/map/portail.gdshader) partagent la géométrie de l’ouverture et une boucle de huit secondes. L’animation suit le temps d’affichage, se fige dans les menus et s’atténue pendant les vagues. Chaque aperçu de l’atlas a son propre matériau.

### Une tour ou un nouveau comportement

1. Duplique une ressource de [content/towers](content/towers). Renseigne **Id**, le nom affiché, le libellé et le résumé. Chaque `TowerRank` décrit le prix de ce rang, les dégâts, la portée et la période entre deux tirs.
2. Choisis l’attaque. `DirectAttack` frappe la cible prioritaire. `PulseAttack` frappe toutes les cibles proches et applique **Slow** pendant **Duration**. `SplashAttack` lance un projectile vers la cible prioritaire et utilise le rayon **Blast** du rang.
3. Ajoute la référence au catalogue **Towers** du niveau. Dans le dictionnaire **Towers** du thème, associe son identifiant à une ressource `TowerSkin`. Une apparence existante peut être réutilisée.
4. [TowerList](scripts/presentation/hud/tower_list.gd) affiche jusqu’à trois cartes côte à côte. À partir de quatre tours, la rangée défile entre la première et la dernière position. [HudLayout](scripts/presentation/hud/hud_layout.gd) borne le décalage et utilise les indices du catalogue pour le dessin et les clics. Les touches **1 à 9** choisissent directement les neuf premières tours du catalogue, même hors du cadre.

Pour un comportement inédit, hérite de [TowerAttack](scripts/domain/attacks/tower_attack.gd). Implémente `fire` et, si nécessaire, `supports` pour valider les rangs. Utilise `combat.hit` pour préserver les récompenses et les événements de mort. [Le test DoubleHit](tests/extensions.gd) montre une attaque personnalisée. Une attaque partagée ne doit pas mémoriser l’état d’une tour particulière.

### Priorités de ciblage

La recherche **Ciblage** (`ARM_05`) dépend de **Mécanique d’armement** (`ARM_01`). Sa fiche affiche ce prérequis sans lister les tours. `TowerState.can_target` indique si l’attaque vise un ennemi. `can_configure_targeting` exige aussi que le Centre soit réparé et Ciblage acquis. Tant que le réglage est verrouillé, la session applique `FIRST` et désactive la priorité stratégique. Elle conserve les préférences du profil et les réapplique aux tours en place dès l’achat.

[Combat](scripts/domain/combat.gd) choisit une cible à chaque pas de simulation parmi les ennemis vivants à portée. Le choix utilise la distance parcourue, la distance au sol de la tour à la créature ou les PV restants en valeur brute. La progression sur le chemin départage les égalités. `TowerState.target` fournit le repère visuel de la tour sélectionnée. Un projectile conserve la cible transmise à son lancement. Pour une attaque de zone sans cible principale, redéfinis `uses_target()` comme dans [PulseAttack](scripts/domain/attacks/pulse.gd).

Pour classer une espèce comme stratégique, coche **Strategic** dans sa ressource `Species`. La campagne la coche notamment pour les soutiens, les voleurs et les cibles destructibles des boss. Un Aimantin actif attire les tirs directs avant les autres priorités. Quand `TowerState.prioritize_strategic` est actif, `Combat._preferred` compare d’abord le statut stratégique puis le mode de la tour. Le même mode sert donc à départager plusieurs cibles stratégiques ou à choisir une cible ordinaire en leur absence.

`GameSession.select_priority` et `toggle_strategic` modifient immédiatement la tour sélectionnée. Sur demande, `apply_priority_to_model` copie les deux réglages sur toutes les tours de même `TowerDefinition.id`. Les tours de départ et les nouvelles constructions en héritent. Les clés `collection/ciblage` et `collection/ciblage_strategique` de `user://citadelle.cfg` conservent les modes par modèle et les modèles avec priorité stratégique. Une défaite conserve ces préférences. Une nouvelle partie les efface. Le test [ciblage.gd](tests/ciblage.gd) utilise des espèces fictives pour vérifier les combinaisons.

### Une créature

Duplique une ressource de [content/species](content/species), choisis un identifiant unique, puis ajuste la vie, la vitesse, le butin et les cœurs retirés à la serre. **Boss** déclenche l’annonce et l’affichage prioritaire. **Scale HP** et **Slow Factor** règlent séparément la progression de la vie et la sensibilité aux ralentissements. Référence la nouvelle espèce dans un groupe et associe son identifiant à un `CreatureSkin` dans **Creatures** du thème.

**Charge Factor** vaut 1 par défaut. Une valeur supérieure multiplie la vitesse à partir de la moitié des points de vie, avant application du ralentissement. [Mycélios](content/species/mycelios.tres) utilise 1,4. Le signal `charged` déclenche le son et l’annonce au franchissement du seuil. Sa [variante de charge](content/styles/mycelios.tres) apparaît sur la carte et sur le portrait de la vague. Umbro utilise son propre seuil de 25 % après la phase de régénération.

### Un style graphique

Duplique [orbital.tres](content/styles/orbital.tres) et affecte la copie au **Skin** de la carte. Le thème regroupe la police, la palette des boutons, les images partagées, les apparences et les scènes des acteurs. Dans **Chemin et socles**, ajuste les bords, le dégradé et les marquages de la piste ainsi que la surbrillance des socles. Les images du décor restent sur les sprites de la carte. Le tracé, les effets et le dessin de l’interface sont dans [map](scripts/presentation/map) et [hud](scripts/presentation/hud).

- Une tour peut avoir une base unique ou plusieurs bases selon son rang. Si elle possède une tête orientable, fournis huit vues dans l’ordre est, sud-est, sud, sud-ouest, ouest, nord-ouest, nord et nord-est. L’aperçu partage les calculs de pose du jeu.
- Les [60 WebP du bestiaire](assets/bestiaire) conservent leurs pivots. **Variants** associe un état à une texture de même canevas. Pour une créature, seule l’image **Right** est indispensable. Sans **Left**, le sprite est retourné. Sans **Hit**, un éclair de couleur remplace la pose de réaction.
- Pour une autre technique de rendu, remplace **Tower Scene** ou **Creature Scene** par une scène `Node2D` qui implémente `configure` et `actualiser` comme les [acteurs fournis](scripts/presentation/actors).

## Vérifier une modification

Les [commandes de test et d’export](LISEZ-MOI.md#vérifier-et-empaqueter) sont à lancer après l’import des ressources. Le test du jardin fige l’équilibrage actuel. Une nouvelle carte peut avoir son propre scénario sur le modèle de [tests/extensions.gd](tests/extensions.gd).
