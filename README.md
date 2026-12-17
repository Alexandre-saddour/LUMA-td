# LUMA · Du jardin d’éveil au volcan astral

Tower defense 2D en GDScript, testé avec Godot 4.7.2. Défends la serre pendant **12 vagues par carte** en combinant les tirs de Luciole, le ralentissement de Givre et les explosions de Comète.

## Lancer le jeu

Depuis la racine du dépôt, importe les ressources une première fois après le clonage.

```sh
godot --headless --path . --import
```

Pour jouer, lance la commande suivante. Chaque carte commence avec **tous les emplacements libres et aucune tour**. Choisis **Luciole**, clique sur un **+**, puis sur **Lancer** ou appuie sur **Espace**.

```sh
godot --path .
```

Pour ouvrir le projet dans l’éditeur, utilise `godot --path . --editor` puis **F5**.

Le bandeau affiche **Luciole, Givre et Comète** dans cet ordre. Pour construire, fais glisser une tour vers un **+** ou clique sur la tour puis sur le **+**. Si la liste dépasse trois tours, elle défile horizontalement et s’arrête à chaque extrémité.

Clique sur le bouton de vitesse ou appuie sur **V** pour passer de **×1** à **×2**, **×3**, **×4** puis **×5**. Un nouvel appui rétablit **×1**. Le jeu enregistre ton meilleur score pour chaque niveau.

## Cartes et bestiaire

Ouvre **Pause → Cartes et bestiaire** ou appuie sur **B**. Les neuf cartes forment [une seule rangée horizontale](atelier_luma/Guide/References/atlas_continu.jpg). Fais glisser les cartes ou la barre juste en dessous avec la souris ou le doigt. Tu peux aussi utiliser la molette, le pavé tactile ou les flèches latérales.

Clique sur une carte ou appuie sur **1 à 9** pour afficher son bestiaire. Les étoiles indiquent tes records. Choisis un portrait pour voir les caractéristiques de la créature et un conseil pour l’arrêter. Les numéros éclairés indiquent ses vagues d’apparition. Choisis-en un pour voir [les effectifs et les points de vie sur cette vague](atelier_luma/Guide/References/detail_vague.jpg). Pour lancer la carte, choisis **Jouer au niveau**.

[![Les trois premières cartes et le bestiaire du jardin](atelier_luma/Guide/References/cartes_bestiaire.jpg)](atelier_luma/Guide/References/cartes_bestiaire.jpg)

## Niveaux 4 à 9 · Les six parcours XL

Sur ces cartes de 3 200 × 1 800 px, utilise les boutons de droite, la molette ou le pincement pour [zoomer](atelier_luma/Guide/References/zoom_glacier.jpg) jusqu’à ×2,5. Glisse le terrain pour le déplacer. **0** rétablit la vue d’ensemble.

| Niveau | Carte | Parcours | Emplacements |
| --- | --- | --- | ---: |
| 4 | [Le jardin d’éveil XL](atelier_luma/Guide/References/jeu_niveau_04.jpg) | Double allée au milieu des cristaux | 16 |
| 5 | [La lune des marées XL](atelier_luma/Guide/References/jeu_niveau_05.jpg) | Trois creux entre les récifs | 17 |
| 6 | [Le désert solaire](atelier_luma/Guide/References/jeu_niveau_06.jpg) | Lacets autour de l’oasis, du portail à droite vers la serre à gauche | 16 |
| 7 | [La forêt luminescente](atelier_luma/Guide/References/jeu_niveau_07.jpg) | Spirale autour de la serre | 16 |
| 8 | [Le glacier orbital](atelier_luma/Guide/References/jeu_niveau_08.jpg) | Boucle dans la glace et retour en épingle | 16 |
| 9 | [Le volcan astral](atelier_luma/Guide/References/jeu_niveau_09.jpg) | Deux boucles au-dessus de la lave | 16 |

[![Les trois dernières cartes dans le bestiaire](atelier_luma/Guide/References/atlas_789.jpg)](atelier_luma/Guide/References/atlas_789.jpg)

## Ma ville

Clique sur **Ma ville** ou appuie sur **C** avant la première vague, entre les vagues ou à la fin de la carte. Pendant une vague, le cadenas reste affiché même en pause.

