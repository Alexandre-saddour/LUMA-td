# Distribuer LUMA

## Choisir un magasin et une plateforme

Utiliser Python 3.9 ou supérieur, Godot 4.7.2 Standard et les modèles d'export correspondants. Depuis la racine du dépôt, lancer la commande de la version souhaitée.

```sh
python3 distribution/exporter.py steam windows
python3 distribution/exporter.py epic windows --epic-config /chemin/prive/luma-client.json
python3 distribution/exporter.py standard linux
```

Le deuxième argument accepte `windows` et `linux` en x86-64, et `macos` en universel. Chaque commande livre un dossier distinct sous `build/<magasin>/<plateforme>`. Utiliser `--output <nouveau-dossier>` pour conserver plusieurs versions. Livrer tout le dossier, y compris les bibliothèques et la licence éventuelles. Sur Mac, l'identifiant local `game.luma.desktop` et la signature de développement sont à adapter pour la publication.

| Version | Balise Godot | Succès | Sauvegarde | Statistiques de compte |
| --- | --- | --- | --- | --- |
| `steam` | `store_steam` | Locaux et Steamworks | Steam Auto-Cloud par compte | Steam Stats individuelles |
| `epic` | `store_epic` | Locaux et Epic Online Services | Cloud du lanceur Epic par compte | EOS Stats individuelles |
| `standard`, éditeur et préréglage direct `LUMA` | Aucune | Locaux | Locale | Aucune |

