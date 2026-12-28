# LUMA · Atlas de la Citadelle

Tower defense 2D en GDScript, testé avec Godot 4.7.2. Défends la serre pendant **8, 12 ou 15 vagues par carte** en combinant les neuf modèles de tours. Seule Luciole est disponible au départ.

[**Guide d’équilibrage et styles de jeu**](GUIDE_EQUILIBRAGE.md) · [Rapport interactif](EQUILIBRAGE.html) · [Tableaux et règles de calcul](EQUILIBRAGE.md)

Les simulations d’équilibrage de ces guides précèdent la refonte des chemins et l’allongement des vagues.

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

Le bandeau du bas affiche les neuf tours avec leur prix et leur raccourci de **1 à 9**. Survole une tour pour lire son nom, son rôle et les étapes de déblocage. Pour construire, fais glisser une tour vers un **+** ou clique sur la tour puis sur le **+**.

Clique sur le bouton de vitesse ou appuie sur **V** pour passer de **×1** à **×2**, **×3**, **×4** puis **×5**. Un nouvel appui rétablit **×1**. Le jeu enregistre ton meilleur score pour chaque niveau.

## Ciblage des tours

Au **Centre technologique**, dans **Armement**, étudie **Mécanique d’armement** pour **95 or**, puis [**Ciblage**](atelier_luma/Guide/References/recherche_ciblage.jpg) pour **155 or**. Tant que le cadenas est affiché, Luciole et Comète visent l’ennemi le plus avancé. L’achat active les réglages sur les tours déjà posées et les prochaines, sur toutes les cartes.

Sélectionne une **Luciole** ou une **Comète**, puis clique sur [**Ciblage**](atelier_luma/Guide/References/ciblage.jpg) ou appuie sur **T**. Choisis **Plus avancé**, **Plus proche**, **Moins de PV** ou **Plus de PV**. Les deux derniers comparent les points de vie restants en valeur brute. Un [réticule jaune](atelier_luma/Guide/References/cible_en_jeu.jpg) indique la cible de la tour sélectionnée.

Tu peux ajouter **Priorité aux ennemis stratégiques** à chacun des quatre modes. Un bouclier apparaît alors à côté de l’icône du mode. Ce réglage permet de viser en premier les soutiens comme Lampion, Boréole et Carillon. Quand son aimant est actif, Aimantin attire les tirs de Luciole, quelle que soit sa priorité.

Les deux réglages s’appliquent immédiatement à la tour sélectionnée. Ferme le menu pour reprendre la partie. Le bouton **Appliquer sur les tours** suivi du nom du modèle transmet tes réglages aux tours du même modèle déjà posées et aux constructions futures, y compris sur les autres cartes. Avec **Neutralisation individuelle**, Givre privilégie toujours les ennemis stratégiques, même avant la recherche **Ciblage**. Le mode choisi les départage et sert aussi en leur absence.

## Cartes et bestiaire

Appuie sur **B** ou ouvre **Pause → Cartes et bestiaire**. Chaque planète donne accès à **cinq cartes**. Clique sur une planète pour voir ses trois premières cartes, puis [fais défiler la rangée](atelier_luma/Guide/References/Cartes/defilement.webp) pour découvrir les deux suivantes. Le compteur à côté du nom du biome indique ta position.

Au clavier, utilise **← →** pour changer de carte et **Maj + ← →** pour changer de biome. Les touches **1 à 9** sélectionnent les niveaux 01 à 09 et **Maj + 1 à 9** les niveaux 10 à 18. **Début** et **Fin** rejoignent les niveaux 01 et 30. Appuie sur **Entrée** pour jouer.

Les étoiles indiquent ton record. L’atlas ouvre la fiche de la nouvelle créature de chaque carte. Sélectionne un numéro de vague éclairé pour voir [ses effectifs et ses points de vie](atelier_luma/Guide/References/Bestiaire/sautille.webp). Clique sur le grand portrait ou appuie sur **V** pour parcourir les variantes disponibles. Le bouton [**Stratégies**](atelier_luma/Guide/References/Bestiaire/strategies.webp) ou la touche **S** affiche sa capacité et deux tactiques.

[![Le huit céleste, quatrième carte de la Lune de nacre](atelier_luma/Guide/References/Cartes/huit.webp)](atelier_luma/Guide/References/Cartes/huit.webp)

### Les 30 cartes et leurs boss

Dans chaque biome, les deux premières cartes comptent **8 vagues**, les deux suivantes **12** et la cinquième **15**. Une vague se joue d’une traite. Les créatures se regroupent puis s’espacent, avec 34 à 90 secondes de jeu entre la première et la dernière apparition programmée. Tu touches le butin à chaque élimination, puis la prime et le revenu de la ville à la fin de la vague.

Les cartes 1, 2 et 6 ont un seul portail. Ailleurs, les créatures alternent entre les deux, trois ou quatre entrées qui rejoignent la même serre. Les portails colorés sont ouverts. Les portails grisés indiquent leur vague d’ouverture. Sur la carte 29, les quatre fonctionnent dès le départ. Sur la carte 30, deux sont ouverts au départ, puis les autres s’activent aux vagues 6 et 11.

