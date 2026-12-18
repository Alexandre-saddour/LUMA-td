# LUMA · Atlas de la Citadelle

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

## Ciblage des tours

Au **Centre technologique**, dans **Armement**, étudie **Mécanique d’armement** pour **1 or**, puis [**Ciblage**](atelier_luma/Guide/References/recherche_ciblage.jpg) pour **1 or**. Tant que le cadenas est affiché, Luciole et Comète visent l’ennemi le plus avancé. L’achat active les réglages sur les tours déjà posées et les prochaines, sur toutes les cartes.

Sélectionne une **Luciole** ou une **Comète**, puis clique sur [**Ciblage**](atelier_luma/Guide/References/ciblage.jpg) ou appuie sur **T**. Choisis **Plus avancé**, **Plus proche**, **Moins de PV** ou **Plus de PV**. Les deux derniers comparent les points de vie restants en valeur brute. Un [réticule jaune](atelier_luma/Guide/References/cible_en_jeu.jpg) indique la cible de la tour sélectionnée.

Tu peux ajouter **Priorité aux ennemis stratégiques** à chacun des quatre modes. Un bouclier apparaît alors à côté de l’icône du mode. Ce réglage permet de viser en premier les soutiens comme Lampion, Boréole et Carillon. Quand son aimant est actif, Aimantin attire les tirs de Luciole, quelle que soit sa priorité.

Les deux réglages s’appliquent immédiatement à la tour sélectionnée. Ferme le menu pour reprendre la partie. Le bouton **Appliquer sur les tours** suivi du nom du modèle transmet tes réglages aux tours du même modèle déjà posées et aux constructions futures, y compris sur les autres cartes. Givre continue de frapper **Toute la zone**.

## Cartes et bestiaire

Appuie sur **B** ou ouvre **Pause → Cartes et bestiaire**. Chaque planète donne accès à **cinq cartes**. Clique sur une planète pour voir ses trois premières cartes, puis [fais défiler la rangée](atelier_luma/Guide/References/Cartes/defilement.webp) pour découvrir les deux suivantes. Le compteur à côté du nom du biome indique ta position.

Au clavier, utilise **← →** pour changer de carte et **Maj + ← →** pour changer de biome. Les touches **1 à 9** sélectionnent les niveaux 01 à 09 et **Maj + 1 à 9** les niveaux 10 à 18. **Début** et **Fin** rejoignent les niveaux 01 et 30. Appuie sur **Entrée** pour jouer.

Les étoiles indiquent ton record. L’atlas ouvre la fiche de la nouvelle créature de chaque carte. Sélectionne un numéro de vague éclairé pour voir [ses effectifs et ses points de vie](atelier_luma/Guide/References/Bestiaire/sautille.webp). Clique sur le grand portrait ou appuie sur **V** pour parcourir les variantes disponibles. Le bouton [**Stratégies**](atelier_luma/Guide/References/Bestiaire/strategies.webp) ou la touche **S** affiche sa capacité et deux tactiques.

[![Le huit céleste, quatrième carte de la Lune de nacre](atelier_luma/Guide/References/Cartes/huit.webp)](atelier_luma/Guide/References/Cartes/huit.webp)

### Les 30 cartes et leurs boss

Les quatre premières cartes de chaque biome introduisent chacune une espèce dès la première vague. Les précédentes reviennent progressivement. La cinquième carte réunit les quatre espèces et révèle le boss à la vague 12. Clique sur un biome pour voir son bestiaire ou sur une carte pour examiner son terrain.