Clique une fois sur un terrain libre pour construire le bâtiment prévu pour **10 pièces d’or**. La banque, le centre technologique, l’usine et le laboratoire génétique se construisent dans l’ordre de ton choix. [Ta ville](atelier_luma/Guide/References/ville_complete.jpg) est commune aux neuf cartes.

[![Deux terrains disponibles, une banque et une usine](atelier_luma/Guide/References/ville.jpg)](atelier_luma/Guide/References/ville.jpg)

Dans **Ma ville**, clique sur **Skins** pour personnaliser chaque bâtiment. Garde son apparence classique ou choisis parmi les collections [Lagon](atelier_luma/Guide/References/ville_lagon.jpg), [Canopée](atelier_luma/Guide/References/ville_canopee.jpg) et [Éclipse](atelier_luma/Guide/References/ville_eclipse.jpg). Tu peux [mélanger les quatre styles](atelier_luma/Guide/References/ville_melange.jpg) et changer gratuitement entre les apparences que tu possèdes.

Choisis [**Ville → Socle**](atelier_luma/Guide/References/boutique_socles.jpg) pour changer le décor de la ville, même si les terrains sont encore vides. Tu peux conserver les [bâtiments classiques](atelier_luma/Guide/References/socle_classiques.jpg) ou [mélanger les collections](atelier_luma/Guide/References/socle_mixte.jpg). [Lagon](atelier_luma/Guide/References/socle_lagon.jpg), [Canopée](atelier_luma/Guide/References/socle_canopee.jpg) et [Éclipse](atelier_luma/Guide/References/socle_eclipse.jpg) ont chacun une fontaine et des terrains différents.

### Centre technologique

Clique sur le **Centre technologique** en haut à gauche de la ville pour explorer les onze recherches d’**Armement**, de **Chimie** et d’**Énergétique**. Chaque recherche coûte **1 pièce d’or** et prend effet immédiatement. L’arbre complet coûte donc **11 pièces**. Le [Laboratoire génétique](atelier_luma/Guide/References/laboratoire.jpg) en bas à droite est vide pour le moment.

[![L’arbre d’armement et la fiche de balistique lourde](atelier_luma/Guide/References/technologies.jpg)](atelier_luma/Guide/References/technologies.jpg)

Dans [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg), sélectionne un modèle puis son prérequis pour ouvrir la bonne branche. **Luciole** est disponible dès le départ. Les neuf autres modèles s’achètent à l’usine une fois leurs recherches terminées.

| Modèle | Recherches à terminer, prérequis compris | Construction sur la carte |
| --- | --- | --- |
| Luciole | Aucune | 75 pièces |
| Givre | Dispersion des fluides, Cryogénie | 100 pièces |
| Comète | Mécanique d’armement, Calcul balistique, Explosifs | 150 pièces |
| Canon lourd | Mécanique d’armement, Balistique lourde | Pas encore jouable |
| Sniper | Mécanique d’armement, Calcul balistique, Optique de précision | Pas encore jouable |
| Railgun | Mécanique d’armement, Balistique lourde, Stockage haute puissance, Champs électromagnétiques | Pas encore jouable |
| Artillerie | Mécanique d’armement, Balistique lourde, Calcul balistique, Explosifs | Pas encore jouable |
| Lance-acide | Dispersion des fluides, Corrosion | Pas encore jouable |
| Tour IEM | Stockage haute puissance, Champs électromagnétiques | Pas encore jouable |
| Tour inhibitrice | Dispersion des fluides, Inhibiteurs cellulaires | Pas encore jouable |

[Givre classique](atelier_luma/Guide/References/givre_classique.jpg) porte une couronne de glace. La [boule de feu de Comète](atelier_luma/Guide/References/comete_vol.jpg) laisse une traînée de flammes et de braises le long de sa trajectoire courbe. À la [déflagration](atelier_luma/Guide/References/comete_impact.jpg), l’onde au sol indique la zone touchée.

### Usine

Construis l’**Usine** en haut à droite et clique dessus. Les dix modèles défilent horizontalement, deux fiches à la fois. Fais glisser la liste ou la barre en dessous, ou utilise les flèches, la molette ou le pavé tactile.

Chaque modèle payant coûte **10 pièces** une seule fois pour les neuf cartes. Les sept [modèles marqués « Pas encore jouable »](atelier_luma/Guide/References/modeles_usine.jpg) restent acquis dans l’usine. Seules Luciole, Givre et Comète apparaissent dans le bandeau de construction.