Les quatre premières cartes de chaque biome présentent une nouvelle espèce dès la première vague. Sur les cartes 1, 6 et 16, une deuxième espèce arrive à la vague 2. Dès la carte 6, des ennemis de chaque biome précédent rejoignent les groupes locaux. La cinquième carte du biome réunit les espèces locales et révèle le boss à la vague 15. Clique sur un biome pour voir son bestiaire ou sur une carte pour examiner son terrain.

| Biome | Carte 1 | Carte 2 | Carte 3 | Carte 4 | Carte 5 · Boss |
| --- | --- | --- | --- | --- | --- |
| [Lune de nacre](atelier_luma/Guide/References/Bestiaire/carte_05.webp) | **Pom et Carapace**<br>[01 · Le jardin d’éveil](atelier_luma/Guide/References/jeu_niveau_01.jpg) | **Filou**<br>[02 · Le sillon d’opale](atelier_luma/Guide/References/jeu_niveau_02.jpg) | **Pogo**<br>[03 · Les trois cratères](atelier_luma/Guide/References/jeu_niveau_03.jpg) | **Sautille**<br>[04 · Le huit céleste](atelier_luma/Guide/References/Cartes/huit.webp) | **Roi Pom**<br>[05 · Le croissant de lune](atelier_luma/Guide/References/Cartes/croissant.webp) |
| [Nuit des lucioles](atelier_luma/Guide/References/Bestiaire/carte_10.webp) | **Méduse et Bouchon**<br>[06 · La clairière étoilée](atelier_luma/Guide/References/Cartes/clairiere.webp) | **Vifollet**<br>[07 · Le bois des lanternes](atelier_luma/Guide/References/Cartes/bois.webp) | **Moussu**<br>[08 · La forêt luminescente](atelier_luma/Guide/References/Cartes/foret.webp) | **Lampion**<br>[09 · La farandole des feux](atelier_luma/Guide/References/Cartes/farandole.webp) | **Mycélios**<br>[10 · Le grand chêne](atelier_luma/Guide/References/Cartes/chene.webp) |
| [Désert solaire](atelier_luma/Guide/References/Bestiaire/carte_15.webp) | **Galéo**<br>[11 · Les dunes jumelles](atelier_luma/Guide/References/Cartes/dunes.webp) | **Figuine**<br>[12 · L’oasis du sphinx](atelier_luma/Guide/References/Cartes/desert.webp) | **Chapardeur**<br>[13 · Les aiguilles d’or](atelier_luma/Guide/References/Cartes/aiguilles.webp) | **Sablot**<br>[14 · Le sablier solaire](atelier_luma/Guide/References/Cartes/sablier.webp) | **Sirocco**<br>[15 · L’éclair de midi](atelier_luma/Guide/References/Cartes/eclair.webp) |
| [Banquise céleste](atelier_luma/Guide/References/Bestiaire/carte_20.webp) | **Perline et Duvet**<br>[16 · Le pont de givre](atelier_luma/Guide/References/Cartes/pont.webp) | **Moumoute**<br>[17 · Le glacier orbital](atelier_luma/Guide/References/Cartes/glacier.webp) | **Glissou**<br>[18 · Les volutes polaires](atelier_luma/Guide/References/Cartes/volutes.webp) | **Boréole**<br>[19 · Les cristaux jumeaux](atelier_luma/Guide/References/Cartes/cristaux.webp) | **Amirale Floé**<br>[20 · La grande fissure](atelier_luma/Guide/References/Cartes/fissure.webp) |
| [Jardins du couchant](atelier_luma/Guide/References/Bestiaire/carte_25.webp) | **Ruchou**<br>[21 · Le sentier des pétales](atelier_luma/Guide/References/Cartes/petales.webp) | **Carillon**<br>[22 · Les deux lanternes](atelier_luma/Guide/References/Cartes/lanternes.webp) | **Duolys**<br>[23 · Le ruban de soie](atelier_luma/Guide/References/Cartes/ruban.webp) | **Le Transporteur**<br>[24 · Le cœur du jardin](atelier_luma/Guide/References/Cartes/coeur.webp) | **Dame Azalée**<br>[25 · La fleur de lotus](atelier_luma/Guide/References/Cartes/lotus.webp) |
| [Citadelle de l’éclipse](atelier_luma/Guide/References/Bestiaire/carte_30.webp) | **Noctin**<br>[26 · Les remparts de braise](atelier_luma/Guide/References/Cartes/remparts.webp) | **Frisson**<br>[27 · Les griffes de l’ombre](atelier_luma/Guide/References/Cartes/griffes.webp) | **Fourgon des Chapardeurs**<br>[28 · La herse écarlate](atelier_luma/Guide/References/Cartes/herse.webp) | **Aimantin**<br>[29 · Le sceau de braise](atelier_luma/Guide/References/Cartes/sceau.webp) | **Umbro**<br>[30 · La dernière porte](atelier_luma/Guide/References/Cartes/porte.webp) |

Le premier coup fait bondir **Pogo**. Place une deuxième tour à sa réception. **Bouchon** attire les tirs directs pendant deux secondes après sa première blessure. Les explosions de Comète touchent aussi son escorte. Touche **Duvet** dès la sortie du portail pour empêcher sa laine de s’épaissir.

