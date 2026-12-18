# LUMA · Atlas de la Citadelle

Niveaux 1 à 30 • Godot 4.7.2 Standard • GDScript • Rendu 2D Compatibility

## Ouvrir le jeu

1. Décompresse l’archive complète.
2. Dans le gestionnaire de projets de Godot, choisis **Importer** et sélectionne **project.godot** dans le dossier **LUMA_Godot**.
3. Laisse Godot importer les textures et la police, puis appuie sur **F5** ou clique sur **Exécuter le projet**.
4. Choisis **Luciole**, touche un **+** pour la placer puis appuie sur **Lancer**.

La scène principale **scenes/niveau_01.tscn** associe la carte du jardin à sa définition de niveau. **F5** lance le projet. **F6** lance uniquement la scène ouverte. Le projet fonctionne hors ligne avec Godot standard. Tous les scripts sont en GDScript.

Le [guide d’architecture](ARCHITECTURE.md) explique comment ajouter une carte, un niveau, une tour, une attaque, une créature ou un thème.

Ouvre **Pause → Cartes et bestiaire** pour choisir parmi les 30 niveaux. Confirmer le changement termine la partie en cours. Les écrans de victoire et de défaite proposent aussi deux raccourcis vers les cartes voisines. Chaque niveau conserve son propre record.

Pour ouvrir directement une carte depuis le terminal, lance `godot --path . res://scenes/niveau_02.tscn` ou remplace **02** par le numéro voulu, de **01** à **30**.

## Jouer

