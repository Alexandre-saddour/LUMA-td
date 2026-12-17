# LUMA · Le jardin d’éveil

Niveaux 1 à 9 • Godot 4.7.2 Standard • GDScript • Rendu 2D Compatibility

## Ouvrir le jeu

1. Décompresse l’archive complète.
2. Dans le gestionnaire de projets de Godot, choisis **Importer** et sélectionne **project.godot** dans le dossier **LUMA_Godot**.
3. Laisse Godot importer les textures et la police, puis appuie sur **F5** ou clique sur **Exécuter le projet**.
4. Choisis **Luciole**, touche un **+** pour la placer puis appuie sur **Lancer**.

La scène principale **scenes/niveau_01.tscn** associe la carte du jardin à sa définition de niveau. **F5** lance le projet. **F6** lance uniquement la scène ouverte. Le projet fonctionne hors ligne avec Godot standard. Tous les scripts sont en GDScript.

Le [guide d’architecture](ARCHITECTURE.md) explique comment ajouter une carte, un niveau, une tour, une attaque, une créature ou un thème.

Ouvre **Pause → Cartes et bestiaire** pour choisir parmi les neuf niveaux. Confirmer le changement termine la partie en cours. Les écrans de victoire et de défaite proposent aussi deux raccourcis vers les cartes voisines. Chaque niveau conserve son propre record.

Pour ouvrir directement une carte depuis le terminal, lance `godot --path . res://scenes/niveau_02.tscn` ou remplace **02** par le numéro voulu, de **01** à **09**.

## Jouer

Défends la serre pendant douze vagues. Les flèches indiquent le trajet depuis le portail corail. Toutes les cartes commencent avec 12 cœurs et aucune tour. Les trois premières offrent neuf emplacements. Les cartes XL en proposent seize, sauf la Lune des marées XL qui en propose dix-sept. Tu démarres avec **0 or** et une première Luciole offerte dans le jardin. Entre les vagues, prends tout le temps voulu pour préparer tes tours.