Sur chaque carte à plusieurs portails, les flèches animées montrent les trajets ouverts avant la première vague. Chaque voie reste indépendante jusqu’à la serre. Répartis tes tours entre les entrées et cherche les virages qui permettent de tirer deux fois sur la même cible.

Les six îles comptent **1 204 socles**. Sur chaque carte à plusieurs portails, au moins un socle permet à une Luciole de rang 1 de défendre deux voies. Sur les trois cartes à portail unique, cherche les virages qui font repasser les créatures à portée de la même tour. Vérifie la portée avant de construire. Sur chaque carte, utilise les boutons de droite, la molette ou le pincement pour [zoomer](atelier_luma/Guide/References/zoom_glacier.jpg) jusqu’à ×2,5. Glisse le terrain pour le déplacer. **0** rétablit la vue d’ensemble.

## Ma ville

Avant la première vague ou entre deux vagues, clique sur la **serre** au bout du chemin pour ouvrir ta ville. Le bouton **Ma ville** est aussi disponible après une défaite. À la fin de la carte, tu peux utiliser la touche **C**. Pendant une vague, la ville reste verrouillée même en pause.

Tu arrives à [Port-Croissant en ruine](atelier_luma/Guide/References/ville.jpg). Choisis un lieu, consulte sa [fiche](atelier_luma/Guide/References/ville_fiche.jpg), puis clique sur **Réparer**. Les **44 lieux** coûtent de 85 à 1 120 pièces et rapportent de 1 à 21 pièces chacun par vague défendue, boss compris. La ville est commune aux 30 cartes.

À **25, 50, 75 et 100** points de bonheur, tu gagnes chaque fois **25 pièces de plus par vague défendue**. Les quatre bonus se cumulent. Avec les 44 lieux réparés et 100 de bonheur, la ville rapporte **469 pièces par vague défendue**.

Répare le phare et la gare des navettes pour rejoindre la Baie d’Écume. Clique sur **Repérer** ou appuie sur **R** pour cadrer le prochain lieu. Un second appui ouvre sa fiche. À chaque réparation, le socle de l’île reprend des couleurs et les habitants reviennent. Clique sur la planète dans le bandeau pour consulter le [bonheur de chaque île](atelier_luma/Guide/References/ville_bonheur.jpg).

[![Les cinq îles et leurs 44 lieux restaurés](atelier_luma/Guide/References/ville_complete.jpg)](atelier_luma/Guide/References/ville_complete.jpg)

Dans **Ma ville**, ouvre **Skins** ou appuie sur **S**. Le [Centre technologique](atelier_luma/Guide/References/ville_centre.jpg), l’Usine, le Laboratoire génétique et l’Atelier des modules ont chacun un skin classique inclus et trois variantes à **160 pièces** chacune. Tu peux [mélanger les collections](atelier_luma/Guide/References/ville_melange.jpg). Si tu choisis un skin avant de réparer son bâtiment, il apparaît une fois les travaux terminés.

[**L’Atelier des modules**](atelier_luma/Guide/References/atelier_modules.jpg) se trouve aux Docks, juste au-dessus de l’Usine. Pour le réparer, achète **Assemblage modulaire** au Centre après **Mécanique d’armement**. Une fois réparé, il s’ouvre aussi avec le raccourci **Atelier**. Les [**56 modules**](MODULES.txt) se répartissent en **10 familles**. Tu peux en fabriquer 55. Les modules liés à une espèce apparaissent après sa découverte. Le filtre **Fabricables** tient compte des prérequis et de ton or disponible. Tu peux **fabriquer gratuitement les Constellations** dès leur découverte. Les autres fabrications coûtent entre **245 et 705 pièces**. Chaque module fabriqué reste dans ta collection. À 100 de bonheur, la ville offre **Harmonie de l’archipel**. Ce module compatible avec toutes les tours augmente leur cadence de 8 % par modèle différent posé, jusqu’à 40 %.

Dans **Skins → Tours**, la jauge **Constellations** suit tes achats, y compris ceux déjà enregistrés. L’Atelier révèle **Collection vivante** à 5 skins de tours, **Esprit de famille** à 15, **Maîtrise artistique** à 25 et **Fil de lumière** à 35. Les apparences classiques, les pilotes et les bâtiments sont exclus. Chaque module peut équiper une seule tour par carte. Les quatre peuvent être actifs ensemble.

Chaque tour accepte **deux modules différents**. À l’Usine, ouvre un emplacement sur un modèle compatible que tu possèdes. Avant ou entre les vagues, sélectionne un module fabriqué et touche un emplacement sous le nom du modèle. Touche à nouveau le même emplacement pour retirer le module gratuitement. Pour personnaliser une seule tour, sélectionne-la sur la carte, ouvre **Ma ville → Atelier** et utilise les cases **Socle**. Le modèle garde ses réglages d’une carte à l’autre. Le socle retrouve les réglages du modèle si tu lui redonnes la même paire.

