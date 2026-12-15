# LUMA · Le jardin d’éveil

Niveau 1 • Godot 4.7.2 Standard • GDScript • Rendu 2D Compatibility

## Ouvrir le jeu

1. Décompresse l’archive complète.
2. Dans le gestionnaire de projets de Godot, choisis **Importer** et sélectionne **project.godot** dans le dossier **LUMA_Godot**.
3. Laisse Godot importer les textures et la police, puis appuie sur **F5** ou clique sur **Exécuter le projet**.
4. Appuie sur **Lancer**. Tu peux aussi installer une première tour avant le départ.

La scène principale **scenes/niveau_01.tscn** associe la carte du jardin à sa définition de niveau. **F5** lance le projet. **F6** lance uniquement la scène ouverte. Le projet fonctionne hors ligne avec Godot standard. Tous les scripts sont en GDScript.

Le [guide d’architecture](ARCHITECTURE.md) explique comment ajouter une carte, un niveau, une tour, une attaque, une créature ou un thème.

## Jouer

Défends la serre à droite du jardin pendant huit vagues. Les créatures entrent par le portail corail à gauche. Tu démarres avec 12 cœurs, 150 cristaux, une Luciole et un Givre. Entre les vagues, prends tout le temps voulu pour préparer tes tours.

- Sélectionne une carte puis un signe **+**, ou touche un emplacement avant de choisir la tour. Tu peux aussi faire glisser la carte.
- Une Luciole coûte 75 cristaux, Givre en coûte 100 et Comète 150. Les tours ont deux améliorations chacune.
- Essaie **Comète sur le socle 07**, au bas de la boucle centrale, à gauche du Givre. Elle couvre deux portions du parcours.
- Sélectionne une tour pour l’améliorer ou la revendre. La vente demande deux clics. Tu récupères le prix complet avant la première vague puis 75 % de la somme investie, arrondie à l’entier inférieur.
- Le roi Pom retire les 12 cœurs s’il atteint la serre. Termine avec tous tes cœurs pour obtenir trois étoiles. Le jeu conserve ton meilleur résultat et tes préférences dans `user://jardin.cfg`. Une partie en cours se termine si tu fermes le jeu.

| Commande | Fonction |
| --- | --- |
| 1, 2, 3 | Choisir Luciole, Givre ou Comète |
| Flèches et Entrée | Parcourir les emplacements et valider |
| A | Améliorer la tour choisie |
| Espace | Lancer une vague, faire une pause ou reprendre |
| Échap | Annuler, fermer un menu ou faire une pause |
| V | Basculer entre les vitesses ×1 et ×2 |
| M, F, P, F1 | Son, plein écran, pause, aide |

La musique est désactivée au départ. Active-la dans le menu de pause. La scène de référence mesure 1 920 × 1 080. Le jeu adapte la taille de l’affichage en gardant les proportions du format paysage.

## Préparer une illustration

L’[atelier graphique](atelier_luma/COMMENCER_ICI.md) réunit les références du jardin et une scène de comparaison. Ouvre **atelier_luma/atelier.tscn** avec **F6** pour y tester une image. L’export **LUMA** exclut les outils et les planches.

## Modifier le niveau dans Godot

Ouvre **scenes/jardin.tscn** dans l’espace de travail **2D**. Le chemin, les tours initiales et la décoration sont visibles dans l’éditeur.

| Nœud | Modification |
| --- | --- |
| Chemin | Sélectionne le Path2D et déplace les points et les poignées de sa Curve2D. Le dessin et les déplacements utilisent cette même courbe. Largeur règle la taille de la piste. |
| Acces | Le portail et la serre suivent les points extrêmes. Déplace leurs sprites enfants pour ajuster les illustrations par rapport à la piste. |
| Socles | Déplace les Marker2D. Règle **Depart** et **Orientation**. Duplique un repère ou ajoute une instance de **scenes/socle.tscn** pour créer un emplacement. |
| Ciel et Astres | Règle le fond, les étoiles, les planètes et les rochers lointains. |
| Terrain | Déplace indépendamment le plateau, la végétation, les cristaux, les cratères et les rebords. |
| AvantPlan | Ajuste les îlots et les rochers proches de la caméra. |
| Acteurs | Les instances de tours et de créatures sont ajoutées au lancement puis triées selon leur coordonnée Y. |
| Portee et Effets | Les flèches, rayons de portée, halos, effets de gel, impacts et récompenses sont dessinés en jeu. |

Les socles dans l’éditeur portent les numéros 01 à 09. Leur indice dans les scripts va de 0 à 8. Les socles 02 et 08 sont occupés au départ. Les tests de référence supposent neuf socles dans cet ordre. Après une modification de la carte, rejoue le niveau et adapte les attentes des tests si nécessaire.

### Où modifier le jeu

| Objectif | Fichier ou dossier |
| --- | --- |
| Changer la vie, le budget, les tours disponibles, les vagues et les récompenses | [content/levels/jardin.tres](content/levels/jardin.tres) |
| Régler une tour, ses rangs et son attaque | [content/towers](content/towers) |
| Régler les caractéristiques d’une espèce | [content/species](content/species) |
| Remplacer les apparences des acteurs, les icônes ou la palette | [content/styles/orbital.tres](content/styles/orbital.tres) |
| Construire un autre niveau ou une autre carte | [scenes/niveau.tscn](scenes/niveau.tscn) et [scenes/carte.tscn](scenes/carte.tscn) |

## Vérifier et empaqueter

Depuis la racine du projet, importe les ressources puis lance les cinq scénarios sans écran.

```sh
godot --headless --import
godot --headless --script res://tests/regles.gd
godot --headless --script res://tests/balance.gd
godot --headless --script res://tests/partie.gd
godot --headless --script res://tests/extensions.gd
godot --headless --script res://tests/atelier.gd
```

- **regles** vérifie la validation des données, les ralentissements, les projectiles, les parties indépendantes et la sauvegarde dans un fichier temporaire.
- **balance** contrôle le parcours, les transactions, deux victoires parfaites à 855 et 710 cristaux et une défaite à la quatrième vague.
- **partie** pilote la scène du jardin à la souris, au clavier et au tactile jusqu’aux écrans de fin.
- **extensions** essaie une autre carte avec deux socles, une quatrième tour à quatre rangs, une attaque et une espèce de test, une seule vague et un thème modifié.
- **atelier** vérifie les exemples graphiques, les quatre familles et la comparaison avec la référence.

Pour produire uniquement les données d’exécution, un préréglage d’export nommé **LUMA** est fourni. Le paquet PCK contient les ressources importées et les scripts. Il se lance avec le moteur Godot et ne remplace pas le projet source.

```sh
godot --headless --export-pack LUMA ../LUMA_Niveau_1_Godot.pck
godot --main-pack ../LUMA_Niveau_1_Godot.pck
```

Pour un exécutable autonome, ajoute dans Godot le préréglage de la plateforme visée et les modèles d’export correspondants.