| Biome | Carte 1 | Carte 2 | Carte 3 | Carte 4 | Carte 5 · Boss |
| --- | --- | --- | --- | --- | --- |
| [Lune de nacre](atelier_luma/Guide/References/Bestiaire/carte_05.webp) | **Pom**<br>[01 · Le jardin d’éveil](atelier_luma/Guide/References/jeu_niveau_01.jpg) | **Filou**<br>[02 · Le sillon d’opale](atelier_luma/Guide/References/jeu_niveau_02.jpg) | **Carapace**<br>[03 · Les trois cratères](atelier_luma/Guide/References/jeu_niveau_03.jpg) | **Sautille**<br>[04 · Le huit céleste](atelier_luma/Guide/References/Cartes/huit.webp) | **Roi Pom**<br>[05 · Le croissant de lune](atelier_luma/Guide/References/Cartes/croissant.webp) |
| [Nuit des lucioles](atelier_luma/Guide/References/Bestiaire/carte_10.webp) | **Méduse**<br>[06 · La clairière étoilée](atelier_luma/Guide/References/Cartes/clairiere.webp) | **Vifollet**<br>[07 · Le bois des lanternes](atelier_luma/Guide/References/Cartes/bois.webp) | **Moussu**<br>[08 · La forêt luminescente](atelier_luma/Guide/References/Cartes/foret.webp) | **Lampion**<br>[09 · La farandole des feux](atelier_luma/Guide/References/Cartes/farandole.webp) | **Mycélios**<br>[10 · Le grand chêne](atelier_luma/Guide/References/Cartes/chene.webp) |
| [Désert solaire](atelier_luma/Guide/References/Bestiaire/carte_15.webp) | **Galéo**<br>[11 · Les dunes jumelles](atelier_luma/Guide/References/Cartes/dunes.webp) | **Figuine**<br>[12 · L’oasis du sphinx](atelier_luma/Guide/References/Cartes/desert.webp) | **Chapardeur**<br>[13 · Les aiguilles d’or](atelier_luma/Guide/References/Cartes/aiguilles.webp) | **Sablot**<br>[14 · Le sablier solaire](atelier_luma/Guide/References/Cartes/sablier.webp) | **Sirocco**<br>[15 · L’éclair de midi](atelier_luma/Guide/References/Cartes/eclair.webp) |
| [Banquise céleste](atelier_luma/Guide/References/Bestiaire/carte_20.webp) | **Perline**<br>[16 · Le pont de givre](atelier_luma/Guide/References/Cartes/pont.webp) | **Moumoute**<br>[17 · Le glacier orbital](atelier_luma/Guide/References/Cartes/glacier.webp) | **Glissou**<br>[18 · Les volutes polaires](atelier_luma/Guide/References/Cartes/volutes.webp) | **Boréole**<br>[19 · Les cristaux jumeaux](atelier_luma/Guide/References/Cartes/cristaux.webp) | **Amirale Floé**<br>[20 · La grande fissure](atelier_luma/Guide/References/Cartes/fissure.webp) |
| [Jardins du couchant](atelier_luma/Guide/References/Bestiaire/carte_25.webp) | **Ruchou**<br>[21 · Le sentier des pétales](atelier_luma/Guide/References/Cartes/petales.webp) | **Carillon**<br>[22 · Les deux lanternes](atelier_luma/Guide/References/Cartes/lanternes.webp) | **Duolys**<br>[23 · Le ruban de soie](atelier_luma/Guide/References/Cartes/ruban.webp) | **Le Transporteur**<br>[24 · Le cœur du jardin](atelier_luma/Guide/References/Cartes/coeur.webp) | **Dame Azalée**<br>[25 · La fleur de lotus](atelier_luma/Guide/References/Cartes/lotus.webp) |
| [Citadelle de l’éclipse](atelier_luma/Guide/References/Bestiaire/carte_30.webp) | **Noctin**<br>[26 · Les remparts de braise](atelier_luma/Guide/References/Cartes/remparts.webp) | **Frisson**<br>[27 · Les griffes de l’ombre](atelier_luma/Guide/References/Cartes/griffes.webp) | **Fourgon des Chapardeurs**<br>[28 · La herse écarlate](atelier_luma/Guide/References/Cartes/herse.webp) | **Aimantin**<br>[29 · Le sceau de braise](atelier_luma/Guide/References/Cartes/sceau.webp) | **Umbro**<br>[30 · La dernière porte](atelier_luma/Guide/References/Cartes/porte.webp) |

Sur les six pistes qui se croisent, trois flèches animées montrent le trajet avant la première vague. Observe le centre du **Huit céleste** ou les cinq croisements du **Sceau de braise**. Une même tour peut toucher plusieurs fois la même créature.