Après avoir étudié **Assemblage modulaire** au Centre, tu peux réparer le [**Laboratoire génétique**](LISEZ-MOI.md#laboratoire-génétique) pour **235 pièces**, même si l’Usine et l’Atelier sont encore en ruine. Il garde une fiche sur chaque espèce dès la première rencontre. Choisis l’une des **10 études** et paie **85 à 310 pièces** pour la lancer. Une seule étude peut être en cours. Seules les éliminations de l’espèce ciblée après le lancement comptent. Une fois l’objectif atteint, retourne au labo et clique sur **Valider l’étude** pour débloquer la fabrication des modules associés.

### Centre technologique

Répare le **Centre technologique**, puis clique sur **Centre** à gauche de la carte pour explorer les 21 recherches d’**Armement**, de **Chimie** et d’**Énergétique**. Les recherches coûtent de **95 à 220 pièces** chacune. **Mécanique d’armement** permet de reconstruire l’**Usine** en ville pour **285 pièces**. Luciole est disponible dès le départ.

[![Les trois arbres et la fiche de mécanique d’armement](atelier_luma/Guide/References/centre_technique.jpg)](atelier_luma/Guide/References/centre_technique.jpg)

Dans [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg), sélectionne un modèle pour [repérer ses prérequis dans les trois arbres](atelier_luma/Guide/References/suivi_tour.jpg). La fiche de droite propose la prochaine recherche à effectuer. **Luciole** est disponible dès le départ. Les huit autres modèles s’achètent à l’usine une fois leurs recherches terminées.

| Modèle | Recherches à terminer, prérequis compris | Construction sur la carte |
| --- | --- | --- |
| Luciole | Aucune | 75 pièces |
| Givre | Dispersion des fluides, Cryogénie | 100 pièces |
| Comète | Mécanique d’armement, Calcul balistique, Explosifs | 150 pièces |
| Canon lourd | Mécanique d’armement, Balistique lourde | 135 pièces |
| Sniper | Mécanique d’armement, Calcul balistique, Optique de précision | 140 pièces |
| Railgun | Mécanique d’armement, Balistique lourde, Stockage haute puissance, Champs électromagnétiques | 155 pièces |
| Artillerie | Mécanique d’armement, Balistique lourde, Calcul balistique, Explosifs | 180 pièces |
| Tour IEM | Stockage haute puissance, Champs électromagnétiques | 105 pièces |
| Tour inhibitrice | Dispersion des fluides, Inhibiteurs cellulaires | 100 pièces |

[Givre classique](atelier_luma/Guide/References/givre_classique.jpg) porte une couronne de glace. La [boule de feu de Comète](atelier_luma/Guide/References/comete_vol.jpg) laisse une traînée de flammes et de braises le long de sa trajectoire courbe. À la [déflagration](atelier_luma/Guide/References/comete_impact.jpg), l’onde au sol indique la zone touchée.

### Usine

Répare l’**Usine** à Port-Croissant et clique dessus. Sélectionne l’un des neuf modèles en bas de l’écran ou parcours les fiches avec les flèches ou la molette.

Les modèles sont achetés une seule fois pour les 30 cartes. **Givre coûte 360 pièces** et **Comète 485**. Tu peux poser chaque modèle dès son acquisition. Le [rapport](EQUILIBRAGE_2026-12-24.html#armes) détaille les prix et les dégâts des cinq rangs.

[![Liste des tours de l’usine avec les améliorations de Luciole et Givre en vente](atelier_luma/Guide/References/usine.jpg)](atelier_luma/Guide/References/usine.jpg)

Les neuf modèles ont leurs propres [améliorations](atelier_luma/Guide/References/ameliorations.jpg). Chaque palier coûte de **120 à 750 pièces** et s’applique aux tours déjà posées et aux prochaines.

- **Portée** gagne 6 % par palier, jusqu’à 18 %. **Artillerie** a une portée infinie dès la pose. Elle tire toutes les 1,8 s avant les bonus de cadence, pour 36, 58, 90, 125 et 216 dégâts du niveau 1 au niveau 5. Ses paliers augmentent le rayon d’explosion, y compris pour le Tapis de bombes. La **vitesse de tir** gagne 10 % par palier, jusqu’à 30 %.
- **Niveau max.** passe de 3 à 4 puis à 5 et augmente les dégâts de tous les rangs de 12 % puis de 24 % au total. Sélectionne ensuite chaque tour sur la carte pour la [monter au niveau 5](atelier_luma/Guide/References/niveau5.jpg).
- La ligne **Modules** se déverrouille une fois l’Atelier réparé et au moins un module débloqué. Le premier emplacement coûte **180 pièces** par modèle et le second **360**.

### Spécialiser Luciole

Une fois le niveau 5 débloqué à l’usine, sélectionne une Luciole de niveau 4 et clique sur **Spécialiser**. La partie se met en pause. Le choix coûte **270 pièces** et fait passer cette Luciole au niveau 5. L’autre branche se verrouille pour cette tour. Deux Lucioles sur la même carte peuvent faire des choix différents.

- **Tir double** frappe deux ennemis distincts à pleine puissance selon la priorité de ciblage. Face à un seul ennemi, Luciole tire une fois.
- **Travail d’équipe** inflige **50 % de dégâts de base supplémentaires** aux ennemis ralentis, contrôlés ou affaiblis. Le bonus s’applique une fois, même si plusieurs malus sont actifs. Le tir devient rouge quand il bénéficie du bonus.

### Spécialiser Givre

Au niveau 4, clique sur **Spécialiser** pour passer au niveau 5. Les **235 pièces** couvrent le niveau et la spécialisation. Chaque Givre garde son choix jusqu’à sa vente ou à la fin de la partie.

- **Ralentissement constant** déchaîne un vent glacial dans le rayon de la tour. Chaque ennemi ralentit de **52 %** dès son entrée et retrouve sa vitesse en sortant, sauf si un autre malus le freine encore. Les dégâts de zone gardent leur cadence habituelle. Deux tempêtes ne cumulent pas leur ralentissement.
- **Neutralisation individuelle** conserve le souffle de Givre. Chaque onde inflige ses dégâts à tous les ennemis à portée et les ralentit de **52 %** pendant **1,32 s**. La prison de glace se recharge en **3 s**, indépendamment du souffle. Dès qu’elle est prête, elle gèle un ennemi pendant **0,8 s** en privilégiant les cibles stratégiques qui ne sont pas déjà gelées. La cible ne bouge plus et ses pouvoirs sont suspendus. Les autres tours peuvent la frapper et **Travail d’équipe** profite du gel. Les boss résistent au froid et se libèrent plus vite.

### Spécialiser Comète, Sniper et la Tour inhibitrice

Clique sur **Spécialiser** au niveau 4. Le prix inclut le passage au niveau 5. Chaque socle garde son choix et verrouille l’autre option. Si le niveau 5 était déjà payé dans une ancienne sauvegarde, le choix est gratuit.

| Tour | Prix | Spécialisation | Effet |
|---|---|---|---|
| Comète | 360 | **Brasier** | Le projectile embrase le sol à l’impact. Pendant 2 s, les ennemis dans le feu subissent 28 % des dégâts du tir toutes les 0,5 s. |
| Comète | 360 | **Cercle de feu** | Tous les ennemis à portée brûlent en continu, chacun pour environ 145 dégâts par seconde de base. Les dégâts du cercle cessent dès la sortie de la zone. |
| Sniper | 320 | **Œil du ciel** | Portée infinie sur toutes les voies. Les priorités de ciblage restent disponibles. |
| Sniper | 320 | **Tableau de chasse** | Le tir devient rouge quand il élimine un ennemi. Chaque élimination de ce Sniper depuis sa construction ajoute 3 % des dégâts de base. Le compteur passe d’une vague à l’autre et repart à zéro à la revente. |
| Tour inhibitrice | 230 | **Transfert** | Bloquer un soin, une régénération, une aura de Lampion ou la phase de Frisson donne +25 % de dégâts aux autres tours à portée pendant 3 s. Les activations suivantes renouvellent la durée. |
| Tour inhibitrice | 230 | **Inversion** | Chaque PV que le soin ou la régénération aurait rendu inflige un point de dégâts purs. Plusieurs tours ne peuvent inverser le même soin qu’une fois. |

### Spécialiser la Tour IEM, l’Artillerie et le Canon lourd

Le niveau 5 inclut un seul choix par tour. Une capacité **Auto** se lance dès qu’elle est prête et qu’un ennemi est à portée. Les tirs ordinaires continuent pendant sa recharge. Sélectionne la tour pour voir le temps restant. Un effet **Passif** s’applique quand sa condition est remplie.

| Tour | Prix | Spécialisation | Effet |
|---|---|---|---|
| Tour IEM | 240 | **Bombe magnétique** · Auto, 8 s | Après 0,4 s de vol, la bombe attire les ennemis proches pendant 1 s, puis explose et inflige deux fois les dégâts de base. |
| Tour IEM | 240 | **Court-circuit** · Passif | Couper un champ actif ou retirer des charges de protection étourdit leur propriétaire pendant 1 s. La résistance au contrôle réduit cette durée. |
| Artillerie | 390 | **Bombe écrasante** · Passif | Les explosions traversent blindages et boucliers et réduisent les soins et la régénération de 75 % pendant 4 s. |
| Artillerie | 390 | **Tapis de bombes** · Auto, 12 s | Huit frappes espacées de 0,28 s remontent la voie vers le portail, en suivant ses virages. |
| Canon lourd | 325 | **Empalement** · Passif | Chaque obus qui inflige des dégâts se plante dans sa victime. Au troisième, l’explosion ajoute les dégâts cumulés des trois obus. |
| Canon lourd | 325 | **Regroupement** · Passif | La cible s’arrête pendant 0,75 s et bloque les ennemis qui la suivent sur sa voie. Sa mort libère immédiatement le passage. |

### Spécialiser le Railgun

Les **355 pièces** du niveau 5 couvrent l’un des deux passifs. Les deux conservent la portée de visée et la cadence du Railgun. La cible principale reçoit les dégâts du tir et chaque autre impact inflige 75 % des dégâts de base, avant les modules et les protections.

- **Rebond mural** prolonge le tir jusqu’au bord du terrain, même au-delà du cercle de visée. Le rayon rebondit une fois et s’arrête au bord suivant. Un ennemi traversé à l’aller puis au retour subit deux impacts.
- **Tir guidé** suit les virages de la voie depuis la cible vers son portail. Il traverse les ennemis rencontrés jusqu’à la première sortie de portée, même si le chemin repasse ensuite près de la tour.

## Un seul solde d’or

Tu commences avec **0 or**. Installe la première Luciole gratuitement dans le jardin. Si tu arrêtes les 21 Pom de la première vague, tu gagnes 89 pièces. Le butin des créatures, les bonus de vague et les [revenus de la ville](atelier_luma/Guide/References/revenu.jpg) alimentent le même solde. Tu commences la carte suivante avec **exactement le solde restant**.

Sur les autres cartes, **avant de lancer la vague 1**, si tu as posé moins de tours que de portails actifs en vague 1 et que tu ne peux payer aucune de tes tours, tu peux emprunter pour poser **jusqu’à une tour par portail actif**. Avec 20 pièces, une Luciole à 75 fait passer ton solde à **−55**. Tes prochains gains remboursent les 55 pièces, sans intérêt ni pénalité. Une fois la vague 1 lancée, le prêt n’est plus disponible pour le reste des vagues.

Ouvre **Skins** ou appuie sur **S**. Sélectionne un skin dans la liste de droite. Clique sur la grande illustration pour [agrandir l’aperçu](atelier_luma/Guide/References/BleuNuit/apercu_tour.jpg), ou sur [**Comparer**](atelier_luma/Guide/References/BleuNuit/comparaison_tours.jpg) pour voir la sélection à côté du skin équipé. [**Mes skins**](atelier_luma/Guide/References/BleuNuit/mes_skins.jpg) affiche les quinze apparences équipées et te ramène à la collection de ton choix. Chaque achat équipe le skin sur les 30 cartes. Tu peux ensuite changer gratuitement d’apparence.

| Onglet | Apparences et prix |
| --- | --- |
| [Tours](atelier_luma/Guide/References/BleuNuit/tours_modulaires.jpg) | **Les petits pilotes** sont inclus pour les neuf tours. Chaque autre skin coûte 20, 30 ou 40 pièces selon la tour. |
| [Pilotes](atelier_luma/Guide/References/BleuNuit/zelie.webp) | Six pilotes en tenue classique gratuite. Lunaire et Amanite coûtent chacune 240 pièces par pilote. |
| [Serre](atelier_luma/Guide/References/BleuNuit/serre.webp) | Classique incluse. Lagon, Canopée et Éclipse à 160 pièces chacune. |
| [Ville](atelier_luma/Guide/References/BleuNuit/ville.webp) | Lagon, Canopée et Éclipse pour le Centre, l’Usine, le Laboratoire et l’Atelier des modules à 160 pièces par skin |

Dans **Tours**, choisis une tour à droite pour voir [ses sept apparences à gauche](atelier_luma/Guide/References/BleuNuit/familles_comete.jpg). Clique sur le nom d’une famille ou utilise **↑** et **↓**. La coche verte indique le skin équipé. **Retirer le skin** rétablit [le petit pilote](atelier_luma/Guide/References/petits_pilotes.jpg) de la tour choisie. [Le souffle de Givre](atelier_luma/Guide/References/givre_pilote.jpg) reste le même dans chaque famille.

[Voir la planche des sept familles de tours](atelier_luma/Guide/References/tours_70.jpg)

Clique sur le **portrait en bas à gauche** pour [choisir ton pilote](atelier_luma/Guide/References/choix_pilote.jpg). Le Guide, [Zélie](atelier_luma/Guide/References/guide_zelie.jpg), [Tao](atelier_luma/Guide/References/guide_tao.jpg), [Alba](atelier_luma/Guide/References/guide_alba.jpg), [Nils](atelier_luma/Guide/References/guide_nils.jpg) et [Mei](atelier_luma/Guide/References/guide_mei.jpg) sont gratuits et ont les mêmes capacités. Chaque pilote retrouve sa dernière tenue. Pour en changer, ouvre [**Skins → Pilotes**](atelier_luma/Guide/References/BleuNuit/zelie.webp).

[![La serre classique et ses trois variantes en boutique](atelier_luma/Guide/References/BleuNuit/serre.webp)](atelier_luma/Guide/References/BleuNuit/serre.webp)

La campagne de la Citadelle utilise un profil neuf dans `user://citadelle.cfg`. Les sauvegardes précédentes restent sur disque. Le jeu ne reprend aucun achat, record ou réglage. Les anciennes serres Lunaire et Amanite sont retirées sans remboursement.

## Reprendre ou repartir de zéro

Dans le menu principal, clique sur **Continuer** pour retrouver la carte, la vague, les cœurs et les tours de ta sauvegarde. Si tu as quitté pendant un combat, la partie reprend en pause au moment de la sauvegarde. Clique sur **Reprendre** pour continuer.

Après une [victoire](atelier_luma/Guide/References/victoire.jpg), clique sur **Continuer** ou appuie sur **Entrée** pour lancer la carte suivante avec ton or et ta progression. Au niveau 30, tu peux **Rejouer** ou appuyer sur **B** pour choisir une carte dans **Cartes et bestiaire**.

À la perte du dernier cœur, le jeu [restaure ton point de départ](atelier_luma/Guide/References/point_de_depart.jpg). Tu retrouves l’or, la ville et les skins que tu avais en arrivant sur cette carte. [La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes, avec 12 cœurs et tous les socles libres. Clique sur **Réessayer** pour repartir immédiatement.

Dans le menu de pause, **Retour au menu principal** sauvegarde ta partie et te ramène à l’accueil. **Reprendre** te ramène au jeu. **Recommencer le niveau** relance la carte à la première vague avec ton solde actuel et les emplacements libres. **Cartes et bestiaire** permet de choisir une autre carte.

Ouvre **Paramètres** depuis l’accueil ou la pause pour cocher **Plein écran**, régler la cadence d’affichage, le son, la musique et le jeu en arrière-plan. En jeu, la touche **F** active ou désactive le plein écran. Dans **Pause → Admin**, tu peux activer les achats gratuits (même à 0 or), **Skip story** pour passer l’histoire, et **Victoire automatique** pour terminer la carte dès le lancement d’une vague. Le jeu mémorise ces réglages.

Depuis le menu principal, **Nouvelle Partie → Tout effacer** réinitialise la progression sur toutes les cartes. Tu repars [au jardin avec 0 or](atelier_luma/Guide/References/zero_jardin.jpg), le port en ruine, les apparences classiques et les quinze socles libres. Les réglages de son, d’affichage et du panneau Admin restent inchangés.

## Niveau 1 · Le jardin d’éveil

Si tu as moins de 75 pièces et aucune tour dans le jardin, sélectionne **Luciole** et place-la gratuitement sur le socle de ton choix. Elle peut arrêter les 21 Pom de la première vague et te rapporter 89 pièces avec le bonus de vague.

[![Le jardin et ses quinze socles libres](atelier_luma/Guide/References/zero_jardin.jpg)](atelier_luma/Guide/References/zero_jardin.jpg)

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

Les deux derniers biomes introduisent des groupes rapides, des plaques de blindage et des soins continus. Sur la carte 26, ralentis les Noctins avec Givre ou une Luciole équipée de **Limiteur** avant de les frapper en groupe. Sur la carte 28, préfère des tirs lourds capables de percer le blindage.

Contre la régénération, tu peux couper les soins avec la **Tour inhibitrice**, les réduire de 75 % pendant 3 s avec **Blessure profonde**, ou concentrer assez de tirs sur chaque ennemi pour le vaincre entre deux soins. Le module s’équipe sur Luciole, le Canon lourd, le Sniper et le Railgun. Pour le fabriquer, débloque **Inhibiteurs cellulaires** au Centre et valide **Pulsations de soin** au Laboratoire après avoir rencontré Carillon sur la carte 22.

La campagne ne vérifie jamais le nombre de modèles utilisés. Le [comparatif de stratégies](EQUILIBRAGE.html#strategie) présente les tests réalisés sur les défenses à trois modèles et les campagnes gagnées.

## Labo des modules

Sur Mac, double-clique sur **Labo des modules.command** à la racine du projet. Dans Godot, ouvre [labo_modules.tscn](atelier_luma/labo_modules.tscn) et appuie sur **F6**. Depuis le terminal, lance la scène avec la commande suivante.

```sh
godot --path . res://atelier_luma/labo_modules.tscn
```

Le [labo](atelier_luma/Guide/References/labo_modules.jpg) s’ouvre sur **Batterie de secours**. Le second Pom franchit la limite en pointillés, le voyant de la tour s’allume, puis il s’éteint quand le Pom ressort. La ville du labo a toutes les recherches et son propre portefeuille. Ta sauvegarde reste intacte.

- Clique sur une des **56 icônes** ou ouvre la liste des noms avec **L**. Utilise **↑ ↓** pour changer de module et les portraits ou **1 à 9** pour choisir une tour compatible. Les 247 associations sont disponibles.
- **A** lance ou arrête le défilement des modules. En lecture simple, l’essai tourne en boucle. **R** le reprend au début.
- **E** arrête la lecture sur un instant clé. Appuie à nouveau pour passer aux suivants, par exemple de la flaque acide à sa détonation. Les bandes colorées suivent les voyants et les points marquent les déclenchements.
- Avec **Chambre de réserve**, les neuf tours répètent leur attaque de base après 3 s sans tirer. La seconde frappe inflige 200 % des dégâts. Pour Comète et Artillerie, le premier arrêt montre les deux projectiles en vol. Pour **Tir par salves**, appuie deux fois sur **E** pour examiner chaque tir sur la même cible.
- **C** ou **Associer un module** ouvre la liste des partenaires compatibles. Clique sur le nom pour en changer. L’interrupteur retire ou remet le second module au même instant. **M** bascule uniquement le premier. **Poste isolé** propose déjà un partenaire pour chaque modèle.
- Essaie **Poste isolé + Tir par salves** sur Canon lourd, **Ricochet + Braises persistantes** sur Railgun ou **Dernier souffle + Braises persistantes** sur Luciole. Appuie sur **E** pour examiner les départs et les impacts.
- **Espace** ou un clic dans l’arène met en pause et relance. Fais glisser le curseur, avance ou recule d’une image avec **← →**, ou choisis une vitesse de **×0,25 à ×2**. **Échap** ferme la liste ou quitte le labo.
- **M** alterne entre **Avec** et **Sans** au même instant. Le nombre entre parenthèses donne l’écart de dégâts cumulés avec le témoin, toutes cibles et tours de soutien comprises. Pour **Achats groupés**, le labo compare chaque amélioration du deuxième exemplaire. Appuie sur **E** pour passer du prix du niveau 2 à celui des niveaux 3, 4 et 5.

Les essais utilisent des cibles préparées et un nombre de tirs adapté à chaque condition. La tour testée est au niveau 3 par défaut. **Achats groupés** commence au niveau 1. **Réaction acide** et **Tir de réglage** permettent de comparer Comète au niveau 3 et Comète au niveau 5 spécialisée en Brasier. La mise en scène dépend du premier module. Certains partenaires ont besoin de conditions supplémentaires pour s’activer.

## Labo des attaques

Sur Mac, double-clique sur **Labo des attaques.command** à la racine du projet. Dans Godot, ouvre [labo_attaques.tscn](atelier_luma/labo_attaques.tscn) et appuie sur **F6**. Tu peux aussi le lancer depuis le terminal.

```sh
godot --path . res://atelier_luma/labo_attaques.tscn
```

Le [labo](atelier_luma/Guide/References/labo_attaques.jpg) démarre sur **Comète au rang 5**, à mi-vitesse. Le cartouche doré indique le nom de l’attaque du cinquième rang. Les neuf tours, leurs cinq rangs et leurs sept apparences sont disponibles sans achat. Le labo utilise une partie indépendante et laisse ta sauvegarde intacte.

- Choisis une tour avec **1 à 9** ou **↑ ↓**. Clique dans l’arène pour déplacer la cible et tirer. **Espace** répète le tir.
- Pour Luciole au rang 5, clique sur **Tir double** ou **Travail d’équipe**, ou appuie sur **S** pour alterner. Teste le tir double en **Groupe**. Avec Travail d’équipe, bascule **Cible ralentie** avec **R** et compare les dégâts affichés en haut. Le labo utilise les valeurs de base, sans les bonus de l’usine.
- Pour Givre au rang 5, **S** alterne entre la tempête et la prison de glace. En **Groupe**, le souffle ralentit tout le monde et la prison vise Lampion en priorité même quand les Pom sont plus avancés. Choisis **Mobile** pour observer le ralentissement, l’arrêt et la reprise du mouvement.
- Pour **Comète** (**3**), coupe le tir automatique et déplace la barre de lecture pour suivre le brasier après l’impact. Appuie sur **S** pour essayer le cercle de feu en groupe. Le compteur cumule les dégâts par ennemi sur quatre secondes, puis repart de zéro sans interrompre le feu.
- Pour le **Canon lourd** (**4**), suis les obus jusqu’au troisième impact. Passe à **Regroupement** avec **S** pour observer la file puis la réouverture de la voie.
- Pour **Sniper** (**5**), compare la distance du tir d’Œil du ciel à celle du rang 4. Avec Tableau de chasse, chaque tir abat une cible. **R** rejoue le premier tir.
- Pour le **Railgun** (**6**), le mode **Groupe** place une cible sur le retour du rebond. Clique pour modifier l’angle du tir. Appuie sur **S** pour essayer **Tir guidé**. Le cercle en pointillés montre où le tir s’arrête.
- Pour l’**Artillerie** (**7**), teste **Bombe écrasante** sur Perline avec son bouclier et regarde combien de PV elle récupère sur 100. Avec **Tapis de bombes**, suis les frappes jusqu’au portail violet.
- Pour la **Tour IEM** (**8**), regarde les ennemis converger vers la bombe. Avec **Court-circuit**, utilise **R** pour comparer les tirs avec et sans bouclier.
- Pour la **Tour inhibitrice** (**9**), **R** active ou coupe les soins ennemis. Surveille les dégâts du Sniper allié avec Transfert, puis les PV inversés avec Inversion.
- Appuie sur **M** pour comparer les rangs 4 et 5. En lecture, le nouveau tir part aussitôt. En pause, tu retrouves le même instant après le départ du tir et la même cible.
- Coupe **Tir auto** avec **A** pour déclencher chaque attaque à la main. **C** alterne entre une cible, un groupe et une cible mobile. **J** change le fond.
- Appuie sur **P** pour mettre en pause ou reprendre. **→** avance d’une image. **←** et la barre de lecture isolent le dernier tir et coupent le tir automatique. **Échap** quitte le labo.

## Atelier graphique

Consulte les [planches, exemples et palettes](atelier_luma/COMMENCER_ICI.md) ou compare un PNG ou un WebP aux dessins du jardin avec la scène dédiée.

```sh
godot --path . res://atelier_luma/atelier.tscn
```

## Développer

- [Commandes, tests et export](LISEZ-MOI.md)
- [Architecture et ajout de niveaux, tours, créatures et thèmes](ARCHITECTURE.md)