[![Liste des tours de l’usine avec les améliorations de Luciole et Givre en vente](atelier_luma/Guide/References/usine.jpg)](atelier_luma/Guide/References/usine.jpg)

Les trois tours jouables ont leurs propres [améliorations](atelier_luma/Guide/References/ameliorations.jpg). Chaque palier coûte **10 pièces** et s’applique aux tours déjà posées et aux prochaines.

- **Portée** et **vitesse de tir** gagnent chacune 10 % par palier, jusqu’à 30 %.
- **Niveau max.** passe de 3 à 4 puis à 5. Sélectionne ensuite chaque tour sur la carte pour la [monter au niveau 5](atelier_luma/Guide/References/niveau5.jpg).

### Banque et commerces

Clique sur la **Banque** construite en bas à gauche, puis sur **Acheter un commerce**. Chaque commerce coûte **10 pièces** et rapporte **1 pièce par vague réussie** à partir de la prochaine vague, boss compris. Trois commerces rapportent ainsi [3 pièces par vague](atelier_luma/Guide/References/revenu.jpg) et [36 sur une carte complète](atelier_luma/Guide/References/victoire_bois.jpg).

[![La Banque et ses trois commerces](atelier_luma/Guide/References/banque.jpg)](atelier_luma/Guide/References/banque.jpg)

## Un seul solde d’or

Un premier profil reçoit 150 pièces d’or. Chaque créature arrêtée rapporte du butin et chaque vague réussie ajoute un bonus. Le même or paie les tours, leurs améliorations, les bâtiments, les recherches, les commerces et les skins. Tu commences la carte suivante avec **exactement le solde restant**. Si tu termines le jardin avec 786 pièces et achètes un skin de pilote à 240 pièces, il te reste 546 pièces pour la suite.

Ouvre **Skins** ou appuie sur **S**. Clique sur une illustration pour [agrandir l’aperçu](atelier_luma/Guide/References/boutique_apercu.jpg), puis utilise les flèches pour comparer les skins. [**Mes skins**](atelier_luma/Guide/References/boutique_equipement.jpg) affiche les dix apparences équipées et te ramène à la collection de ton choix. Chaque achat équipe le skin sur les neuf cartes. Tu peux ensuite changer gratuitement d’apparence.

| Onglet | Apparences et prix |
| --- | --- |
| Tours → [Collection du bois](atelier_luma/Guide/References/boutique_skins.jpg) | Luciole pour 120 pièces, Givre pour 180 et Comète pour 240 |
| Tours → [Jardin de minuit](atelier_luma/Guide/References/boutique_minuit.jpg) | Belle-de-nuit pour Luciole (120), Aurore boréale pour Givre (180) et Éclipse pour Comète (240) |
| Tours → [Récif enchanté](atelier_luma/Guide/References/boutique_recif.jpg) | Perle du lagon pour Luciole (120), Corail givré pour Givre (180) et Nautile pour Comète (240) |
| [Pilotes](atelier_luma/Guide/References/boutique_zelie.jpg) | Six pilotes en tenue classique gratuite. Lunaire et Amanite coûtent chacune 240 pièces par pilote. |
| [Serre](atelier_luma/Guide/References/boutique_serre.jpg) | Lunaire ou Amanite pour 360 pièces chacune |
| [Ville](atelier_luma/Guide/References/boutique_ville.jpg) | Lagon, Canopée et Éclipse pour le socle et les quatre bâtiments, 120 pièces par skin |

Choisis une collection avec **↑** ou **↓** dans l’onglet **Tours**. Tu peux équiper [Jardin de minuit](atelier_luma/Guide/References/minuit_tir.jpg), [Récif enchanté](atelier_luma/Guide/References/recif_tir.jpg) ou mélanger les trois collections. Utilise **Remettre le classique** sur la carte du skin actif pour retrouver l’apparence d’origine.