Le [script d'export](exporter.py) copie les sources de jeu dans un projet temporaire, dérive un préréglage du [préréglage LUMA](../export_presets.cfg) et vérifie le PCK et les bibliothèques avant de remettre le dossier. Le répertoire `distribution` reste hors de l'import Godot grâce à `.gdignore`. Chaque copie reçoit uniquement le fournisseur de son magasin et son extension, [GodotSteam 4.24](https://godotengine.org/asset-library/asset/2445) ou [EOSG 3.1.0](https://github.com/3ddelano/epic-online-services-godot/releases/tag/3.1.0). Garder ces extensions hors du projet de travail.

- La variable `GODOT` permet d'indiquer le chemin de l'exécutable Godot. Le script accepte aussi les modèles officiels décompressés dans `build/export_templates/4.7.2.stable/` à la place d'une installation globale.
- Pour exporter Steam hors ligne, passer `--godotsteam <archive.zip>` avec [l'archive épinglée](https://codeberg.org/godotsteam/godotsteam/archive/363010b702c34a454178c80ead87f45127608460.zip). Son empreinte SHA-256 est contrôlée, comme pour le téléchargement automatique.
- Pour Epic, suivre la [configuration du client, du Cloud, des succès et de l’overlay](epic/README.md). L’option `--eosg <archive.zip>` accepte l’archive **all** de la version épinglée. Sans `--epic-config`, l’export permet de tester les sauvegardes mais les services EOS restent inactifs.

## Configurer Steam Cloud

Le build Steam utilise [Steam Auto-Cloud](https://partner.steamgames.com/doc/features/cloud). Le client télécharge la partie avant le lancement et synchronise les changements à la fermeture du jeu. Il gère les conflits. Le jeu écrit la sauvegarde localement par remplacement atomique.

Dans **Steamworks → Steam Cloud Settings**, définir les quotas par utilisateur. Pour cette sauvegarde unique, on propose **10 485 760 octets** et **1 fichier**. Enregistrer pour accéder à la section **Steam Auto-Cloud**. Créer une seule règle avec les valeurs suivantes.

| Champ | Valeur |
| --- | --- |
| Root | `WinAppDataRoaming` |
| Subdirectory | `LUMA-Steam/{64BitSteamID}` |
| Pattern | `citadelle.cfg` |
| OS Restriction | `[Cross-Platform]` |
| Recursive | Désactivé |

Ajouter ces deux **Root Overrides** à la même règle. Laisser **Add/Replace Path** vide et **Replace Path** désactivé pour conserver le sous-dossier et partager une même partie.

| Original Root | OS | New Root |
| --- | --- | --- |
| `WinAppDataRoaming` | Linux | `LinuxXdgDataHome` |
| `WinAppDataRoaming` | macOS | `MacAppSupport` |

Conserver `{64BitSteamID}` tel quel dans Steamworks. Vérifier l’aperçu des trois chemins, enregistrer et publier la configuration. Laisser **Dynamic Cloud Sync** désactivé, le jeu relit le profil au démarrage. Ne pas ajouter de deuxième règle ou de filtre `*.cfg`.

### Contenu et anciens profils

L’export Steam fixe le [dossier Godot](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html) à `LUMA-Steam`, sous `%APPDATA%` sur Windows, `$XDG_DATA_HOME` (par défaut `~/.local/share`) sur Linux et `~/Library/Application Support` sur macOS. Le [service Steam](steam/cloud.gd) choisit le sous-dossier numérique du compte dès l’initialisation, avant le menu.

- `<SteamID64>/citadelle.cfg` contient la campagne, la ville, les skins, le portefeuille, les records, les succès du profil et la partie en cours. **Nouvelle partie** remplace cette progression et conserve la section `statistiques` du compte. Ce changement se propage aux autres machines.
- `<SteamID64>/reglages.cfg` reste local, y compris le son, l’affichage, le mode arrière-plan, Skip story et les options Admin. Les fichiers temporaires et les copies d’import restent aussi locaux.
- En mode hors ligne ou Cloud désactivé, le compte identifié garde son dossier. Sans identité Steam, le jeu utilise `LUMA-Steam/citadelle.cfg`, hors synchronisation. Epic utilise sa propre racine `LUMA-Epic` et la version standard garde son profil Godot.

Pour reprendre une ancienne partie locale, lancer une fois avec le compte voulu, quitter puis **copier** son ancien `citadelle.cfg` sous le nom `import.cfg` dans le dossier numérique du compte. Au lancement suivant, l’import ne s’effectue qu’en l’absence de `citadelle.cfg` et de `importe.cfg`. Seule la progression est reprise. La copie traitée est renommée `importe.cfg`. Le jeu laisse l’original intact et donne priorité à toute partie déjà téléchargée.

### Recette avec le client Steam

1. Sur une première machine, lancer depuis la bibliothèque, commencer une vague et quitter. Attendre la fin de la synchronisation.
2. Sur un autre système avec le même compte, vérifier **Continuer**, la carte, les tours, l’or et la reprise de la vague. Changer les options audio et vidéo, avancer et quitter. Vérifier sur la première machine que la partie a avancé et que ses réglages sont restés locaux.
3. Vérifier le retour en ligne après une partie hors connexion, puis l’isolation avec un second compte. Tester la réinitialisation sur un profil de test. Pour diagnostiquer les règles, consulter le [guide de test Valve](https://partner.steamgames.com/doc/features/cloud).

## Configurer les succès Steamworks

Après l'import du projet, générer les fichiers à partir du [catalogue](../scripts/domain/definitions/achievement_catalog.gd) et des illustrations utilisées dans la collection du jeu.

```sh
godot --headless --import
godot --windowed --resolution 256x256 --audio-driver Dummy --script res://distribution/steam/catalogue.gd -- build/steamworks
```

Le dernier argument peut être suivi de l'AppID pour préfixer les deux noms de fichiers CSV. En mode `--headless`, le script produit seulement les CSV. Avec un affichage, il produit aussi les PNG de 256 × 256 et une planche de contrôle `build/steamworks-apercu.png` hors du dossier d'import.

1. Dans **Stats & Achievements → Achievements → Bulk Import/Export**, configurer le français. Les fichiers de localisation reprennent la langue actuelle du jeu.
2. Déposer les deux CSV et tous les fichiers `*_ACHIEVED.png` de `build/steamworks/`. Activer **Automatically generate unachieved icons** pour les variantes verrouillées.
3. Vérifier les changements proposés, notamment les 72 API Names sensibles à la casse, les six succès secrets et la permission `Client`. Les compteurs et les seuils restent dans le jeu. Conserver les éventuels succès extérieurs au catalogue.
4. Enregistrer et publier la configuration dans Steamworks, puis cocher **Steam Achievements** dans les fonctionnalités de la fiche du jeu. Voir le [guide d'import Valve](https://partner.steamgames.com/doc/features/achievements/ach_guide).

Le [client Steam fournit l'AppID au lancement](https://partner.steamgames.com/doc/sdk/api). Pour un essai hors bibliothèque avec un compte habilité et Steam ouvert, placer temporairement `steam_appid.txt` contenant uniquement l'AppID du jeu dans le répertoire de travail de l'exécutable. Exclure ce fichier du dépôt Steam.

## Statistiques Steam individuelles

Dans [Steamworks → Stats & Achievements → Stats](https://partner.steamgames.com/doc/features/achievements/stats_guide), créer les neuf entrées du [service Steam Stats](steam/stats.gd) et publier leur configuration. Respecter la casse des noms. Pour chaque entrée, choisir **Type** `INT`, **Set By** `Client`, **Default Value** et **Min Value** à `0`, **Increment Only** activé et **Aggregated** désactivé. Laisser **Max Change** vide pour permettre le rattrapage des anciennes parties. Garder la limite INT32 par défaut, sauf pour les cartes parfaites, limitées à `30`. Voir les [paramètres des statistiques Valve](https://partner.steamgames.com/doc/features/achievements).

| API Name | Mesure sur la durée de vie du compte |
| --- | --- |
| `STAT_KILLS` | Ennemis éliminés, boss inclus |
| `STAT_BOSS_KILLS` | Boss éliminés, y compris les victoires répétées sur le même boss |
| `STAT_WAVES_DEFENDED` | Vagues défendues, dernière vague comprise |
| `STAT_TOWERS_BUILT` | Tours construites ou réparées, hors améliorations et tours de départ |
| `STAT_GOLD_EARNED` | Butin, primes de vague et revenus de la ville, hors reventes, remboursements et or volé récupéré |
| `STAT_MAX_GOLD` | Solde d’or le plus élevé |
| `STAT_WINS` | Victoires obtenues en terminant toutes les vagues |
| `STAT_LOSSES` | Défaites, hors abandons et redémarrages |
| `STAT_PERFECT_MAPS` | Cartes distinctes terminées à trois étoiles en jouant toutes les vagues |

Les statistiques concernent uniquement le compte connecté. Le jeu ne demande aucun total global. Laisser les seuils des succès dans le jeu pour qu’ils continuent à suivre la campagne en cours. Les victoires automatiques ne valident ni vague, ni victoire, ni carte parfaite.

À l’ouverture de la première carte, le jeu retient le plus grand total connu entre la sauvegarde et le cache Steam. Les anciennes sauvegardes permettent de reprendre les éliminations, les vagues, le record d’or, les cartes parfaites et un minimum vérifiable de boss et de victoires. Les autres compteurs commencent à zéro si Steam ne possède aucune valeur. Les identifiants des cartes parfaites suivent la sauvegarde Auto-Cloud. Si seule la valeur Steam est disponible, elle reste un minimum jusqu’à ce que le nombre de cartes distinctes connues la dépasse.

Le service envoie les valeurs absolues modifiées avec les succès, en fin de partie, toutes les deux minutes ou à la fermeture si aucun envoi n’est en cours. La sauvegarde permet de reprendre les envois manqués au prochain lancement. Deux parties jouées hors connexion en parallèle peuvent diverger. La réconciliation conserve les maxima et ne somme pas deux historiques qui se recouvrent.

Pour la recette Steam, terminer une carte, vérifier les valeurs du compte, puis relancer et charger la victoire. Les totaux doivent rester identiques. Refaire la même carte à trois étoiles après **Nouvelle partie**. Seules les actions rejouées et la nouvelle victoire doivent s’ajouter. Vérifier la reprise hors ligne, le transfert Auto-Cloud et l’isolation avec un autre compte.

## Overlay Steam

Seul le build Steam installe l’[adaptateur de l’overlay](steam/overlay.gd). Après l’initialisation de GodotSteam, il écoute `overlay_toggled` et transmet l’état à la scène active, y compris si celle-ci change. [Niveau](../scripts/niveau.gd) bloque les commandes de combat et respecte les options de jeu et de son en arrière-plan.

- Par défaut, ouvrir l’overlay pendant une vague met le jeu en pause. Le fermer reprend la même vague à la même vitesse si la fenêtre a le focus et si la pause vient toujours de l’overlay. Une pause manuelle, un menu ouvert ou une nouvelle tentative restent en place.
- Les notifications Steam sont ancrées en bas à gauche, au-dessus du portrait et des tours. La marge en pixels suit la taille de la fenêtre. Les commandes de vague restent libres à droite.
- Sur Mac, la copie temporaire du projet utilise la forme Unicode décomposée du titre pour que la signature reconnaisse le nom accentué de l’exécutable. Steam reçoit les [deux autorisations demandées par Valve](https://partner.steamgames.com/doc/store/application/platforms), `com.apple.security.cs.disable-library-validation` et `com.apple.security.cs.allow-dyld-environment-variables`, sans App Sandbox. Seul Steam autorise les variables DYLD. La signature de développement Epic autorise également le chargement de ses bibliothèques natives. Sur un Mac, l’export vérifie la signature et les autorisations du paquet produit. Pour la publication Steam, conserver les deux autorisations lors de la signature Developer ID et de la notarisation.

Pour tester avec le [client Steam](https://partner.steamgames.com/doc/features/overlay), activer l’overlay dans Steam et lancer depuis la bibliothèque. Tester **Maj + Tab** (raccourci par défaut) en pleine vague, en pause manuelle et après une perte de focus. Répéter avec le jeu en arrière-plan activé. Déclencher une notification en fenêtre puis en plein écran pour vérifier sa position. Le scénario automatisé simule le signal de Steam, sans afficher l’interface du client.

## Suivi et vérifications

[Niveau](../scripts/niveau.gd) relie le profil de jeu au service facultatif `PlatformAchievements` lorsqu'une carte jouable s'ouvre. Chaque [fournisseur](../scripts/infrastructure/achievement_store.gd) reçoit les identifiants acquis puis les nouveaux déblocages du signal `Achievements.unlocked`. Pour ajouter un fournisseur, implémenter `unlock(id)` et installer son autoload uniquement dans la copie du magasin concerné.

[Steam](steam/achievements.gd) vérifie les succès du compte actif avant d'envoyer ceux qui manquent. Les déblocages simultanés partent ensemble. Le service traite les confirmations de [StoreStats](https://partner.steamgames.com/doc/api/ISteamUserStats#StoreStats) et réessaie en cas d'échec ou d'expiration. Recommencer à zéro efface la progression du profil sans retirer les succès du compte Steam.

```sh
tests/verifier.sh epic statistiques_plateformes overlay sauvegardes_plateformes succes_plateformes succes succes_ui reprise checkpoint campagne admin skip_story
tests/isolation.sh
```

Les tests simulent le client. Pour valider le service réel, lancer la version Steam avec un compte de test, gagner un succès inédit, vérifier son apparition sur le compte, changer de carte et relancer. Tester aussi le rattrapage après une partie locale. Les versions Epic et standard doivent fonctionner sans aucun fichier Steam.