Défends la serre pendant douze vagues. Les flèches indiquent le trajet depuis le portail. Aux croisements, les créatures continuent tout droit. Observe les flèches animées avant la première vague pour repérer les passages successifs. Les [30 cartes de l’atlas](README.md#les-30-cartes-et-leurs-boss) commencent avec 12 cœurs, 9 à 17 socles libres et aucune tour. Tu démarres avec **0 or** et une première Luciole offerte dans le jardin. Entre les vagues, prends tout le temps voulu pour préparer tes tours.

- Les trois tours restent visibles dans le bandeau. Si une carte propose plus de trois modèles, fais défiler la liste avec le doigt, la souris, la molette, le pavé tactile ou les flèches. La flèche grisée indique la fin de la liste dans cette direction.
- Choisis une tour puis un **+**, ou touche un emplacement avant de choisir la tour. Tu peux aussi faire glisser la tour vers le haut et la déposer sur un **+**.
- Luciole est disponible dès le départ pour 75 pièces d’or. Pour Givre et Comète, termine les recherches au [Centre technologique](#centre-technologique) puis achète le modèle à l’[usine](#usine). Chaque tour commence au niveau 1 et peut atteindre le niveau 5.
- Dans le jardin, essaie **Luciole sur le socle 02**, puis une seconde sur le **08** après la première vague. Clique sur un **+** pour voir la portée de Luciole. Avec une tour sélectionnée, [le tracé jaune](atelier_luma/Guide/References/portee_citadelle.jpg) indique les portions du chemin à sa portée.
- Sélectionne une tour pour l’améliorer ou la revendre. La vente demande deux clics. Tu récupères la somme investie avant la première vague puis 75 % de cette somme, arrondis à l’entier inférieur. Pour une Luciole offerte, seules les pièces dépensées en améliorations sont remboursables.
- Chaque biome propose [quatre espèces et un boss](README.md#les-30-cartes-et-leurs-boss). Les cartes 1 à 4 présentent chacune leur nouvelle espèce en début de partie. Le boss intervient à la vague 12 de la cinquième carte et retire 12 cœurs s’il atteint la serre.
- Termine avec tous tes cœurs pour obtenir trois étoiles. Le jeu conserve ton meilleur résultat et tes préférences dans `user://citadelle.cfg`. Une partie en cours se termine si tu fermes le jeu.

| Commande | Fonction |
| --- | --- |
| 1, 2, 3 sur la carte | Choisir Luciole, Givre ou Comète |
| T sur une Luciole ou une Comète sélectionnée | Ouvrir ou fermer le menu de ciblage après la recherche **Ciblage** |
| 1 à 4 dans Ciblage | Appliquer immédiatement la priorité à la tour sélectionnée |
| 5 dans Ciblage | Activer ou désactiver la priorité aux ennemis stratégiques en gardant le mode choisi |
| Entrée après un choix par numéro ou Échap | Fermer le menu en conservant la priorité |
| Maj + Entrée | Appliquer les deux réglages à toutes les tours du modèle |
| Tab ou Maj + Tab, puis Entrée | Parcourir les boutons de la carte ou de la pause et valider. Sur une carte à plus de trois modèles, Tab fait défiler les tours. |
| 1, 2, 3 au Centre technologique | Choisir Armement, Chimie ou Énergétique |
| T au Centre technologique | Ouvrir le catalogue des tours |
| Flèches au Centre technologique | Sélectionner la recherche voisine |
| Tab ou Maj + Tab, puis Entrée | Parcourir et activer les commandes du Centre |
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
| ← → ou Maj + ← → dans Cartes et bestiaire | Changer de carte ou rejoindre le début du biome voisin |
| 1 à 9 ou Maj + 1 à 9 dans Cartes et bestiaire | Sélectionner une carte de 01 à 09 ou de 10 à 18, puis Entrée pour jouer |
| Début ou Fin dans Cartes et bestiaire | Sélectionner la première ou la dernière carte |
| Molette, pincement ou + et − sur la carte | Zoomer jusqu’à ×2,5. Glisser pour déplacer la carte |
| 0, Début ou bouton central de cadrage | Rétablir la vue d’ensemble |
| C | Ouvrir ou fermer Ma ville en dehors des vagues |
| M, F, P | Son, plein écran, pause |

La musique est désactivée au départ. Active-la dans le menu de pause. La scène de référence mesure 1 920 × 1 080. Le jeu adapte la taille de l’affichage en gardant les proportions du format paysage.

## Choisir une cible

Dans **Centre technologique → Armement**, étudie **Mécanique d’armement** pour **1 or**, puis [**Ciblage**](atelier_luma/Guide/References/recherche_ciblage.jpg). Cette recherche coûte **1 or**. Cet achat débloque les quatre modes et la priorité stratégique pour toutes les Lucioles et Comètes.

Quand le cadenas apparaît, les tours visent l’ennemi le plus avancé. Les préférences par modèle enregistrées avant cette mise à jour ou avant une réinitialisation du Centre reprennent effet dès que tu termines la recherche.

Sélectionne une Luciole ou une Comète puis ouvre [**Ciblage**](atelier_luma/Guide/References/ciblage.jpg). Clique sur une priorité ou appuie sur la touche correspondante pour l’appliquer immédiatement à cette tour. La partie reste en pause tant que le menu est ouvert. La tour ne compare que les ennemis vivants à portée.

| Touche | Priorité | Ennemi choisi |
| --- | --- | --- |
| 1 | Plus avancé | Celui qui a parcouru la plus grande distance sur le chemin. C’est le réglage initial. |
| 2 | Plus proche | Celui dont la distance au sol jusqu’à la tour est la plus courte. |
| 3 | Moins de PV | Celui à qui il reste le moins de points de vie. Un ennemi à 23 PV sur 23 passe avant un autre à 125 PV sur 700. |
| 4 | Plus de PV | Celui à qui il reste le plus de points de vie. Dans le même exemple, la tour vise celui à 125 PV. |

L’interrupteur **Priorité aux ennemis stratégiques** se combine avec les quatre modes. Il est désactivé par défaut. Quand tu l’actives, un bouclier s’affiche à côté de l’icône du mode. La tour applique ce mode aux ennemis stratégiques à portée en premier. S’il n’y en a aucun, elle compare tous les ennemis à portée comme d’habitude. Les cibles stratégiques sont Lampion, Figuine, Chapardeur, Boréole, Ruchou, Carillon, le Fourgon, les wagons et les bourgeons. L’aimant actif d’Aimantin a priorité sur tous les modes de Luciole.

En cas d’égalité, la tour vise le plus avancé. Le [réticule jaune](atelier_luma/Guide/References/cible_en_jeu.jpg) suit la cible de la tour sélectionnée. Les projectiles de Comète déjà partis gardent leur cible. Givre affiche **Toute la zone** et frappe tous les ennemis dans son rayon.

- La croix, le clic droit ou **Échap** ferme le menu et conserve le dernier choix. La tour garde sa priorité même après une amélioration.
- Le bouton **Appliquer sur les tours** suivi du nom du modèle remplace les réglages individuels de ce modèle et enregistre le mode et l’état de l’interrupteur. Les tours construites par la suite reprennent les deux réglages, même après un changement de carte, une défaite ou une réouverture du jeu. **Nouvelle partie** rétablit **Plus avancé** et désactive la priorité stratégique.

## Choisir son pilote

Clique ou touche le portrait en bas à gauche pour [voir les six pilotes](atelier_luma/Guide/References/choix_pilote.jpg). Une coche indique le pilote actif. Choisis un portrait pour reprendre la partie avec ce pilote, ou ferme avec la croix ou **Échap** pour conserver le choix actuel. Si une vague est en cours, elle reste en pause pendant la sélection.

Les touches **1 à 6** sélectionnent directement un pilote. Tu peux aussi utiliser les flèches puis **Entrée**. Changer de pilote est gratuit. Chaque pilote retrouve sa dernière tenue équipée dans **Skins → Pilotes**.

## Consulter les cartes et le bestiaire

Choisis [**Cartes et bestiaire**](atelier_luma/Guide/References/Bestiaire/carte_05.webp) dans le menu de pause ou sur l’écran de victoire ou de défaite. Tu peux aussi appuyer sur **B** pendant une vague. La partie reste en pause pendant la consultation.

Clique sur l’une des six planètes pour sélectionner la première des cinq cartes de son biome. Trois aperçus sont visibles à la fois. Le compteur du biome indique la position de la carte choisie. Les 30 cartes défilent sur [une seule rangée](atelier_luma/Guide/References/Cartes/defilement.webp). Fais glisser les aperçus ou la barre en dessous avec la souris ou le doigt. Tu peux aussi utiliser la molette, le pavé tactile ou les flèches latérales.

1. Sélectionne une carte avec la souris, le doigt ou les flèches **← →**. Si tu choisis une carte partiellement visible, la rangée se déplace juste assez pour la montrer en entier. Les étoiles indiquent ton meilleur résultat. Les totaux sous les portraits comptent les ennemis prévus dans les vagues et l’or maximal. Les renforts qui apparaissent pendant le combat s’ajoutent au compteur de la vague.
2. Sélectionne un portrait ou utilise les flèches **↑ ↓**. La fiche de la nouvelle espèce s’ouvre par défaut. Sur la cinquième carte du biome, c’est celle du boss. Chaque fiche indique les points de vie, la vitesse de base, les cœurs perdus si la créature passe et le butin en or.
3. Sélectionne un numéro éclairé pour voir [les effectifs et les points de vie de cette vague](atelier_luma/Guide/References/Bestiaire/sautille.webp). **Page précédente** et **Page suivante** parcourent les vagues où cette espèce apparaît. Choisis **Toutes les vagues** pour revenir au total du niveau.
4. Si le grand portrait porte un compteur, clique dessus ou appuie sur **V** pour parcourir les poses et les renforts. Appuie sur **S** ou sur [**Stratégies**](atelier_luma/Guide/References/Bestiaire/strategies.webp) pour comparer deux tactiques. Le conseil de la fiche principale utilise les tours jouables. Les stratégies détaillées incluent aussi les modèles du catalogue.

**Retour** ou **Échap** revient à l’écran précédent. Le bouton sous les portraits ou **Entrée** permet de reprendre la partie, de rejouer ou de lancer une autre carte. Si une partie est en cours, tu dois confirmer le changement de carte. **Annuler** te ramène à la fiche consultée.

## Restaurer l’archipel

Avant la première vague ou entre deux vagues, clique sur la **serre** au bout du chemin ou touche-la pour ouvrir ta ville. Tu peux aussi utiliser **Ma ville** ou **C**, y compris à la fin de la carte. Pendant une vague, la ville reste verrouillée, même en pause. **Retour**, **Échap** ou **C** permet de revenir à la partie. Les 30 cartes partagent [la même ville](atelier_luma/Guide/References/ville_complete.jpg).

Tu commences à [Port-Croissant](atelier_luma/Guide/References/ville.jpg). Clique sur une ruine ou touche-la pour la sélectionner. La [fiche du lieu](atelier_luma/Guide/References/ville_fiche.jpg) indique son rôle, le bonheur gagné et le revenu par vague. Dans la fiche, **Avant / après** ou **D** permet de comparer la ruine et le bâtiment restauré. **Réparer** coûte **1 pièce d’or** et enregistre la réparation. Le socle de chaque île retrouve ses couleurs à mesure que tu restaures ses lieux.

| Île | Lieux | Pour la découvrir |
| --- | ---: | --- |
| Port-Croissant | 20 | Accessible au début |
| Baie d’Écume | 6 | Répare le phare et la gare des navettes au port |
| Les Alizés | 6 | Répare le moulin à eau de la baie |
| Cœur-Fleuri | 6 | Répare l’embarcadère du ballon des Alizés |
| Cap Stellaire | 6 | Répare la serre aux papillons de Cœur-Fleuri |

Les réparations rapportent de 1 à 3 points de bonheur par lieu, soit 75 points au total. Chaque île terminée en ajoute 5. La planète change d’expression tous les 20 points, jusqu’à **100**. Clique sur le bandeau du [bilan de bonheur](atelier_luma/Guide/References/ville_bonheur.jpg) puis sur une île pour la rejoindre.

- Clique sur **Repérer** ou appuie sur **R** pour cadrer le prochain lieu à restaurer. Un second appui ouvre sa fiche sans dépenser d’or. Les quatre raccourcis à gauche donnent accès aux bâtiments stratégiques du port.
- Zoome avec la molette, deux doigts ou les boutons **+** et **−**. Fais glisser la carte pour explorer l’île ou clique sur la mini-carte pour te déplacer. **0** rétablit la vue d’ensemble.
- Au clavier, **1 à 5** cadrent les îles découvertes. Les flèches et **Tab** parcourent les lieux. **I** affiche la fiche, **Z** agrandit la vue, **Entrée** valide l’action et **B** ouvre le bilan.

### Centre technologique

Répare le Centre à Port-Croissant, puis clique dessus pour afficher les [trois arbres de recherche](atelier_luma/Guide/References/centre_technique.jpg). Clique sur une recherche pour lire sa fiche à droite. Une fiole indique que les prérequis sont remplis. Clique sur **Rechercher** pour dépenser **1 pièce d’or**. Le solde en haut de l’écran se met à jour immédiatement. À zéro or, le bouton est désactivé. Une coche indique une recherche acquise. Si une étape te manque, clique sur **Voir le prérequis**.

Ouvre [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg) avec **T**. Choisis un modèle pour [suivre ses recherches](atelier_luma/Guide/References/suivi_tour.jpg). Les prérequis directs apparaissent en jaune ou en vert selon leur avancement. Un liseré jaune indique les étapes intermédiaires à terminer. Clique sur la prochaine recherche proposée pour ouvrir sa fiche. Tu peux aussi survoler une tour associée à une recherche pour voir les étapes nécessaires.

Luciole est disponible dès le départ. Les neuf autres modèles peuvent être achetés à l’usine après leurs études.

- Pour **Comète**, étudie **Calcul balistique**. Il te faut aussi **Explosifs**.
- **Givre** demande **Dispersion des fluides** et **Cryogénie**.

L’usine indique les recherches encore nécessaires. Le [tableau des dix modèles](README.md#centre-technologique) détaille les études à mener pour chacun.

Les recherches sont enregistrées avec ta ville. À zéro cœur, tu retrouves celles du début de la carte. Pour recommencer seulement l’arbre, clique sur **Réinitialiser** en bas à gauche du Centre puis confirme. Cette action efface les recherches techniques payantes sans rembourser l’or dépensé. Les bâtiments réparés, les études génétiques et les modules restent acquis. Tu gardes les modèles achetés et leurs améliorations.

La flèche en haut à gauche revient à la recherche précédente. La croix du bandeau et **C** te ramènent directement en ville. **Échap** ferme d’abord la fenêtre ou le suivi en cours. Les flèches changent la recherche sélectionnée. Utilise **Tab** pour parcourir les commandes et **Entrée** pour valider.

### Laboratoire génétique

Le **Laboratoire génétique** propose 10 études. Chaque espèce apparaît à la première rencontre. Élimine le nombre indiqué sur sa fiche, puis dépense **1 or** pour terminer son étude. Les éliminations comptent même avant la réparation du bâtiment et restent enregistrées après une défaite.

### L’Atelier des modules

Aux Docks, juste au-dessus de l’Usine, [l’Atelier des modules](atelier_luma/Guide/References/atelier_modules.jpg) remplace la Résidence des ateliers. Si tu avais déjà réparé la résidence, l’Atelier est prêt. Sinon, sa réparation coûte **1 pièce d’or** et rapporte **2 points de bonheur** et **1 pièce par vague réussie**.

Clique sur le bâtiment réparé ou sur **Atelier** à gauche. Les **65 modules** sont répartis en **10 familles**. Les modules liés à une espèce apparaissent après sa découverte. Consulte les prérequis, puis clique sur **Fabriquer** pour acheter un module pour **1 or**. Les modules restent dans ta collection. Tu ne peux pas encore les équiper. Utilise la loupe pour chercher un nom et **Détail** pour voir toutes les étapes. Clique sur l’illustration de la fiche pour lire un exemple et les limites du module.

Quand l’Atelier est sélectionné sur la carte, appuie sur **S** pour [voir ses quatre apparences](atelier_luma/Guide/References/BleuNuit/ville.webp). Lagon remplace les pinces mécaniques par des pinces de crabe, Canopée par des branches fleuries et Éclipse par deux croissants de lune.

![L’Atelier des modules aux Docks avec les skins Lagon, Canopée et Éclipse, de gauche à droite](atelier_luma/Guide/References/atelier_modules_skins.png)

### Usine

Termine **Mécanique d’armement** au Centre technologique, puis répare l’[Usine](atelier_luma/Guide/References/usine.jpg) à Port-Croissant. Clique sur le bâtiment et fais glisser les fiches horizontalement pour parcourir les dix modèles. Tu peux aussi utiliser la barre sous les fiches, les flèches, la molette ou le pavé tactile. La liste s’arrête à chaque extrémité.

Clique sur **Acheter** sous le modèle de ton choix. Hormis Luciole, déjà disponible, chaque modèle coûte **10 pièces** une seule fois pour les 30 cartes.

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

Chaque lieu réparé rapporte **1 pièce d’or par vague réussie**. Le bonheur ajoute **10 pièces par palier atteint**, dès la prochaine vague réussie. Le boss compte aussi. Une vague interrompue ou perdue ne rapporte aucun revenu de la ville.

| Bonheur de la ville | Bonus cumulé par vague réussie |
| --- | ---: |
| 0 à 24 | 0 pièce |
| 25 à 49 | +10 pièces |
| 50 à 74 | +20 pièces |
| 75 à 99 | +30 pièces |
| 100 | +40 pièces |

Avec 44 lieux réparés et 100 de bonheur, la ville rapporte [84 pièces par vague réussie](atelier_luma/Guide/References/revenu.jpg). Le **+** du compteur d’or de la boutique affiche la part des lieux et celle du bonheur.

## Économiser et dépenser son or

Le montant indiqué sur **Lancer** inclut le bonus de fin de vague et le revenu de ta ville. Le butin des créatures arrêtées s’y ajoute. Le bilan de victoire affiche le total gagné sur la carte et la somme conservée après tes achats. Ce solde reste disponible entre les cartes et à la réouverture du jeu. En cas de défaite, tu retrouves le solde de début de carte.

Le maximum hors ville s’élève à **2 141 pièces** sur les cartes 1, 3 et 5 de chaque biome et à **2 166 pièces** sur les cartes 2 et 4. La répartition entre le butin et le bonus varie selon les groupes.

- Les renforts ne rapportent pas d’or. Détruire Figuine avant l’éclosion permet de toucher son butin.
- Le Chapardeur peut emporter jusqu’à 10 pièces, dans la limite de 40 pièces par vague et du solde disponible. Il n’enlève aucun cœur. Arrête-le sur le retour pour récupérer son sac. La vague reste active jusqu’au départ du dernier voleur.

À chaque changement de carte ou relance, tu repars sans tour. Si tu as moins de 75 pièces et aucune tour dans le jardin, tu peux y placer une Luciole gratuitement sur le socle de ton choix.

## Acheter un skin

Ouvre **Skins** depuis le bandeau, la pause ou le résultat de la partie. Le temps s’arrête pendant les achats. Clique sur un onglet ou utilise **←**, **→** ou **Tab**.

Sélectionne une apparence à droite. Clique à nouveau dessus ou utilise **Maj + son numéro** pour [agrandir un skin](atelier_luma/Guide/References/BleuNuit/apercu.webp). Utilise **Maj + ↑** ou **Maj + ↓** pour parcourir les skins du groupe. Clique sur [**Comparer**](atelier_luma/Guide/References/BleuNuit/comparaison.webp) ou appuie sur **C** pour voir côte à côte le skin équipé et ta sélection. Pour les tours, les flèches de comparaison changent de collection en gardant la même tour. Tu peux ouvrir les aperçus même si tu n’as pas assez d’or. **Échap** revient à l’écran précédent. Le **+** du compteur d’or rappelle comment gagner des pièces.

Clique sur [**Mes skins**](atelier_luma/Guide/References/BleuNuit/equipement.webp) ou appuie sur **I** pour voir tes neuf apparences actuelles. Filtre par catégorie pour retrouver toutes tes apparences incluses ou achetées. Une vignette ouvre la fiche correspondante.

- **Tours** propose la [Collection du bois](atelier_luma/Guide/References/BleuNuit/skins.webp), [Jardin de minuit](atelier_luma/Guide/References/BleuNuit/minuit.webp) et [Récif enchanté](atelier_luma/Guide/References/BleuNuit/recif.webp). Dans chaque collection, le skin de Luciole coûte 120 pièces, celui de Givre 180 et celui de Comète 240.
- [Pilotes](atelier_luma/Guide/References/BleuNuit/zelie.webp) propose six personnages. Chacun a une tenue classique gratuite et deux tenues à 240 pièces chacune, Lunaire et Amanite.
- [Serre](atelier_luma/Guide/References/BleuNuit/serre.webp) inclut la Classique et propose Lagon, Canopée et Éclipse à **1 pièce chacune** pour les tests.
- [Ville](atelier_luma/Guide/References/BleuNuit/ville.webp) propose Lagon, Canopée et Éclipse pour le Centre technologique, l’Usine, le Laboratoire génétique et l’Atelier des modules. Le classique est inclus. Les douze variantes coûtent **1 pièce** chacune.

Dans **Tours**, clique sur le nom d’une collection ou utilise **↑** et **↓** pour en changer. Tu peux choisir une collection différente pour chaque tour.

| Collection | Luciole | Givre | Comète |
| --- | --- | --- | --- |
| [Collection du bois](atelier_luma/Guide/References/bois_tir.jpg) | Luciole | Givre | Comète |
| [Jardin de minuit](atelier_luma/Guide/References/minuit_tir.jpg) | Belle-de-nuit | Aurore boréale | Éclipse |
| [Récif enchanté](atelier_luma/Guide/References/recif_tir.jpg) | Perle du lagon | Corail givré | Nautile |

**Retirer le skin** restaure l’apparence d’origine de la tour choisie. Pour construire Givre ou Comète, termine les recherches au Centre technologique, puis achète le modèle à l’usine.

Dans **Pilotes**, choisis le Guide, Zélie, Tao, Alba, Nils ou Mei. Utilise les portraits ou les flèches **↑** et **↓**. La coche indique qui apparaît en bas à gauche de la carte. Tu peux examiner les tenues sans changer de personnage. Clique sur **Équiper** ou **Confirmer l’achat** pour valider ton choix. Chaque achat est propre au pilote sélectionné. Par exemple, [Amanite pour Alba](atelier_luma/Guide/References/alba_amanite.jpg) permet d’afficher [Alba avec son chapeau de champignon](atelier_luma/Guide/References/guide_alba.jpg). Tous les pilotes suivent les mêmes règles de jeu.

Depuis **Ma ville**, clique sur **Skins** ou appuie sur **S** pour accéder directement à l’onglet **Ville**. Choisis le bâtiment à la souris ou avec **↑** et **↓**. Tu peux [mélanger les collections](atelier_luma/Guide/References/ville_melange.jpg) et choisir une apparence avant de réparer. Le bâtiment reste en ruine jusqu’à sa réparation.

Clique sur **Acheter** ou utilise **1** à **3** pour choisir une carte de la boutique. Dans **Serre** et **Ville**, **1** équipe le style classique et **2** à **4** sélectionnent les trois collections. Vérifie le solde qui restera pour tes tours puis choisis **Confirmer l’achat** ou **Entrée**. **Échap** annule la confirmation.

Chaque skin s’achète une seule fois. Change gratuitement d’apparence avec **Équiper** ou reviens au classique. Tu peux combiner les collections du pilote et de la serre librement. Tes choix s’appliquent aux 30 cartes et à leurs aperçus. Les skins conservent les caractéristiques des tours et le tracé du chemin.

## Repartir de zéro

Au premier lancement de la Citadelle, tout le monde repart avec **0 or**, le port en ruine, les apparences classiques, les réglages par défaut et aucun record. Le nouveau profil utilise `user://citadelle.cfg`. Les anciennes sauvegardes `user://jardin.cfg` et `user://archipel.cfg` restent intactes et les anciens achats ne sont pas remboursés.

**Si tu perds ton dernier cœur**, le jeu [restaure la progression de début de carte](atelier_luma/Guide/References/point_de_depart.jpg) et l’enregistre immédiatement. Les gains et dépenses de cette tentative sont annulés, y compris les achats de skins, les réparations et les améliorations. Tes records et tes réglages restent intacts.

[La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes avec 12 cœurs, les socles libres et la vague 1 prête à lancer. Clique sur **Réessayer** ou appuie sur **Entrée** pour repartir plus tôt. Le décompte se met en pause si tu ouvres un autre menu.

Dans le menu de pause, **Recommencer** relance la carte à la vague 1 avec ton solde actuel et les emplacements libres. Après une victoire, **Rejouer** fait de même. Tu conserves tes bâtiments, tes recherches, les modèles et les améliorations de l’usine, les achats de la boutique et les records.

**Nouvelle partie** se trouve en bas du [menu de pause](atelier_luma/Guide/References/pause.jpg) et des écrans de victoire et de défaite. **Annuler** ou **Échap** conserve la progression. [**Tout effacer**](atelier_luma/Guide/References/nouvelle_partie.jpg) supprime définitivement le solde, la ville et tous ses achats, les skins achetés et les records de toutes les cartes. Les préférences audio et le mode d’affichage sont conservés.

Tu retrouves [le jardin vide](atelier_luma/Guide/References/zero_jardin.jpg) avec 12 cœurs, 0 or et les skins classiques. Place la Luciole offerte avant de lancer la vague. En arrêtant les sept premières créatures, tu gagnes 80 pièces, de quoi acheter une deuxième Luciole.

## Préparer une illustration

L’[atelier graphique](atelier_luma/COMMENCER_ICI.md) réunit les références du jardin et une scène de comparaison. Ouvre **atelier_luma/atelier.tscn** avec **F6** pour y tester une image. L’export **LUMA** exclut les outils et les planches.

## Modifier le niveau dans Godot

Dans l’espace de travail **2D**, ouvre une carte dans [scenes](scenes), par exemple [opale.tscn](scenes/opale.tscn). Les 30 cartes héritent de [ile.tscn](scenes/ile.tscn). Modifie cette scène commune pour appliquer un changement à tous les terrains.

| Nœud | Modification |
| --- | --- |
| Chemin | La piste illustrée et la Curve2D partent du même tracé. Avant toute retouche manuelle de la courbe, vide **Illustration** pour que le dessin suive les poignées du Path2D. **Largeur** règle alors l’épaisseur de la piste. |
| Portee | Active **Guider avant départ** pour montrer le trajet sur les cartes avec croisements. Les flèches disparaissent pendant le survol avec une tour à placer ou dès la première vague. |
| Acces | Le portail et la serre suivent les points extrêmes. Déplace leurs sprites enfants pour ajuster les illustrations par rapport à la piste. |
| Socles | Déplace les Marker2D, règle **Orientation** et laisse **Depart** sur **libre**. Duplique un repère ou ajoute une instance de **scenes/socle.tscn** pour créer un emplacement. |
| Decor | Règle le fond de l’île, la planète, les détails du terrain et les accessoires. |
| Decor/Brise | Choisis l’ambiance et la quantité de particules. |
| Acteurs | Les instances de tours et de créatures sont ajoutées au lancement puis triées selon leur coordonnée Y. |
| Portee et Effets | Les flèches, rayons de portée, halos, effets de gel, impacts et récompenses sont dessinés en jeu. |

Les socles sont numérotés à partir de 01 dans l’éditeur et de 0 dans les scripts. Après une modification de la carte, rejoue le niveau et adapte les attentes des tests si nécessaire.

### Où modifier le jeu

| Objectif | Fichier ou dossier |
| --- | --- |
| Changer la vie, le budget ou les tours disponibles | [Les 30 définitions de niveau](content/levels) |
| Modifier les vagues, les récompenses ou le boss final | [Les six bestiaires](content/biomes) et [la composition des douze vagues](scripts/domain/definitions/biome_roster.gd) |
| Régler une tour, ses rangs et son attaque | [content/towers](content/towers) |
| Régler les caractéristiques d’une espèce | [content/species](content/species) |
| Modifier le prix des skins | [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Régler le prix, le revenu ou le bonheur d’un lieu | `coutOr`, `orParVague` et `bonheur` du plan de [l’archipel](ARCHITECTURE.md#ville) |
| Régler les paliers de bonheur et leur revenu | `HAPPINESS_THRESHOLDS` et `GOLD_PER_THRESHOLD` dans [CityState](scripts/domain/city_state.gd) |
| Régler le prix des skins de bâtiments | `BUILDING_PRICE` dans [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Modifier le prix des recherches et les prérequis des tours | `COST`, `TECH` et `TOWERS` dans [research.gd](scripts/domain/research.gd) |
| Régler les prix et les bonus de l’usine | `MODEL_COST`, `UPGRADE_COST`, `BONUS_PERCENT` et `UPGRADE_LIMITS` dans [city_state.gd](scripts/domain/city_state.gd) |
| Remplacer les apparences des acteurs, les icônes ou la palette | [orbital.tres](content/styles/orbital.tres) et [bois.tres](content/styles/bois.tres) |
| Construire un autre niveau ou une autre carte | [scenes/niveau.tscn](scenes/niveau.tscn) et [scenes/carte.tscn](scenes/carte.tscn) |

## Vérifier et empaqueter

Depuis la racine du projet, importe les ressources puis lance les 32 scénarios sans écran.

```sh
godot --headless --import
godot --headless --script res://tests/regles.gd
godot --headless --script res://tests/ciblage.gd
godot --headless --script res://tests/balance.gd
godot --headless --script res://tests/partie.gd
godot --headless --script res://tests/opale.gd
godot --headless --script res://tests/bois.gd
godot --headless --script res://tests/biomes.gd
godot --headless --script res://tests/bestiaire.gd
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
- **ciblage** vérifie le cadenas, le déblocage au Centre, la reprise des préférences, les quatre modes avec et sans priorité stratégique, le départage, le tir en vol, Givre, les commandes, les réglages individuels et la mémorisation par modèle sur deux cartes.
- **balance** contrôle le parcours, le départ sans tours et les transactions. Avec 150 pièces au départ et les modèles déjà acquis, il vérifie les victoires à 855 pièces pour deux lieux réparés et à 1 839 pièces pour la ville complète, ainsi que l’absence de revenu sur la vague perdue.
- **partie** pilote la scène du jardin à la souris, au clavier et au tactile jusqu’aux écrans de fin.
- **opale** vérifie le passage du jardin au sillon d’opale, le tracé, la distance des onze socles, la victoire avec 12 cœurs et la défaite sans renforts.
- **bois** vérifie l’accès depuis la clairière, les images du bois, les dimensions du chemin, la charge de Mycélios, la victoire à vitesse ×3 et la défaite sans achat.
- **biomes** parcourt les 30 niveaux depuis 0 or. Il vérifie les 419 socles, les six boss et les 360 vagues avec la même ville et le même portefeuille.
- **bestiaire** isole les capacités, les renforts, le ciblage, les soins, les boucliers et le trajet de l’or dérobé.
- **escales** vérifie les six îles, la correspondance entre les 30 pistes et les trajectoires, les flèches des six cartes à croisements, les 13 accessoires, la pause, les portions à portée de Givre et les 120 combinaisons de carte et de serre.
- **portail** vérifie le rythme du portail au repos, en pause et à vitesse maximale.
- **givre** contrôle les impulsions des quatre apparences de Givre dans la scène du jardin.
- **comete** vérifie la courbure des tirs horizontaux et verticaux, la stabilité de la traînée quand la cible tourne, les impacts simultanés à ×5, la pause, la revente, les skins et l’apparence de Givre.
- **zoom** contrôle les entrées à la souris, au clavier et au toucher dans les six biomes.
- **boutique** vérifie les récompenses des 360 vagues, la compatibilité des sauvegardes, le refus d’un achat trop cher, l’annulation, le débit unique et les apparences sur les tours existantes et nouvelles.
- **galerie** parcourt les 47 fiches au tactile et au clavier. Il contrôle les 18 portraits, les illustrations du bois, les quatre serres et les neuf raccourcis de **Mes skins**, puis teste l’achat avec le solde exact.
- **visee** contrôle les huit directions de tir aux cinq rangs de chaque apparence de Luciole et Comète. Il teste la stabilité du socle, le point de départ du tir et le changement de cible.
- **minuit** teste les collections du bois et de Jardin de minuit, le retour au classique, le rechargement sur une autre carte et le recul du laser à vitesse ×5.
- **recif** vérifie les trois achats du récif, le mélange des trois collections, leur sauvegarde et les cinq rangs.
- **pilotes** teste le choix gratuit depuis le portrait, la pause pendant une vague, la tenue mémorisée de chaque pilote, les achats, les anciennes sauvegardes, le changement de carte, la défaite et la réinitialisation.
- **checkpoint** teste le retour à l’état initial après une défaite, la sauvegarde, le décompte, la relance volontaire et le passage à une autre carte.
- **campagne** enchaîne les trois premières cartes à partir de 0 or avec la réparation du phare, du Centre et de l’Usine, les cinq recherches nécessaires, les deux modèles et les skins du pilote et de la serre. Il vérifie le solde après chaque achat, les apparences, l’annulation de la remise à zéro, l’effacement après confirmation et une victoire en repartant de zéro.
- **atlas** vérifie les 30 découvertes dans l’ordre, les variantes, les stratégies, les records, les effectifs par vague, la pause et la navigation entre niveaux.
- **defilement** vérifie les gestes sur le bandeau des tours, dans l’usine et sur l’atlas. Il contrôle les limites de chaque liste, l’absence d’achat pendant un glissement, le solde, le socle choisi et le zoom de la partie.
- **ville** contrôle les 44 réparations, la découverte des cinq îles, les quatre paliers de revenu du bonheur, les commandes, la sauvegarde et le verrouillage pendant une vague.
- **skins_ville** vérifie les douze achats, les 256 combinaisons d’apparences des bâtiments du port et leur persistance entre les cartes. Il teste aussi l’ouverture de l’Atelier depuis le cube de chaque skin.
- **calques** charge les 216 SVG, vérifie les socles des cinq îles, les ancrages et les accessoires de chaque lieu.
- **banque** vérifie le retrait de l’ancienne Banque sans remboursement, le revenu des lieux pendant les douze vagues, le changement de carte, la défaite et la remise à zéro.
- **recherche** parcourt les trois domaines et les dix fiches, vérifie les raccourcis, le suivi des prérequis, la sauvegarde, le point de départ et la conservation des modèles après réinitialisation de l’arbre.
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
