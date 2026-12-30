# Epic Games Store

L’[exporteur](../exporter.py) installe le [client Epic Online Services](client.gd) et le [service de jeu](achievements.gd) uniquement dans la copie `store_epic`. Il vérifie l’empreinte de [EOSG 3.1.0](https://github.com/3ddelano/epic-online-services-godot/releases/tag/3.1.0), le PCK, les bibliothèques et la séparation des magasins. Le projet de travail reste utilisable sans SDK.

## Client Epic

1. Dans le Developer Portal du produit, relever le produit, le sandbox et le déploiement correspondant à la version à livrer. Associer le client de jeu à l’application Epic Account Services avec la permission **Basic Profile**. Vérifier la liaison entre l’artefact du lanceur et le bon environnement.
2. Pour un premier essai, le modèle [GameClient w/ Unlock Achievements](https://dev.epicgames.com/docs/epic-online-services/player-and-game-data/achievements-interface/achievements-guide/set-up-achievements) permet les déblocages directs. Pour la production, limiter la politique aux opérations du joueur connecté, y compris la lecture des définitions et succès, le déblocage, la [lecture et l’envoi de ses statistiques](https://dev.epicgames.com/docs/epic-online-services/player-and-game-data/stats-interface/stats-guide/set-up-stats).
3. Copier [client.example.json](client.example.json) hors du dépôt sous le nom `luma-client.json`. Compléter les six champs pour le déploiement choisi. Le PCK embarque ces paramètres et un joueur peut les lire. Utiliser exclusivement les identifiants du client de jeu distribuable. Garder hors du jeu tout identifiant de serveur, d’administration ou de BuildPatchTool.
4. Exporter depuis la racine du dépôt. Remplacer le chemin par celui de la copie locale.

```sh
python3 distribution/exporter.py epic windows --epic-config /chemin/prive/luma-client.json
python3 distribution/exporter.py epic macos --epic-config /chemin/prive/luma-client.json
```

Le téléchargement automatique peut être remplacé par `--eosg <archive-all.zip>`. Livrer le dossier complet de la cible. Sans configuration, le script signale une version de développement qui sait charger la partie du lanceur. La connexion EOS reste désactivée.

Le [lanceur](launcher.gd) fournit l’identifiant Epic et un [code d’échange à usage unique](https://dev.epicgames.com/docs/web-api-ref/authentication). Le jeu choisit le dossier du compte avant le menu. EOS Auth vérifie l’identité avant que [Connect](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/connect-interface/connect-guide/log-in-with-an-epic-games-account) obtienne le Product User ID, en créant le profil de jeu au premier accès. Le client renouvelle la connexion à l’expiration du jeton. L’échec de la connexion laisse la partie jouable. Les prochains lancements depuis la bibliothèque permettent le rattrapage. Ne jamais enregistrer les arguments complets de lancement dans un rapport.

## Sauvegardes Cloud

Activer [Cloud Saves](https://dev.epicgames.com/docs/epic-games-store/services/cloud-save) dans le Developer Portal. Dans les emplacements PC et Mac, viser le dossier du compte indiqué ci-dessous. Conserver la variable `{EpicID}` du lanceur. Vérifier les chemins résolus sur une installation de test.

| Système | Chemin attendu du dossier |
| --- | --- |
| Windows | `%APPDATA%/LUMA-Epic/{EpicID}/` dans **Roaming** |
| macOS | `~/Library/Application Support/LUMA-Epic/{EpicID}/` |

Sur Windows, si la racine **AppData** proposée pointe vers **Local**, partir du profil utilisateur et ajouter `AppData/Roaming/LUMA-Epic/{EpicID}`. Dans **Files to Sync**, inclure uniquement `citadelle.cfg`, avec un quota conseillé de 10 Mio. Ce fichier rassemble la campagne, la reprise et les compteurs du compte. Laisser `reglages.cfg`, les fichiers temporaires, les caches et les copies d’import en local. Le lanceur gère la synchronisation et les conflits. Aucune clé de chiffrement Player Data Storage n’est nécessaire.

- Sans identifiant Epic valide, la sauvegarde reste dans `LUMA-Epic/citadelle.cfg`, hors du Cloud. Sans réseau, un identifiant valide conserve son propre dossier.
- Pour migrer une partie, déposer une **copie** de l’ancien profil sous le nom `import.cfg` dans le dossier du compte avant la création de sa première partie. Le jeu importe la progression et renomme la copie `importe.cfg`. Une sauvegarde existante est prioritaire. L’historique individuel d’un autre compte et ses réglages sont exclus de la copie.
- La cible Linux produit un exécutable avec EOSG. Les fonctions liées au lanceur officiel sont à valider sur Windows et Mac. Sans lanceur, le jeu fonctionne localement.

## Succès et statistiques

Générer le catalogue à partir des définitions et des médailles du jeu. Un affichage est nécessaire pour les PNG et le ZIP. En mode `--headless`, le script génère les CSV seuls.

```sh
godot --headless --import
godot --windowed --resolution 256x256 --audio-driver Dummy --script res://distribution/epic/catalogue.gd -- build/epic-online-services
```

1. Exporter une sauvegarde de la configuration existante. Dans **Game Services → Achievements**, utiliser [Bulk Import](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/tools/bulk-importer-exporter-tool) sur le déploiement de développement avec `LUMA-Epic.zip`. Vérifier les modifications proposées avant validation.
2. Contrôler les 72 succès dont 6 secrets, les textes français par défaut et pour `fr`, les 144 icônes de 256 × 256 et les 9 statistiques. Le [catalogue](definitions.gd) convertit les clés locales en camelCase. Laisser les seuils vides. Les règles du jeu déclenchent directement les succès.
3. [Lier les succès à l’Epic Games Store](https://dev.epicgames.com/docs/epic-games-store/services/epic-achievements/achievements-setup). Le fichier séparé `LUMA-Epic-XP.csv` propose 1 000 XP. Les médailles locales bronze, argent et or valent respectivement 5, 10 et 35 XP, sauf **Perfection astrale** qui vaut 125 XP. Les rangs de la boutique dépendent de ses propres seuils. Valider ces points avant publication, car Epic fige la liaison et les XP au passage en Live.

Les statistiques reprennent les [neuf mesures individuelles](../README.md#statistiques-steam-individuelles). Chaque écriture transmet le total absolu du joueur à sa propre statistique **MAX**. Un réessai ne double donc pas le total. Les compteurs et identifiants de cartes parfaites persistent après **Nouvelle partie**. Les maxima connus priment sur les anciens profils. Deux historiques joués hors ligne en parallèle ne sont pas additionnés. Aucun classement ni total mondial n’est demandé.

Les succès et statistiques ont des requêtes indépendantes. Les changements de compteurs partent avec les nouveaux succès, en fin de partie, toutes les deux minutes ou à la fermeture. Le jeu accorde au SDK jusqu’à 350 ms de traitement à la fermeture puis s’appuie sur la sauvegarde pour le rattrapage.

## Overlay et validation

L’[overlay EOS](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/eos-overlay-overview) est disponible sous Windows. Le lanceur Epic l’installe. Le client active la prise en charge expérimentale d’OpenGL pour le rendu de compatibilité de LUMA. EOS propose quatre coins de notification. Le coin inférieur gauche laisse accessibles les commandes de vague à droite. EOS ne propose pas le décalage en pixels de Steam.

Le [signal de saisie exclusive](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/social-overlay/sdk-integration) déclenche la pause de Niveau. Une simple notification laisse la vague avancer. Vérifier avec **Maj + F3** en combat, depuis une pause manuelle et après perte du focus. Tester les préférences de jeu et de son en arrière-plan. Sur macOS et Linux, le client désactive l’overlay. Sur Mac, la signature de développement [autorise le chargement des bibliothèques natives](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html). Signer les bibliothèques et l’application avec le Developer ID de distribution et contrôler la notarisation avant livraison.

Sur un compte de test, lancer depuis la bibliothèque, gagner un succès et terminer une carte. Vérifier le succès EOS, sa liaison à la boutique et les compteurs dans le portail. Recharger la victoire puis refaire la carte après **Nouvelle partie**. Vérifier la reprise d’une vague sur une seconde machine, les options locales, le retour en ligne et l’isolation avec un autre compte. Les scénarios automatisés utilisent un client simulé.
