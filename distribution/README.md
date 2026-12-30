# Distribuer LUMA

## Choisir un magasin et une plateforme

Utiliser Python 3.9 ou supérieur, Godot 4.7.2 Standard et les modèles d'export correspondants. Depuis la racine du dépôt, lancer la commande de la version souhaitée.

```sh
python3 distribution/exporter.py steam windows
python3 distribution/exporter.py epic windows
python3 distribution/exporter.py standard linux
```

Le deuxième argument accepte `windows` et `linux` en x86-64, et `macos` en universel. Chaque commande livre un dossier distinct sous `build/<magasin>/<plateforme>`. Utiliser `--output <nouveau-dossier>` pour conserver plusieurs versions. Livrer tout le dossier, y compris les bibliothèques et la licence éventuelles. Sur Mac, l'identifiant local `game.luma.desktop` et la signature de développement sont à adapter pour la publication.

| Version | Balise Godot | Succès |
| --- | --- | --- |
| `steam` | `store_steam` | Locaux et Steamworks |
| `epic` | `store_epic` | Locaux, sans SDK Epic pour le moment |
| `standard`, éditeur et préréglage direct `LUMA` | Aucune | Locaux |

Le [script d'export](exporter.py) copie les sources de jeu dans un projet temporaire, dérive un préréglage du [préréglage LUMA](../export_presets.cfg) et vérifie le PCK et les bibliothèques avant de remettre le dossier. Le répertoire `distribution` reste hors de l'import Godot grâce à `.gdignore`. Seule la copie Steam reçoit l'autoload et [GodotSteam 4.24](https://godotengine.org/asset-library/asset/2445). Ne pas installer l'extension dans le projet de travail.

- La variable `GODOT` permet d'indiquer le chemin de l'exécutable Godot. Le script accepte aussi les modèles officiels décompressés dans `build/export_templates/4.7.2.stable/` à la place d'une installation globale.
- Pour exporter Steam hors ligne, passer `--godotsteam <archive.zip>` avec [l'archive épinglée](https://codeberg.org/godotsteam/godotsteam/archive/363010b702c34a454178c80ead87f45127608460.zip). Son empreinte SHA-256 est contrôlée, comme pour le téléchargement automatique.

## Configurer Steamworks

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

## Suivi et vérifications

[Niveau](../scripts/niveau.gd) relie le profil de jeu au service facultatif `PlatformAchievements` lorsqu'une carte jouable s'ouvre. Chaque [fournisseur](../scripts/infrastructure/achievement_store.gd) reçoit les identifiants acquis puis les nouveaux déblocages du signal `Achievements.unlocked`. Pour ajouter un fournisseur, implémenter `unlock(id)` et installer son autoload uniquement dans la copie du magasin concerné.

La sauvegarde locale reste commune aux versions. [Steam](steam/achievements.gd) vérifie les succès du compte actif avant d'envoyer ceux qui manquent. Les déblocages simultanés partent ensemble. Le service traite les confirmations de [StoreStats](https://partner.steamgames.com/doc/api/ISteamUserStats#StoreStats) et réessaie en cas d'échec ou d'expiration. Si le client est indisponible au démarrage, le rattrapage se fait à la prochaine ouverture d'une partie avec Steam. Recommencer à zéro efface la progression locale sans retirer les succès du compte.

```sh
tests/verifier.sh succes_plateformes succes succes_ui reprise checkpoint campagne admin skip_story
tests/isolation.sh
```

Les tests simulent le client. Pour valider le service réel, lancer la version Steam avec un compte de test, gagner un succès inédit, vérifier son apparition sur le compte, changer de carte et relancer. Tester aussi le rattrapage après une partie locale. Les versions Epic et standard doivent fonctionner sans aucun fichier Steam.