Les 419 socles sont répartis sur les six îles. Sur chaque carte, utilise les boutons de droite, la molette ou le pincement pour [zoomer](atelier_luma/Guide/References/zoom_glacier.jpg) jusqu’à ×2,5. Glisse le terrain pour le déplacer. **0** rétablit la vue d’ensemble.

## Ma ville

Avant la première vague ou entre deux vagues, clique sur la **serre** au bout du chemin pour ouvrir ta ville. Le bouton **Ma ville** et la touche **C** permettent aussi d’y accéder à la fin de la carte. Pendant une vague, le cadenas reste affiché même en pause.

Tu arrives à [Port-Croissant en ruine](atelier_luma/Guide/References/ville.jpg). Choisis un lieu, consulte sa [fiche](atelier_luma/Guide/References/ville_fiche.jpg), puis clique sur **Réparer**. Chacun des **44 lieux** coûte **1 pièce d’or** et rapporte **1 pièce par vague réussie**, boss compris. La ville est commune aux 30 cartes.

À **25, 50, 75 et 100** points de bonheur, tu gagnes chaque fois **10 pièces de plus par vague réussie**. Les quatre bonus se cumulent. Avec les 44 lieux réparés et 100 de bonheur, la ville rapporte **84 pièces par vague réussie**.

Répare le phare et la gare des navettes pour rejoindre la Baie d’Écume. Clique sur **Repérer** ou appuie sur **R** pour cadrer le prochain lieu. Un second appui ouvre sa fiche. À chaque réparation, le socle de l’île reprend des couleurs et les habitants reviennent. Clique sur la planète dans le bandeau pour consulter le [bonheur de chaque île](atelier_luma/Guide/References/ville_bonheur.jpg).

[![Les cinq îles et leurs 44 lieux restaurés](atelier_luma/Guide/References/ville_complete.jpg)](atelier_luma/Guide/References/ville_complete.jpg)

Dans **Ma ville**, ouvre **Skins** ou appuie sur **S**. Le [Centre technologique](atelier_luma/Guide/References/ville_centre.jpg), l’Usine, le Laboratoire génétique et l’Atelier des modules ont chacun un skin classique inclus et trois variantes à **1 pièce** chacune. Tu peux [mélanger les collections](atelier_luma/Guide/References/ville_melange.jpg). Si tu choisis un skin avant de réparer son bâtiment, il apparaît une fois les travaux terminés.

[**L’Atelier des modules**](atelier_luma/Guide/References/atelier_modules.jpg) se trouve aux Docks, juste au-dessus de l’Usine. Une fois réparé, il s’ouvre aussi avec le raccourci **Atelier**. Les **65 modules** sont répartis en [**10 familles**](atelier_luma/Guide/References/familles_modules.jpg). Les modules liés à une espèce apparaissent après sa découverte. Consulte les prérequis, puis clique sur **Fabriquer** pour acheter un module pour **1 or**. Les modules restent dans ta collection. Tu ne peux pas encore les équiper.

Le [**Laboratoire génétique**](atelier_luma/Guide/References/etudes_genetiques.jpg) propose 10 études. Chaque espèce apparaît à la première rencontre. Élimine le nombre indiqué sur sa fiche, puis dépense **1 or** pour terminer son étude. Les éliminations comptent même avant la réparation du bâtiment et restent enregistrées après une défaite.

### Centre technologique

Répare le **Centre technologique**, puis clique sur **Centre** à gauche de la carte pour explorer les 21 recherches d’**Armement**, de **Chimie** et d’**Énergétique**. Chaque recherche coûte **1 or**. **Mécanique d’armement** permet de reconstruire l’**Usine** en ville pour **1 or** supplémentaire. Luciole est disponible dès le départ.

[![Les trois arbres et la fiche de mécanique d’armement](atelier_luma/Guide/References/centre_technique.jpg)](atelier_luma/Guide/References/centre_technique.jpg)

Dans [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg), sélectionne un modèle pour [repérer ses prérequis dans les trois arbres](atelier_luma/Guide/References/suivi_tour.jpg). La fiche de droite propose la prochaine recherche à effectuer. **Luciole** est disponible dès le départ. Les neuf autres modèles s’achètent à l’usine une fois leurs recherches terminées.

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