Clique sur le **portrait en bas à gauche** pour [choisir ton pilote](atelier_luma/Guide/References/choix_pilote.jpg). Le Guide, [Zélie](atelier_luma/Guide/References/guide_zelie.jpg), [Tao](atelier_luma/Guide/References/guide_tao.jpg), [Alba](atelier_luma/Guide/References/guide_alba.jpg), [Nils](atelier_luma/Guide/References/guide_nils.jpg) et [Mei](atelier_luma/Guide/References/guide_mei.jpg) sont gratuits et ont les mêmes capacités. Chaque pilote retrouve sa dernière tenue. Pour en changer, ouvre [**Skins → Pilotes**](atelier_luma/Guide/References/boutique_pilote.jpg).

[![Pilote et serre de la collection Lunaire](atelier_luma/Guide/References/duo_lunaire.jpg)](atelier_luma/Guide/References/duo_lunaire.jpg)

[Voir la collection Amanite en jeu](atelier_luma/Guide/References/duo_amanite.jpg)

## Reprendre ou repartir de zéro

À la perte du dernier cœur, le jeu [restaure ton point de départ](atelier_luma/Guide/References/point_de_depart.jpg). Tu retrouves l’or, la ville et les skins que tu avais en arrivant sur cette carte. [La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes, avec 12 cœurs et tous les socles libres. Clique sur **Réessayer** pour repartir immédiatement.

Dans le [menu de pause](atelier_luma/Guide/References/pause.jpg), **Reprendre** te ramène à la partie en cours. **Cartes et bestiaire** permet de choisir une autre carte.

**Nouvelle partie → Tout effacer** [réinitialise la progression](atelier_luma/Guide/References/nouvelle_partie.jpg) sur toutes les cartes. Tu repars [au jardin avec 0 or](atelier_luma/Guide/References/zero_jardin.jpg), une ville vide, les apparences classiques et les neuf socles libres. Les réglages de son et d’affichage restent inchangés.

## Niveau 1 · Le jardin d’éveil

Si tu as moins de 75 pièces et aucune tour dans le jardin, sélectionne **Luciole** et place-la gratuitement sur le socle de ton choix. Elle peut arrêter les sept premières créatures et te rapporter 80 pièces avec le bonus de vague.

[![Le jardin et ses neuf socles libres](atelier_luma/Guide/References/jeu_niveau_01.jpg)](atelier_luma/Guide/References/jeu_niveau_01.jpg)

## Niveau 2 · La lune des marées

Choisis **Pause → Cartes et bestiaire → Niveau 2** ou utilise le bouton **Niveau 2** à la fin du jardin. Pour commencer directement sur cette carte, ouvre [niveau_02.tscn](scenes/niveau_02.tscn) et appuie sur **F6**.

Tu commences sans tour, avec neuf socles libres et ton or économisé. Les créatures parcourent cinq traversées entre le portail et la serre. Le trajet au sol mesure 6 369,48 px, le double du jardin.

[![La lune des marées dans Godot](atelier_luma/Guide/References/jeu_niveau_02.jpg)](atelier_luma/Guide/References/jeu_niveau_02.jpg)

## Niveau 3 · Le bois des lanternes

Choisis **Pause → Cartes et bestiaire → Niveau 3** depuis le jardin ou la lune des marées. Tu peux aussi ouvrir [niveau_03.tscn](scenes/niveau_03.tscn) et appuyer sur **F6**.

La double spirale mesure 6 369,48 px au sol sur une carte de 1 920 × 1 080 px. Tu retrouves ton solde d’or et neuf socles libres. Le [guide graphique du bois](atelier_luma/Guide/Bois.md) présente la clairière, les tours et le boss.

À la douzième vague, [Mycélios accélère](atelier_luma/Guide/References/charge_mycelios.jpg) de 40 % dès qu’il atteint la moitié de ses 4 250 points de vie. Garde un Givre près de la dernière boucle pour ralentir sa charge.

[![Le bois des lanternes dans Godot](atelier_luma/Guide/References/jeu_niveau_03.jpg)](atelier_luma/Guide/References/jeu_niveau_03.jpg)

## Atelier graphique

Consulte les [planches, exemples et palettes](atelier_luma/COMMENCER_ICI.md) ou compare un PNG ou un WebP aux dessins du jardin avec la scène dédiée.

```sh
godot --path . res://atelier_luma/atelier.tscn
```

## Développer

- [Commandes, tests et export](LISEZ-MOI.md)
- [Architecture et ajout de niveaux, tours, créatures et thèmes](ARCHITECTURE.md)