- Les trois tours restent visibles dans le bandeau. Si une carte propose plus de trois modèles, fais défiler la liste avec le doigt, la souris, la molette, le pavé tactile ou les flèches. La flèche grisée indique la fin de la liste dans cette direction.
- Choisis une tour puis un **+**, ou touche un emplacement avant de choisir la tour. Tu peux aussi faire glisser la tour vers le haut et la déposer sur un **+**.
- Luciole est disponible dès le départ pour 75 pièces d’or. Pour Givre et Comète, termine les recherches au [Centre technologique](#centre-technologique) puis achète le modèle à l’[usine](#usine). Chaque tour commence au niveau 1 et peut atteindre le niveau 5.
- Dans le jardin, essaie **Luciole sur le socle 02**, entre les deux premiers passages du chemin. Sur la lune des marées, essaie le virage sous le portail pour toucher les groupes au retour.
- Sélectionne une tour pour l’améliorer ou la revendre. La vente demande deux clics. Tu récupères la somme investie avant la première vague puis 75 % de cette somme, arrondis à l’entier inférieur. Pour une Luciole offerte, seules les pièces dépensées en améliorations sont remboursables.
- La douzième vague accueille Mycélios au niveau 3 et le roi Pom sur les huit autres cartes. Chacun retire 12 cœurs s’il atteint la serre. À mi-vie, le chapeau de Mycélios se couvre d’étoiles dorées et sa vitesse augmente de 40 %. Givre peut encore le ralentir.
- Termine avec tous tes cœurs pour obtenir trois étoiles. Le jeu conserve ton meilleur résultat et tes préférences dans `user://archipel.cfg`. Une partie en cours se termine si tu fermes le jeu.

| Commande | Fonction |
| --- | --- |
| 1, 2, 3 sur la carte | Choisir Luciole, Givre ou Comète |
| Tab ou Maj + Tab, puis Entrée | Parcourir les boutons de la carte ou de la pause et valider. Sur une carte à plus de trois modèles, Tab fait défiler les tours. |
| Tab ou flèches au Centre technologique, puis Entrée | Parcourir l’arbre et valider |
| ← et → à l’usine | Faire défiler les fiches des tours |
| Tab, Maj + Tab, ↑ ou ↓ à l’usine, puis Entrée | Parcourir les boutons visibles et valider |
| Flèches et Entrée | Parcourir les emplacements et valider |
| A | Améliorer la tour choisie |
| Espace | Lancer une vague, faire une pause ou reprendre |
| Échap | Annuler, fermer un menu ou faire une pause |
| V | Changer la vitesse des vagues selon le cycle ×1 → ×2 → ×3 → ×4 → ×5 → ×1 |
| S | Ouvrir ou fermer la boutique de skins |
| B | Ouvrir ou fermer Cartes et bestiaire |
| Glissement, molette ou pavé tactile dans Cartes et bestiaire | Faire défiler les cartes horizontalement |
| 1 à 9 dans Cartes et bestiaire | Sélectionner la carte correspondante, puis Entrée pour jouer |
| Molette, pincement ou + et − sur les cartes XL | Zoomer jusqu’à ×2,5. Glisser pour déplacer la carte |
| 0, Début ou bouton central de cadrage | Rétablir la vue d’ensemble |
| C | Ouvrir ou fermer Ma ville en dehors des vagues |
| M, F, P | Son, plein écran, pause |

La musique est désactivée au départ. Active-la dans le menu de pause. La scène de référence mesure 1 920 × 1 080. Le jeu adapte la taille de l’affichage en gardant les proportions du format paysage.

## Choisir son pilote

Clique ou touche le portrait en bas à gauche pour [voir les six pilotes](atelier_luma/Guide/References/choix_pilote.jpg). Une coche indique le pilote actif. Choisis un portrait pour reprendre la partie avec ce pilote, ou ferme avec la croix ou **Échap** pour conserver le choix actuel. Si une vague est en cours, elle reste en pause pendant la sélection.

Les touches **1 à 6** sélectionnent directement un pilote. Tu peux aussi utiliser les flèches puis **Entrée**. Changer de pilote est gratuit. Chaque pilote retrouve sa dernière tenue équipée dans **Skins → Pilotes**.

## Consulter les cartes et le bestiaire

Choisis [**Cartes et bestiaire**](atelier_luma/Guide/References/cartes_bestiaire.jpg) dans le menu de pause ou sur l’écran de victoire ou de défaite. Tu peux aussi appuyer sur **B** pendant une vague. La partie reste en pause pendant la consultation.

Les neuf cartes défilent sur [une seule rangée](atelier_luma/Guide/References/atlas_continu.jpg). Fais glisser les aperçus ou la barre en dessous avec la souris ou le doigt. La rangée s’arrête là où tu la relâches. Tu peux aussi utiliser la molette, le pavé tactile ou les flèches latérales.

1. Sélectionne une carte avec la souris, le doigt ou les flèches **← →**. Si tu choisis une carte partiellement visible, la rangée se déplace juste assez pour la montrer en entier. Les étoiles indiquent ton meilleur résultat. Sous les portraits, tu vois les totaux de vagues, de créatures et d’or à gagner au maximum.
2. Sélectionne un portrait ou utilise les flèches **↑ ↓**. Le boss est sélectionné au départ. Chaque fiche indique les points de vie, la vitesse de base, les cœurs perdus si la créature passe et le butin en or.
3. Sélectionne un numéro éclairé pour voir [les effectifs et les points de vie de cette vague](atelier_luma/Guide/References/detail_vague.jpg). **Page précédente** et **Page suivante** parcourent les vagues où cette espèce apparaît. Choisis **Toutes les vagues** pour revenir au total du niveau.

**Retour** ou **Échap** revient à l’écran précédent. Le bouton sous les portraits ou **Entrée** permet de reprendre la partie, de rejouer ou de lancer une autre carte. Si une partie est en cours, tu dois confirmer le changement de carte. **Annuler** te ramène à la fiche consultée.

## Restaurer l’archipel

Ouvre **Ma ville** avec **C** avant la première vague, entre les vagues ou à la fin de la carte. Pendant une vague, la ville reste verrouillée, même en pause. **Retour**, **Échap** ou **C** permet de revenir à la partie. Les neuf cartes partagent [la même ville](atelier_luma/Guide/References/ville_complete.jpg).

Tu commences à [Port-Croissant](atelier_luma/Guide/References/ville.jpg). Clique sur une ruine ou touche-la pour la sélectionner. La [fiche du lieu](atelier_luma/Guide/References/ville_fiche.jpg) indique son rôle, le bonheur gagné et le revenu par vague. Dans la fiche, **Avant / après** ou **D** permet de comparer la ruine et le bâtiment restauré. **Réparer** coûte **1 pièce d’or** et enregistre la réparation. Le socle de chaque île retrouve ses couleurs à mesure que tu restaures ses lieux.

| Île | Lieux | Pour la découvrir |
| --- | ---: | --- |
| Port-Croissant | 20 | Accessible au début |
| Baie d’Écume | 6 | Répare le phare et la gare des navettes au port |
| Les Alizés | 6 | Répare le moulin à eau de la baie |
| Cœur-Fleuri | 6 | Répare l’embarcadère du ballon des Alizés |
| Cap Stellaire | 6 | Répare la serre aux papillons de Cœur-Fleuri |

Les réparations rapportent de 1 à 3 points de bonheur par lieu, soit 75 points au total. Chaque île terminée en ajoute 5. La planète change d’expression tous les 20 points, jusqu’à **100**. Clique sur le bandeau du [bilan de bonheur](atelier_luma/Guide/References/ville_bonheur.jpg) puis sur une île pour la rejoindre.

- Clique sur **Repérer** ou appuie sur **R** pour cadrer le prochain lieu à restaurer. Un second appui ouvre sa fiche sans dépenser d’or. Les trois raccourcis à gauche donnent accès aux bâtiments stratégiques du port.
- Zoome avec la molette, deux doigts ou les boutons **+** et **−**. Fais glisser la carte pour explorer l’île ou clique sur la mini-carte pour te déplacer. **0** rétablit la vue d’ensemble.
- Au clavier, **1 à 5** cadrent les îles découvertes. Les flèches et **Tab** parcourent les lieux. **I** affiche la fiche, **Z** agrandit la vue, **Entrée** valide l’action et **B** ouvre le bilan.

### Centre technologique

Répare le Centre à Port-Croissant, puis clique dessus pour ouvrir l’[arbre de recherche](atelier_luma/Guide/References/technologies.jpg). Choisis un domaine puis une recherche. Une fiole indique que les prérequis sont remplis. Clique sur **Rechercher** pour dépenser **1 pièce d’or**. Le solde en haut de l’écran se met à jour immédiatement. À zéro or, le bouton est désactivé. Une coche indique une recherche acquise. Si tu vois un cadenas, clique sur le prérequis dans la fiche de droite.

Dans [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg), ouvre une fiche puis clique sur une recherche pour retrouver sa branche. Luciole est disponible dès le départ. Les neuf autres modèles peuvent être achetés à l’usine après leurs études.

- Pour **Comète**, étudie **Mécanique d’armement** puis **Calcul balistique**. Il te faut aussi **Explosifs**.
- **Givre** demande **Dispersion des fluides** et **Cryogénie**.

L’usine indique les recherches encore nécessaires. Le [tableau des dix modèles](README.md#centre-technologique) détaille les études à mener pour chacun.

Les recherches sont enregistrées avec ta ville. À zéro cœur, tu retrouves celles du début de la carte. Pour recommencer seulement l’arbre, ouvre **Vue d’ensemble → Réinitialiser les recherches** puis confirme. Cette action efface toutes les recherches sans rembourser l’or dépensé. Tu gardes les modèles achetés et leurs améliorations.

La flèche en haut à gauche et **C** ramènent en ville. **Échap** ferme la fiche ou revient en ville. Au clavier, utilise les flèches ou **Tab** pour choisir un bouton, puis **Entrée** pour le valider.

### Laboratoire génétique

Le [Laboratoire génétique](atelier_luma/Guide/References/laboratoire.jpg) accueille les botanistes de Port-Croissant. Sa réparation contribue au bonheur et au revenu de la ville. Les recherches qui débloquent des tours se font au Centre technologique.

### Usine

Répare l’[Usine](atelier_luma/Guide/References/usine.jpg) à Port-Croissant. Clique sur le bâtiment et fais glisser les fiches horizontalement pour parcourir les dix modèles. Tu peux aussi utiliser la barre sous les fiches, les flèches, la molette ou le pavé tactile. La liste s’arrête à chaque extrémité.

Clique sur **Acheter** sous le modèle de ton choix. Hormis Luciole, déjà disponible, chaque modèle coûte **10 pièces** une seule fois pour les neuf cartes. Les anciens achats de technologies valident automatiquement les recherches correspondantes.

Les sept [modèles marqués « Pas encore jouable »](atelier_luma/Guide/References/modeles_usine.jpg) sont enregistrés dès l’achat. Leur fiche affiche **Modèle acquis**. Ils restent dans l’usine et le Centre technologique.

Luciole, Givre et Comète possèdent leurs propres [améliorations](atelier_luma/Guide/References/ameliorations.jpg). Chaque clic sur un bouton **+** coûte **10 pièces**. Les bonus prennent effet immédiatement sur les tours du même modèle, y compris celles déjà placées.

| Amélioration | Premier palier | Deuxième palier | Troisième palier |
| --- | ---: | ---: | ---: |
| Portée | +10 % | +20 % | +30 % |
| Vitesse de tir | +10 % | +20 % | +30 % |
| Niveau maximal | 4 | 5 | — |

Sur la carte, construis une tour sur un socle puis utilise **Améliorer** pour la faire progresser jusqu’au niveau autorisé. Les prix ci-dessous sont en pièces d’or pour chaque étape. Les étoiles indiquent le [niveau atteint](atelier_luma/Guide/References/niveau5.jpg).

| Modèle | Construction | Niveau 2 | Niveau 3 | Niveau 4 | Niveau 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Luciole | 75 | 95 | 150 | 205 | 270 |
| Givre | 100 | 100 | 145 | 200 | 260 |
| Comète | 150 | 130 | 195 | 260 | 335 |

### Revenus de la ville

Chaque lieu réparé rapporte **1 pièce d’or** à la fin de chaque vague réussie, à partir de la suivante. Le boss compte aussi. Une vague interrompue ou perdue ne rapporte aucun revenu de la ville. Avec les 44 lieux réparés, tu reçois [44 pièces supplémentaires par vague](atelier_luma/Guide/References/revenu.jpg).

## Économiser et dépenser son or

Le montant indiqué sur **Lancer** inclut le bonus de fin de vague et le revenu de ta ville. Le butin des créatures arrêtées s’y ajoute. Le bilan de victoire affiche le total gagné sur la carte et la somme conservée après tes achats. Ce solde reste disponible entre les cartes et à la réouverture du jeu. En cas de défaite, tu retrouves le solde de début de carte.

| Carte | Butin maximum | Bonus des douze vagues | Total hors ville |
| --- | ---: | ---: | ---: |
| Le jardin d’éveil | 1 582 | 559 | 2 141 |
| La lune des marées | 1 737 | 582 | 2 319 |
| Le bois des lanternes | 1 978 | 583 | 2 561 |
| Le jardin d’éveil XL | 2 015 | 619 | 2 634 |
| La lune des marées XL | 2 010 | 631 | 2 641 |
| Le désert solaire | 2 001 | 643 | 2 644 |
| La forêt luminescente | 2 021 | 655 | 2 676 |
| Le glacier orbital | 2 013 | 667 | 2 680 |
| Le volcan astral | 2 015 | 679 | 2 694 |

À chaque changement de carte ou relance, tu repars sans tour. Si tu as moins de 75 pièces et aucune tour dans le jardin, tu peux y placer une Luciole gratuitement sur le socle de ton choix.

## Acheter un skin

Ouvre **Skins** depuis le bandeau, la pause ou le résultat de la partie. Le temps s’arrête pendant les achats. Clique sur un onglet ou utilise **←**, **→** ou **Tab**.

Clique sur l’illustration d’une fiche ou utilise **Maj + son numéro** pour [agrandir un skin](atelier_luma/Guide/References/boutique_apercu.jpg). Les flèches font défiler les apparences du groupe. Tu peux ouvrir les aperçus même si tu n’as pas assez d’or. **Échap** revient à l’écran précédent. Le **+** du compteur d’or rappelle comment gagner des pièces.

Clique sur [**Mes skins**](atelier_luma/Guide/References/boutique_equipement.jpg) ou appuie sur **I** pour voir tes huit apparences actuelles. Sélectionne une ligne pour retrouver directement la collection correspondante.

- **Tours** propose la [Collection du bois](atelier_luma/Guide/References/boutique_skins.jpg), [Jardin de minuit](atelier_luma/Guide/References/boutique_minuit.jpg) et [Récif enchanté](atelier_luma/Guide/References/boutique_recif.jpg). Dans chaque collection, le skin de Luciole coûte 120 pièces, celui de Givre 180 et celui de Comète 240.
- [Pilotes](atelier_luma/Guide/References/boutique_zelie.jpg) propose six personnages. Chacun a une tenue classique gratuite et deux tenues à 240 pièces chacune, Lunaire et Amanite.
- [Serre](atelier_luma/Guide/References/boutique_serre.jpg) propose les maisons d’arrivée Lunaire et Amanite à 360 pièces chacune.
- [Ville](atelier_luma/Guide/References/boutique_ville.jpg) propose Lagon, Canopée et Éclipse pour le Centre technologique, l’Usine et le Laboratoire génétique. Le classique est inclus. Les neuf variantes coûtent **1 pièce** chacune.

Dans **Tours**, clique sur le nom d’une collection ou utilise **↑** et **↓** pour en changer. Tu peux choisir une collection différente pour chaque tour.

| Collection | Luciole | Givre | Comète |
| --- | --- | --- | --- |
| [Collection du bois](atelier_luma/Guide/References/bois_tir.jpg) | Luciole | Givre | Comète |
| [Jardin de minuit](atelier_luma/Guide/References/minuit_tir.jpg) | Belle-de-nuit | Aurore boréale | Éclipse |
| [Récif enchanté](atelier_luma/Guide/References/recif_tir.jpg) | Perle du lagon | Corail givré | Nautile |

**Remettre le classique** restaure l’apparence d’origine de la tour choisie. Pour construire Givre ou Comète, termine les recherches au Centre technologique, puis achète le modèle à l’usine.

Dans **Pilotes**, choisis le Guide, Zélie, Tao, Alba, Nils ou Mei. Utilise les portraits ou les flèches **↑** et **↓**. La coche indique qui apparaît en bas à gauche de la carte. Tu peux examiner les tenues sans changer de personnage. Clique sur **Équiper** ou **Acheter et équiper** pour valider ton choix. Chaque achat est propre au pilote sélectionné. Par exemple, [Amanite pour Alba](atelier_luma/Guide/References/alba_amanite.jpg) permet d’afficher [Alba avec son chapeau de champignon](atelier_luma/Guide/References/guide_alba.jpg). Tous les pilotes suivent les mêmes règles de jeu.

Depuis **Ma ville**, clique sur **Skins** ou appuie sur **S** pour accéder directement à l’onglet **Ville**. Choisis le bâtiment à la souris ou avec **↑** et **↓**. Tu peux [mélanger les collections](atelier_luma/Guide/References/ville_melange.jpg) et choisir une apparence avant de réparer. Le bâtiment reste en ruine jusqu’à sa réparation.

Clique sur **Acheter** ou utilise **1** à **3** pour choisir une carte de la boutique. Dans **Ville**, **1** équipe le style classique et **2** à **4** sélectionnent les trois collections. Vérifie le solde qui restera pour tes tours puis choisis **Acheter et équiper** ou **Entrée**. **Échap** annule la confirmation.

Chaque skin s’achète une seule fois. Change gratuitement d’apparence avec **Équiper** ou reviens au classique. Tu peux combiner les collections du pilote et de la serre librement. Tes choix s’appliquent aux neuf cartes et à leurs aperçus. Les skins conservent les caractéristiques des tours et le tracé du chemin.

## Repartir de zéro

Au premier lancement de l’archipel, tout le monde repart avec **0 or**, le port en ruine et les apparences classiques. L’ancienne sauvegarde `user://jardin.cfg` reste intacte. Seuls les réglages audio sont repris. Les anciens achats ne donnent lieu à aucun remboursement.

**Si tu perds ton dernier cœur**, le jeu [restaure la progression de début de carte](atelier_luma/Guide/References/point_de_depart.jpg) et l’enregistre immédiatement. Les gains et dépenses de cette tentative sont annulés, y compris les achats de skins, les réparations et les améliorations. Tes records et tes réglages restent intacts.

[La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes avec 12 cœurs, les socles libres et la vague 1 prête à lancer. Clique sur **Réessayer** ou appuie sur **Entrée** pour repartir plus tôt. Le décompte se met en pause si tu ouvres un autre menu.

Dans le menu de pause, **Recommencer** relance la carte à la vague 1 avec ton solde actuel et les emplacements libres. Après une victoire, **Rejouer** fait de même. Tu conserves tes bâtiments, tes recherches, les modèles et les améliorations de l’usine, les achats de la boutique et les records.

**Nouvelle partie** se trouve en bas du [menu de pause](atelier_luma/Guide/References/pause.jpg) et des écrans de victoire et de défaite. **Annuler** ou **Échap** conserve la progression. [**Tout effacer**](atelier_luma/Guide/References/nouvelle_partie.jpg) supprime définitivement le solde, la ville et tous ses achats, les skins achetés et les records de toutes les cartes. Les préférences audio et le mode d’affichage sont conservés.

Tu retrouves [le jardin vide](atelier_luma/Guide/References/zero_jardin.jpg) avec 12 cœurs, 0 or et les skins classiques. Place la Luciole offerte avant de lancer la vague. En arrêtant les sept premières créatures, tu gagnes 80 pièces, de quoi acheter une deuxième Luciole.

## Préparer une illustration

L’[atelier graphique](atelier_luma/COMMENCER_ICI.md) réunit les références du jardin et une scène de comparaison. Ouvre **atelier_luma/atelier.tscn** avec **F6** pour y tester une image. L’export **LUMA** exclut les outils et les planches.

## Modifier le niveau dans Godot

Dans l’espace de travail **2D**, ouvre le terrain voulu dans [scenes](scenes). Les six terrains XL portent les noms **jardin_xl**, **marees_xl**, **desert**, **foret**, **glacier** et **volcan**. Le chemin, les socles et la décoration sont visibles dans l’éditeur.

| Nœud | Modification |
| --- | --- |
| Chemin | Sélectionne le Path2D et déplace les points et les poignées de sa Curve2D. Le dessin et les déplacements utilisent cette même courbe. Largeur règle la taille de la piste. |
| Acces | Le portail et la serre suivent les points extrêmes. Déplace leurs sprites enfants pour ajuster les illustrations par rapport à la piste. |
| Socles | Déplace les Marker2D, règle **Orientation** et laisse **Depart** sur **libre**. Duplique un repère ou ajoute une instance de **scenes/socle.tscn** pour créer un emplacement. |
| Ciel et Astres | Règle le fond, les étoiles, les planètes et les rochers lointains. |
| Crepuscule et Luciottes | Dans le bois, règle le fond et les positions de départ des insectes lumineux. |
| Terrain | Déplace indépendamment le plateau, la végétation, les cristaux, les cratères et les rebords. |
| AvantPlan | Ajuste les îlots et les rochers proches de la caméra. |
| Acteurs | Les instances de tours et de créatures sont ajoutées au lancement puis triées selon leur coordonnée Y. |
| Portee et Effets | Les flèches, rayons de portée, halos, effets de gel, impacts et récompenses sont dessinés en jeu. |

Les socles sont numérotés à partir de 01 dans l’éditeur et de 0 dans les scripts. Après une modification de la carte, rejoue le niveau et adapte les attentes des tests si nécessaire.

### Où modifier le jeu

| Objectif | Fichier ou dossier |
| --- | --- |
| Changer la vie, le budget, les tours disponibles, les vagues et les récompenses | [Les neuf définitions de niveau](content/levels) |
| Régler une tour, ses rangs et son attaque | [content/towers](content/towers) |
| Régler les caractéristiques d’une espèce | [content/species](content/species) |
| Modifier le prix des skins | [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Régler le prix, le revenu ou le bonheur d’un lieu | `coutOr`, `orParVague` et `bonheur` du plan de [l’archipel](ARCHITECTURE.md#ville) |
| Régler le prix des skins de bâtiments | `BUILDING_PRICE` dans [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Modifier le prix des recherches et les prérequis des tours | `COST`, `TECH` et `TOWERS` dans [research.gd](scripts/domain/research.gd) |
| Régler les prix et les bonus de l’usine | `MODEL_COST`, `UPGRADE_COST`, `BONUS_PERCENT` et `UPGRADE_LIMITS` dans [city_state.gd](scripts/domain/city_state.gd) |
| Remplacer les apparences des acteurs, les icônes ou la palette | [orbital.tres](content/styles/orbital.tres) et [bois.tres](content/styles/bois.tres) |
| Construire un autre niveau ou une autre carte | [scenes/niveau.tscn](scenes/niveau.tscn) et [scenes/carte.tscn](scenes/carte.tscn) |

## Vérifier et empaqueter

Depuis la racine du projet, importe les ressources puis lance les trente scénarios sans écran.

```sh
godot --headless --import
godot --headless --script res://tests/regles.gd
godot --headless --script res://tests/balance.gd
godot --headless --script res://tests/partie.gd
godot --headless --script res://tests/marees.gd
godot --headless --script res://tests/bois.gd
godot --headless --script res://tests/biomes.gd
godot --headless --script res://tests/escales.gd
godot --headless --script res://tests/portail.gd
godot --headless --script res://tests/givre.gd
godot --headless --script res://tests/comete.gd
godot --headless --script res://tests/visee.gd
godot --headless --script res://tests/zoom.gd
godot --headless --script res://tests/boutique.gd
godot --headless --script res://tests/galerie.gd
godot --headless --script res://tests/minuit.gd
godot --headless --script res://tests/recif.gd
godot --headless --script res://tests/pilotes.gd
godot --headless --script res://tests/checkpoint.gd
godot --headless --script res://tests/campagne.gd
godot --headless --script res://tests/atlas.gd
godot --headless --script res://tests/defilement.gd
godot --headless --script res://tests/ville.gd
godot --headless --script res://tests/skins_ville.gd
godot --headless --script res://tests/calques.gd
godot --headless --script res://tests/banque.gd
godot --headless --script res://tests/recherche.gd
godot --headless --script res://tests/technologies.gd
godot --headless --script res://tests/usine.gd
godot --headless --script res://tests/extensions.gd
godot --headless --script res://tests/atelier.gd
```

- **regles** vérifie la validation des données, les ralentissements, les projectiles, les parties indépendantes et la sauvegarde dans un fichier temporaire.
- **balance** contrôle le parcours, le départ sans tours, les transactions, deux victoires parfaites à 855 pièces d’or avec un budget de test de 150 pièces, deux lieux réparés et les modèles déjà acquis et une défaite à la deuxième vague sans construction.
- **partie** pilote la scène du jardin à la souris, au clavier et au tactile jusqu’aux écrans de fin.
- **marees** vérifie le passage entre le jardin et les marées, la longueur double du parcours, la distance des socles, la victoire avec 12 cœurs et la défaite sans renforts.
- **bois** vérifie l’accès depuis les marées, les images du bois, les dimensions du chemin, la charge de Mycélios, la victoire à vitesse ×3 et la défaite sans achat.
- **biomes** enchaîne les niveaux 4 à 9, contrôle la géométrie des pistes, les 97 emplacements libres, les 72 vagues et le solde de chaque victoire.
- **escales** vérifie les 88 illustrations et la pause des mouvements et des lumières.
- **portail** vérifie le rythme du portail au repos, en pause et à vitesse maximale.
- **givre** contrôle les impulsions des quatre apparences de Givre dans la scène du jardin.
- **comete** vérifie la courbure des tirs horizontaux et verticaux, la stabilité de la traînée quand la cible tourne, les impacts simultanés à ×5, la pause, la revente, les skins et l’apparence de Givre.
- **zoom** contrôle les entrées à la souris, au clavier et au toucher dans les six biomes.
- **boutique** vérifie les récompenses des 108 vagues, la compatibilité des sauvegardes, le refus d’un achat trop cher, l’annulation, le débit unique et les apparences sur les tours existantes et nouvelles.
- **galerie** parcourt les 42 aperçus au tactile et au clavier. Il contrôle les 18 portraits, les six illustrations partagées avec le jeu et les huit raccourcis de **Mes skins**, puis teste l’achat avec le solde exact.
- **visee** contrôle les huit directions de tir aux cinq rangs de chaque apparence de Luciole et Comète. Il teste la stabilité du socle, le point de départ du tir et le changement de cible.
- **minuit** teste les collections du bois et de Jardin de minuit, le retour au classique, le rechargement sur une autre carte et le recul du laser à vitesse ×5.
- **recif** vérifie les trois achats du récif, le mélange des trois collections, leur sauvegarde et les cinq rangs.
- **pilotes** teste le choix gratuit depuis le portrait, la pause pendant une vague, la tenue mémorisée de chaque pilote, les achats, les anciennes sauvegardes, le changement de carte, la défaite et la réinitialisation.
- **checkpoint** teste le retour à l’état initial après une défaite, la sauvegarde, le décompte, la relance volontaire et le passage à une carte XL.
- **campagne** enchaîne les trois premières cartes à partir de 0 or avec la réparation du phare, du Centre et de l’Usine, les cinq recherches nécessaires, les deux modèles et les skins du pilote et de la serre. Il vérifie le solde après chaque achat, les apparences, l’annulation de la remise à zéro, l’effacement après confirmation et une victoire en repartant de zéro.
- **atlas** vérifie les cartes, les records, les portraits, les effectifs par vague, la pause et la navigation entre niveaux.
- **defilement** vérifie les gestes sur le bandeau des tours, dans l’usine et sur l’atlas. Il contrôle les limites de chaque liste, l’absence d’achat pendant un glissement, le solde, le socle choisi et le zoom de la partie.
- **ville** contrôle les 44 réparations, la découverte des cinq îles, le bonheur, les commandes, la sauvegarde et le verrouillage pendant une vague.
- **skins_ville** vérifie les neuf achats, les 64 combinaisons d’apparences des bâtiments du port et leur persistance entre les cartes.
- **calques** charge les 213 SVG, vérifie les socles des cinq îles, les ancrages et les accessoires de chaque lieu.
- **banque** vérifie le retrait de l’ancienne Banque sans remboursement, le revenu des lieux pendant les douze vagues, le changement de carte, la défaite et la remise à zéro.
- **recherche** parcourt les trois domaines et les dix fiches, vérifie les prérequis, la sauvegarde, le point de départ et la conservation des modèles après réinitialisation de l’arbre.
- **technologies** vérifie la reprise des anciens profils, le débit d’une pièce par étude, les prérequis de l’usine et la pose des tours.
- **usine** contrôle les dix fiches, l’achat des sept tours hors combat, les prérequis, les 24 paliers des trois tours jouables, la portée et la cadence, les cinq rangs, la revente, la sauvegarde et la remise à zéro.
- **extensions** essaie une autre carte avec deux socles, une quatrième tour à quatre rangs, une attaque et une espèce de test, une seule vague et un thème modifié.
- **atelier** vérifie les exemples graphiques, les quatre familles et la comparaison avec la référence.

Pour produire uniquement les données d’exécution, un préréglage d’export nommé **LUMA** est fourni. Le paquet PCK contient les ressources importées et les scripts. Il se lance avec le moteur Godot et ne remplace pas le projet source.

```sh
godot --headless --export-pack LUMA ../LUMA_Godot.pck
godot --main-pack ../LUMA_Godot.pck
```

Pour un exécutable autonome, ajoute dans Godot le préréglage de la plateforme visée et les modèles d’export correspondants.