Répare l’**Usine** à Port-Croissant et clique dessus. Les dix modèles défilent horizontalement, deux fiches à la fois. Fais glisser la liste ou la barre en dessous, ou utilise les flèches, la molette ou le pavé tactile.

Chaque modèle payant coûte **10 pièces** une seule fois pour les 30 cartes. Les sept [modèles marqués « Pas encore jouable »](atelier_luma/Guide/References/modeles_usine.jpg) restent acquis dans l’usine. Seules Luciole, Givre et Comète apparaissent dans le bandeau de construction.

[![Liste des tours de l’usine avec les améliorations de Luciole et Givre en vente](atelier_luma/Guide/References/usine.jpg)](atelier_luma/Guide/References/usine.jpg)

Les trois tours jouables ont leurs propres [améliorations](atelier_luma/Guide/References/ameliorations.jpg). Chaque palier coûte **10 pièces** et s’applique aux tours déjà posées et aux prochaines.

- **Portée** et **vitesse de tir** gagnent chacune 10 % par palier, jusqu’à 30 %.
- **Niveau max.** passe de 3 à 4 puis à 5. Sélectionne ensuite chaque tour sur la carte pour la [monter au niveau 5](atelier_luma/Guide/References/niveau5.jpg).

## Un seul solde d’or

Tu commences avec **0 or**. Installe la première Luciole gratuitement dans le jardin. Si tu arrêtes les sept premières créatures, tu gagnes 80 pièces. Le butin des créatures, les bonus de vague et les [revenus de la ville](atelier_luma/Guide/References/revenu.jpg) alimentent le même solde. Tu commences la carte suivante avec **exactement le solde restant**.

Ouvre **Skins** ou appuie sur **S**. Sélectionne un skin dans la liste de droite. Clique sur la grande illustration pour [agrandir l’aperçu](atelier_luma/Guide/References/BleuNuit/apercu.webp), ou sur [**Comparer**](atelier_luma/Guide/References/BleuNuit/comparaison.webp) pour voir la sélection à côté du skin équipé. [**Mes skins**](atelier_luma/Guide/References/BleuNuit/equipement.webp) affiche les neuf apparences équipées et te ramène à la collection de ton choix. Chaque achat équipe le skin sur les 30 cartes. Tu peux ensuite changer gratuitement d’apparence.

| Onglet | Apparences et prix |
| --- | --- |
| Tours → [Collection du bois](atelier_luma/Guide/References/BleuNuit/skins.webp) | Luciole pour 120 pièces, Givre pour 180 et Comète pour 240 |
| Tours → [Jardin de minuit](atelier_luma/Guide/References/BleuNuit/minuit.webp) | Belle-de-nuit pour Luciole (120), Aurore boréale pour Givre (180) et Éclipse pour Comète (240) |
| Tours → [Récif enchanté](atelier_luma/Guide/References/BleuNuit/recif.webp) | Perle du lagon pour Luciole (120), Corail givré pour Givre (180) et Nautile pour Comète (240) |
| [Pilotes](atelier_luma/Guide/References/BleuNuit/zelie.webp) | Six pilotes en tenue classique gratuite. Lunaire et Amanite coûtent chacune 240 pièces par pilote. |
| [Serre](atelier_luma/Guide/References/BleuNuit/serre.webp) | Classique incluse. Lagon, Canopée et Éclipse à 1 pièce chacune pour les tests. |
| [Ville](atelier_luma/Guide/References/BleuNuit/ville.webp) | Lagon, Canopée et Éclipse pour le Centre, l’Usine, le Laboratoire et l’Atelier des modules à 1 pièce par skin |

Choisis une collection avec **↑** ou **↓** dans l’onglet **Tours**. Tu peux équiper [Jardin de minuit](atelier_luma/Guide/References/minuit_tir.jpg), [Récif enchanté](atelier_luma/Guide/References/recif_tir.jpg) ou mélanger les trois collections. Utilise **Retirer le skin** sur la carte du skin actif pour retrouver l’apparence d’origine.

