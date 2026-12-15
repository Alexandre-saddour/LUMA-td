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

1. Duplique [content/levels/jardin.tres](content/levels/jardin.tres) ou crée une ressource `LevelDefinition`. Donne-lui un **id** stable et unique, un numéro et un titre. Le record du jardin utilise toujours `niveau_1` dans `user://jardin.cfg`.
2. Règle la vie, le budget et la revente. Ordonne les références dans **Towers**. Les tours déjà posées sur la carte doivent y figurer.
3. Dans **Waves**, chaque `WaveDefinition` contient des groupes `SpawnGroup`. Choisis une ressource **Species**, la quantité, l’intervalle entre deux apparitions et le délai avant le groupe. L’intervalle suit aussi la dernière créature. **Power** multiplie les points de vie des espèces qui l’acceptent. **Reward** est le bonus de fin de vague.
4. Crée une scène héritée de [scenes/niveau.tscn](scenes/niveau.tscn). Ajoute une instance de carte puis affecte le nœud à **Carte** et la ressource à **Level** sur la racine. Enregistre et lance avec **F6**. [niveau_01.tscn](scenes/niveau_01.tscn) donne un exemple complet.

Une modification d’une tour ou d’une espèce externe est visible dans tous les niveaux qui la référencent. Duplique aussi cette ressource si le changement doit rester local.

### Une carte

1. Crée une scène héritée de [scenes/carte.tscn](scenes/carte.tscn). Choisis un **Skin**, par exemple [orbital.tres](content/styles/orbital.tres).
2. Sur **Chemin**, crée une `Curve2D` avec au moins deux points distincts. **Projection Y** est partagée par les déplacements, les portées et les zones d’effet. Si tu ajoutes les nœuds `Acces/Entree` et `Acces/Sortie`, ils suivront les extrémités.
3. Sous **Socles**, instancie [scenes/socle.tscn](scenes/socle.tscn) pour chaque emplacement. Règle **Depart** et **Orientation**. Leur ordre détermine les indices et la navigation au clavier.
4. Place le décor derrière le chemin ou devant les effets selon le résultat voulu. Les calques **Portee**, **Acteurs** et **Effets** sont fournis par la scène de base. La parallaxe du jardin est facultative.

Une [carte minimale](tests/plaine.tscn) sert au test des extensions. La simulation reçoit une copie de la géométrie au démarrage. Pour tester une modification de la carte, relance la scène du niveau.

### Une tour ou un nouveau comportement

1. Duplique une ressource de [content/towers](content/towers). Renseigne **Id**, le nom affiché, le libellé et le résumé. Chaque `TowerRank` décrit le prix de ce rang, les dégâts, la portée et la période entre deux tirs.
2. Choisis l’attaque. `DirectAttack` frappe la cible la plus avancée. `PulseAttack` frappe toutes les cibles proches et applique **Slow** pendant **Duration**. `SplashAttack` lance un projectile et utilise le rayon **Blast** du rang.
3. Ajoute la référence au catalogue **Towers** du niveau. Dans le dictionnaire **Towers** du thème, associe son identifiant à une ressource `TowerSkin`. Une apparence existante peut être réutilisée.
4. À partir de quatre tours, les cartes et l’aide se répartissent en pages de trois. Clique sur le bouton de page ou utilise **Tab**. Les touches **1 à 9** choisissent directement les neuf premières tours du catalogue.

Pour un comportement inédit, hérite de [TowerAttack](scripts/domain/attacks/tower_attack.gd). Implémente `fire` et, si nécessaire, `supports` pour valider les rangs. Utilise `combat.hit` pour préserver les récompenses et les événements de mort. [Le test DoubleHit](tests/extensions.gd) montre une attaque personnalisée. Une attaque partagée ne doit pas mémoriser l’état d’une tour particulière.

### Une créature

Duplique une ressource de [content/species](content/species), choisis un identifiant unique, puis ajuste la vie, la vitesse, le butin et les cœurs retirés à la serre. **Boss** déclenche l’annonce et l’affichage prioritaire. **Scale HP** et **Slow Factor** règlent séparément la progression de la vie et la sensibilité aux ralentissements. Référence la nouvelle espèce dans un groupe et associe son identifiant à un `CreatureSkin` dans **Creatures** du thème.

### Un style graphique

Duplique [orbital.tres](content/styles/orbital.tres) et affecte la copie au **Skin** de la carte. Le thème regroupe la police, la palette des boutons, les images partagées, les apparences et les scènes des acteurs. Dans **Chemin et socles**, ajuste les bords, le dégradé et les marquages de la piste ainsi que la surbrillance des socles. Les images du décor restent sur les sprites de la carte. Le tracé, les effets et le dessin de l’interface sont dans [map](scripts/presentation/map) et [hud](scripts/presentation/hud).

- Une tour peut avoir une base unique ou plusieurs bases selon son rang. Si elle possède une tête orientable, fournis huit vues dans l’ordre est, sud-est, sud, sud-ouest, ouest, nord-ouest, nord et nord-est. L’aperçu partage les calculs de pose du jeu.
- Pour une créature, seule l’image **Right** est indispensable. Sans **Left**, le sprite est retourné. Sans **Hit**, un éclair de couleur remplace la pose de réaction.
- Pour une autre technique de rendu, remplace **Tower Scene** ou **Creature Scene** par une scène `Node2D` qui implémente `configure` et `actualiser` comme les [acteurs fournis](scripts/presentation/actors).

## Vérifier une modification

Les [commandes de test et d’export](LISEZ-MOI.md#vérifier-et-empaqueter) sont à lancer après l’import des ressources. Le test du jardin fige l’équilibrage actuel. Une nouvelle carte peut avoir son propre scénario sur le modèle de [tests/extensions.gd](tests/extensions.gd).