Clique sur le **portrait en bas à gauche** pour [choisir ton pilote](atelier_luma/Guide/References/choix_pilote.jpg). Le Guide, [Zélie](atelier_luma/Guide/References/guide_zelie.jpg), [Tao](atelier_luma/Guide/References/guide_tao.jpg), [Alba](atelier_luma/Guide/References/guide_alba.jpg), [Nils](atelier_luma/Guide/References/guide_nils.jpg) et [Mei](atelier_luma/Guide/References/guide_mei.jpg) sont gratuits et ont les mêmes capacités. Chaque pilote retrouve sa dernière tenue. Pour en changer, ouvre [**Skins → Pilotes**](atelier_luma/Guide/References/BleuNuit/zelie.webp).

[![La serre classique et ses trois variantes en boutique](atelier_luma/Guide/References/BleuNuit/serre.webp)](atelier_luma/Guide/References/BleuNuit/serre.webp)

La campagne de la Citadelle utilise un profil neuf dans `user://citadelle.cfg`. Les sauvegardes précédentes restent sur disque. Le jeu ne reprend aucun achat, record ou réglage. Les anciennes serres Lunaire et Amanite sont retirées sans remboursement.

## Reprendre ou repartir de zéro

À la perte du dernier cœur, le jeu [restaure ton point de départ](atelier_luma/Guide/References/point_de_depart.jpg). Tu retrouves l’or, la ville et les skins que tu avais en arrivant sur cette carte. [La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes, avec 12 cœurs et tous les socles libres. Clique sur **Réessayer** pour repartir immédiatement.

Dans le [menu de pause](atelier_luma/Guide/References/pause.jpg), **Reprendre** te ramène à la partie en cours. **Recommencer** relance la carte à la première vague avec ton solde actuel et les emplacements libres. **Cartes et bestiaire** permet de choisir une autre carte.

**Nouvelle partie → Tout effacer** [réinitialise la progression](atelier_luma/Guide/References/nouvelle_partie.jpg) sur toutes les cartes. Tu repars [au jardin avec 0 or](atelier_luma/Guide/References/zero_jardin.jpg), le port en ruine, les apparences classiques et les neuf socles libres. Les réglages de son et d’affichage restent inchangés.

## Niveau 1 · Le jardin d’éveil

Si tu as moins de 75 pièces et aucune tour dans le jardin, sélectionne **Luciole** et place-la gratuitement sur le socle de ton choix. Elle peut arrêter les sept premières créatures et te rapporter 80 pièces avec le bonus de vague.

[![Le jardin et ses neuf socles libres](atelier_luma/Guide/References/zero_jardin.jpg)](atelier_luma/Guide/References/zero_jardin.jpg)

## Portée et vague finale

Clique sur un **+** libre pour voir la portée de Luciole. Avec une tour sélectionnée, le cercle suit sa portée réelle, améliorations de l’usine comprises. Le jaune indique [les portions du chemin à portée de tir](atelier_luma/Guide/References/portee_citadelle.jpg).

Chaque boss retire 12 cœurs s’il atteint la serre.

| Carte | Boss | Comment le contrer |
| --- | --- | --- |
| 05 | Roi Pom | Concentre tes Lucioles sur les virages qu’il traverse à vitesse constante. |
| 10 | Mycélios | À mi-vie, son chapeau rougit et il accélère de 40 %. Garde Givre pour le retour. |
| 15 | Sirocco | Détruis les deux wagons avec Comète pour réduire la protection du chef. |
| 20 | Amirale Floé | Profite des haltes pour la viser. Les Glissous perdent leur protection en la dépassant. |
| 25 | Dame Azalée | Détruis les bourgeons avant leur floraison pour éviter une nouvelle troupe de Pom. |
| 30 | Umbro | Vise le porteur du champ, concentre tes tirs quand il se soigne et freine sa charge avec Givre. |

Les fiches reprennent aussi les pistes du catalogue de recherche. Les trois tours utilisables au combat restent **Luciole**, **Givre** et **Comète**.

## Atelier graphique

Consulte les [planches, exemples et palettes](atelier_luma/COMMENCER_ICI.md) ou compare un PNG ou un WebP aux dessins du jardin avec la scène dédiée.

```sh
godot --path . res://atelier_luma/atelier.tscn
```

## Développer

- [Commandes, tests et export](LISEZ-MOI.md)
- [Architecture et ajout de niveaux, tours, créatures et thèmes](ARCHITECTURE.md)
