# LUMA · Atlas de la Citadelle

Niveaux 1 à 30 • Godot 4.7.2 Standard • GDScript • Rendu 2D Compatibility

[**Rapport d’équilibrage interactif**](EQUILIBRAGE.html) · [Tableaux et règles de calcul](EQUILIBRAGE.md)

Les simulations d’équilibrage de ces guides précèdent la refonte des chemins et l’allongement des vagues.

## Ouvrir le jeu

1. Décompresse l’archive complète.
2. Dans le gestionnaire de projets de Godot, choisis **Importer** et sélectionne **project.godot** dans le dossier **LUMA_Godot**.
3. Laisse Godot importer les textures et la police, puis appuie sur **F5** ou clique sur **Exécuter le projet**.
4. Choisis **Luciole**, touche un **+** pour la placer puis appuie sur **Lancer**.

La scène principale **scenes/niveau_01.tscn** associe la carte du jardin à sa définition de niveau. **F5** lance le projet. **F6** lance uniquement la scène ouverte. Le projet fonctionne hors ligne avec Godot standard. Tous les scripts sont en GDScript.

Le [guide d’architecture](ARCHITECTURE.md) explique comment ajouter une carte, un niveau, une tour, une attaque, une créature ou un thème.

Ouvre **Pause → Cartes et bestiaire** pour choisir parmi les 30 niveaux. Confirmer le changement termine la partie en cours. Après une [victoire](atelier_luma/Guide/References/victoire.jpg), clique sur **Continuer** ou appuie sur **Entrée** pour lancer la carte suivante. Au niveau 30, **Entrée** relance la dernière carte. Après une défaite, clique sur **Réessayer** pour relancer la carte ou sur **Ma ville** pour visiter la ville si elle est débloquée. Chaque niveau conserve son propre record.

Pour ouvrir directement une carte depuis le terminal, lance `godot --path . res://scenes/niveau_02.tscn` ou remplace **02** par le numéro voulu, de **01** à **30**.

## Jouer

Défends la serre pendant 8 vagues sur les deux premières cartes de chaque biome, 12 sur les deux suivantes et 15 sur la dernière. Un lancement déclenche une vague continue. Le rythme varie et les groupes les plus rapides peuvent rattraper les précédents. Le compteur en bas à droite inclut les créatures encore à venir.

Suis les flèches depuis chaque portail et répartis tes tours. Chaque voie mène à la serre par son propre chemin. Jusqu’à quatre portails peuvent être ouverts dès le départ. Quand un portail est grisé, son numéro indique la vague à partir de laquelle les créatures peuvent l’emprunter. Aux croisements, les créatures restent sur leur voie. Observe les flèches animées avant la première vague pour repérer les passages successifs. Dès le premier rang de Luciole, tu peux trouver sur chaque carte au moins un socle qui couvre deux voies ou, sur une carte à portail unique, deux passages distincts du même chemin. Les [30 cartes de l’atlas](README.md#les-30-cartes-et-leurs-boss) commencent avec 12 cœurs, 15 à 60 socles libres et aucune tour. Tu démarres avec **0 or** et une première Luciole offerte dans le jardin. Entre les vagues, prends tout le temps voulu pour préparer tes tours.

- Le bandeau du bas présente les neuf modèles avec leur apparence équipée et leur coût de construction. Un cadenas indique une tour à étudier ou à acheter à l’usine. Un prix rose signale un manque d’or.
- Choisis une tour puis un **+**, ou touche un emplacement avant de choisir la tour. Tu peux aussi faire glisser la tour vers le haut et la déposer sur un **+**.
- Luciole est disponible dès le départ pour 75 pièces d’or. Pour Givre et Comète, termine les recherches au [Centre technologique](#centre-technologique) puis achète le modèle à l’[usine](#usine). Chaque tour commence au niveau 1 et peut atteindre le niveau 5.
- Dans le jardin, essaie **Luciole sur le socle 02**, puis une seconde sur le **08** après la première vague. Clique sur un **+** pour voir la portée de Luciole. Avec une tour sélectionnée, [le tracé jaune](atelier_luma/Guide/References/portee_citadelle.jpg) indique les portions du chemin à sa portée.
- Sélectionne une tour pour l’améliorer ou la revendre (uniquement avant la première vague ou entre deux vagues). La vente demande deux clics. Tu récupères la somme investie avant la première vague puis 75 % de cette somme, arrondis à l’entier inférieur. Pour une Luciole offerte, seules les pièces dépensées en améliorations sont remboursables.
- Chaque biome propose [quatre ou cinq espèces et un boss](README.md#les-30-cartes-et-leurs-boss). Les quatre premières cartes du biome présentent chacune une nouvelle espèce dès la première vague. Au Jardin d’éveil, à la Clairière étoilée et au Pont de givre, une seconde espèce arrive à la vague 2. Dès la carte 6, des espèces de chaque biome précédent rejoignent les groupes locaux. Le boss intervient à la vague 15 de la cinquième carte et retire 12 cœurs s’il atteint la serre.
- Termine avec tous tes cœurs pour obtenir trois étoiles. Le jeu conserve ton meilleur résultat et tes préférences dans `user://citadelle.cfg`. Une partie en cours se termine si tu fermes le jeu.

| Commande | Fonction |
| --- | --- |
| 1 à 9 sur la carte | Choisir la tour qui porte ce numéro |
| T sur une Luciole ou une Comète sélectionnée | Ouvrir ou fermer le menu de ciblage après la recherche **Ciblage** |
| 1 à 4 dans Ciblage | Appliquer immédiatement la priorité à la tour sélectionnée |
| 5 dans Ciblage | Activer ou désactiver la priorité aux ennemis stratégiques en gardant le mode choisi |
| Entrée après un choix par numéro ou Échap | Fermer le menu en conservant la priorité |
| Maj + Entrée | Appliquer les deux réglages à toutes les tours du modèle |
| Tab ou Maj + Tab, puis Entrée | Parcourir les boutons de la carte ou de la pause et valider. Sur une carte personnalisée de plus de neuf modèles, Tab fait défiler les tours. |
| 1, 2, 3 au Centre technologique | Choisir Armement, Chimie ou Énergétique |
| T au Centre technologique | Ouvrir le catalogue des tours |
| Flèches au Centre technologique | Sélectionner la recherche voisine |
| Tab ou Maj + Tab, puis Entrée | Parcourir et activer les commandes du Centre |
| ← et → à l’usine | Faire défiler les fiches des tours |
| Tab, Maj + Tab, ↑ ou ↓ à l’usine, puis Entrée | Parcourir les boutons visibles et valider |
| Flèches et Entrée | Parcourir les emplacements et valider |
| A | Améliorer la tour choisie ou ouvrir ses spécialisations |
| ← ou →, puis Entrée dans Spécialisation | Acheter la spécialisation choisie. Échap ferme le menu sans achat. |
| Espace | Lancer une vague, faire une pause ou reprendre |
| Échap | Annuler, fermer un menu ou faire une pause |
| V | Changer la vitesse des vagues selon le cycle ×1 → ×2 → ×3 → ×4 → ×5 → ×1 |
| S | Ouvrir ou fermer la boutique de skins |
| B | Ouvrir ou fermer Cartes et bestiaire |
| Glissement, molette ou pavé tactile dans Cartes et bestiaire | Faire défiler les cartes horizontalement |
| ← → ou Maj + ← → dans Cartes et bestiaire | Changer de carte ou rejoindre le début du biome voisin |
| 1 à 9 ou Maj + 1 à 9 dans Cartes et bestiaire | Sélectionner une carte de 01 à 09 ou de 10 à 18, puis Entrée pour jouer |
| Début ou Fin dans Cartes et bestiaire | Sélectionner la première ou la dernière carte |
| Molette, pincement ou + et − sur la carte | Ajuster le zoom de 50 % à 250 %. Au-dessus de 95 %, glisser pour déplacer la carte |
| 0 ou Début sur la carte | Revenir au cadrage de départ à 95 % |
| C | Ouvrir ou fermer Ma ville en dehors des vagues |
| M, F hors de la boutique de skins | Son, plein écran |
| P | Pause |

Dans **Pause → Paramètres**, règle le **son**, la **musique** et le **jeu en arrière-plan** (pour laisser la partie active en changeant de fenêtre). La musique et le jeu en arrière-plan sont désactivés au départ. La croix ou **Échap** te ramène au menu de pause.

Dans **Pause → Admin**, active **Achats gratuits** pour acheter sans dépenser d’or, même avec un solde nul. Les conditions de déblocage restent en vigueur. La revente d’une tour tient compte uniquement de l’or réellement dépensé. **Skip story** passe l’histoire et **Victoire automatique** valide la carte dès le lancement d’une vague. L’atlas conserve les étoiles de cette victoire rapide. Seules les cartes terminées en jouant toutes les vagues comptent pour les succès de victoire et d’étoiles. Ces trois réglages sont désactivés par défaut et mémorisés après leur activation.

La scène de référence mesure 1 920 × 1 080. Le jeu adapte la taille de l’affichage en gardant les proportions du format paysage.

## Choisir une cible

Dans **Centre technologique → Armement**, étudie **Mécanique d’armement** pour **95 or**, puis [**Ciblage**](atelier_luma/Guide/References/recherche_ciblage.jpg). Cette recherche coûte **155 or**. Cet achat débloque les quatre modes et la priorité stratégique pour toutes les Lucioles et Comètes.

Quand le cadenas apparaît, les tours visent l’ennemi le plus avancé. Les préférences par modèle enregistrées avant cette mise à jour ou avant une réinitialisation du Centre reprennent effet dès que tu termines la recherche.

Sélectionne une Luciole ou une Comète puis ouvre [**Ciblage**](atelier_luma/Guide/References/ciblage.jpg). Clique sur une priorité ou appuie sur la touche correspondante pour l’appliquer immédiatement à cette tour. La partie reste en pause tant que le menu est ouvert. La tour ne compare que les ennemis vivants à portée.

| Touche | Priorité | Ennemi choisi |
| --- | --- | --- |
| 1 | Plus avancé | Celui qui a parcouru la plus grande distance sur le chemin. C’est le réglage initial. |
| 2 | Plus proche | Celui dont la distance au sol jusqu’à la tour est la plus courte. |
| 3 | Moins de PV | Celui à qui il reste le moins de points de vie. Un ennemi à 23 PV sur 23 passe avant un autre à 125 PV sur 700. |
| 4 | Plus de PV | Celui à qui il reste le plus de points de vie. Dans le même exemple, la tour vise celui à 125 PV. |

L’interrupteur **Priorité aux ennemis stratégiques** se combine avec les quatre modes. Il est désactivé par défaut. Quand tu l’actives, un bouclier s’affiche à côté de l’icône du mode. La tour applique ce mode aux ennemis stratégiques à portée en premier. S’il n’y en a aucun, elle compare tous les ennemis à portée comme d’habitude. Les cibles stratégiques sont Lampion, Figuine, Chapardeur, Boréole, Ruchou, Carillon, le Fourgon, les wagons et les bourgeons. L’aimant actif d’Aimantin a priorité sur tous les modes de Luciole.

En cas d’égalité, la tour vise le plus avancé. Le [réticule jaune](atelier_luma/Guide/References/cible_en_jeu.jpg) suit la cible de la tour sélectionnée. Les projectiles de Comète déjà partis gardent leur cible. Givre affiche **Toute la zone** jusqu’au niveau 4 et conserve ce comportement avec **Ralentissement constant**. Avec **Neutralisation individuelle**, Givre vise toujours en priorité les ennemis stratégiques à portée qui ne sont pas déjà gelés. Cette priorité est active même sans la recherche **Ciblage**. Le mode choisi départage les ennemis stratégiques et sert aussi en leur absence.

- La croix, le clic droit ou **Échap** ferme le menu et conserve le dernier choix. La tour garde sa priorité même après une amélioration.
- Le bouton **Appliquer sur les tours** suivi du nom du modèle remplace les réglages individuels de ce modèle et enregistre le mode et l’état de l’interrupteur. Les tours construites par la suite reprennent les deux réglages, même après un changement de carte, une défaite ou une réouverture du jeu. **Nouvelle partie** rétablit **Plus avancé** et désactive la priorité stratégique.

## Choisir son pilote

Clique ou touche le portrait en bas à gauche pour [voir les six pilotes](atelier_luma/Guide/References/choix_pilote.jpg). Une coche indique le pilote actif. Choisis un portrait pour reprendre la partie avec ce pilote, ou ferme avec la croix ou **Échap** pour conserver le choix actuel. Si une vague est en cours, elle reste en pause pendant la sélection.

Les touches **1 à 6** sélectionnent directement un pilote. Tu peux aussi utiliser les flèches puis **Entrée**. Changer de pilote est gratuit. Chaque pilote retrouve sa dernière tenue équipée dans **Skins → Pilotes**.

## Consulter les cartes et le bestiaire

Choisis [**Cartes et bestiaire**](atelier_luma/Guide/References/Bestiaire/carte_05.webp) dans le menu de pause. Tu peux aussi appuyer sur **B** pendant une vague ou à la fin de la carte. La partie reste en pause pendant la consultation.

Clique sur l’une des six planètes pour sélectionner la première des cinq cartes de son biome. Trois aperçus sont visibles à la fois. Le compteur du biome indique la position de la carte choisie. Les 30 cartes défilent sur [une seule rangée](atelier_luma/Guide/References/Cartes/defilement.webp). Fais glisser les aperçus ou la barre en dessous avec la souris ou le doigt. Tu peux aussi utiliser la molette, le pavé tactile ou les flèches latérales.

1. Sélectionne une carte avec la souris, le doigt ou les flèches **← →**. Si tu choisis une carte partiellement visible, la rangée se déplace juste assez pour la montrer en entier. Les étoiles indiquent ton meilleur résultat. Les totaux sous les portraits comptent les ennemis prévus dans les vagues et l’or maximal. Les renforts qui apparaissent pendant le combat s’ajoutent au compteur de la vague.
2. Sélectionne un portrait ou utilise les flèches **↑ ↓**. La fiche de la première nouvelle espèce s’ouvre par défaut. Les deux portraits portent la mention **Nouveau** quand tu découvres deux espèces sur la même carte. Sur la cinquième carte du biome, c’est celle du boss. Chaque fiche indique les points de vie, la vitesse de base, les cœurs perdus si la créature passe et le butin en or.
3. Sélectionne un numéro éclairé pour voir [les effectifs et les points de vie de cette vague](atelier_luma/Guide/References/Bestiaire/sautille.webp). **Page précédente** et **Page suivante** parcourent les vagues où cette espèce apparaît. Choisis **Toutes les vagues** pour revenir au total du niveau.
4. Si le grand portrait porte un compteur, clique dessus ou appuie sur **V** pour parcourir les poses et les renforts. Appuie sur **S** ou sur [**Stratégies**](atelier_luma/Guide/References/Bestiaire/strategies.webp) pour comparer deux tactiques. Ces exemples utilisent notamment Luciole, Givre, Comète et leurs modules.

**Retour** ou **Échap** revient à l’écran précédent. Le bouton sous les portraits ou **Entrée** permet de reprendre la partie, de rejouer ou de lancer une autre carte. Si une partie est en cours, tu dois confirmer le changement de carte. **Annuler** te ramène à la fiche consultée.

## Restaurer l’archipel

Avant la première vague ou entre deux vagues, clique sur la **serre** au bout du chemin ou touche-la pour ouvrir ta ville. Le bouton **Ma ville** est aussi disponible après une défaite. À la fin de la carte, tu peux utiliser **C**. Pendant une vague, la ville reste verrouillée, même en pause. **Retour**, **Échap** ou **C** permet de revenir à la partie. Les 30 cartes partagent [la même ville](atelier_luma/Guide/References/ville_complete.jpg).

Tu commences à [Port-Croissant](atelier_luma/Guide/References/ville.jpg). Clique sur une ruine ou touche-la pour la sélectionner. La [fiche du lieu](atelier_luma/Guide/References/ville_fiche.jpg) indique son rôle, le bonheur gagné et le revenu par vague. Dans la fiche, **Avant / après** ou **D** permet de comparer la ruine et le bâtiment restauré. Chaque réparation coûte entre **85 et 1 120 pièces** et reste acquise sur les cartes suivantes. Le socle de chaque île retrouve ses couleurs à mesure que tu restaures ses lieux.

| Île | Lieux | Pour la découvrir |
| --- | ---: | --- |
| Port-Croissant | 20 | Accessible au début |
| Baie d’Écume | 6 | Répare le phare et la gare des navettes au port |
| Les Alizés | 6 | Répare le moulin à eau de la baie |
| Cœur-Fleuri | 6 | Répare l’embarcadère du ballon des Alizés |
| Cap Stellaire | 6 | Répare la serre aux papillons de Cœur-Fleuri |

**Cinq navettes** reviennent au fil des travaux. À Port-Croissant, la gare débloque la bleue et le chantier naval la turquoise. Elles attendent à quai jusqu’à l’ouverture de la baie. L’atelier des planeurs des Alizés débloque la violette, la Maison Pivoine de Cœur-Fleuri la rose et la sphère céleste du Cap Stellaire la dorée. Cette visiteuse arrive du large et fait sa première escale au pied de l’escalier du Cap.

Les huit escales apparaissent au fil des découvertes et des réparations. Cherche la manche à air des Alizés, la terrasse de cristal du Cap ou le petit jardin de Cœur-Fleuri. Clique sur une navette à quai pour sélectionner le bâtiment qui l’a débloquée, même quand elle est en visite sur une autre île.

Les réparations rapportent de 1 à 3 points de bonheur par lieu, soit 75 points au total. Chaque île terminée en ajoute 5. La planète change d’expression tous les 20 points, jusqu’à **100**. Clique sur le bandeau du [bilan de bonheur](atelier_luma/Guide/References/ville_bonheur.jpg) puis sur une île pour la rejoindre.

- Clique sur **Repérer** ou appuie sur **R** pour cadrer le prochain lieu à restaurer. Un second appui ouvre sa fiche sans dépenser d’or. Les quatre raccourcis à gauche donnent accès aux bâtiments stratégiques du port.
- Zoome avec la molette, deux doigts ou les boutons **+** et **−**. Fais glisser la carte pour explorer l’île ou clique sur la mini-carte pour te déplacer. **0** rétablit la vue d’ensemble.
- Au clavier, **1 à 5** cadrent les îles découvertes. Les flèches et **Tab** parcourent les lieux. **I** affiche la fiche, **Z** agrandit la vue, **Entrée** valide l’action et **B** ouvre le bilan.

### Centre technologique

Répare le Centre à Port-Croissant, puis clique dessus pour afficher les [trois arbres de recherche](atelier_luma/Guide/References/centre_technique.jpg). Clique sur une recherche pour lire sa fiche à droite. Une fiole indique que les prérequis sont remplis. Clique sur **Rechercher** pour payer le prix affiché, de **95 à 220 pièces**. Le solde en haut de l’écran se met à jour immédiatement. Si le solde est insuffisant, le bouton est désactivé. Une coche indique une recherche acquise. Si une étape te manque, clique sur **Voir le prérequis**.

Ouvre [**Tours**](atelier_luma/Guide/References/catalogue_tours.jpg) avec **T**. Choisis un modèle pour [suivre ses recherches](atelier_luma/Guide/References/suivi_tour.jpg). Les prérequis directs apparaissent en jaune ou en vert selon leur avancement. Un liseré jaune indique les étapes intermédiaires à terminer. Clique sur la prochaine recherche proposée pour ouvrir sa fiche. Tu peux aussi survoler une tour associée à une recherche pour voir les étapes nécessaires.

Luciole est disponible dès le départ. Les huit autres modèles peuvent être achetés à l’usine après leurs études.

- Pour **Comète**, étudie **Calcul balistique**. Il te faut aussi **Explosifs**.
- **Givre** demande **Dispersion des fluides** et **Cryogénie**.

L’usine indique les recherches encore nécessaires. Le [tableau des neuf modèles](README.md#centre-technologique) détaille les études à mener pour chacun.

Les recherches sont enregistrées avec ta ville. À zéro cœur, tu retrouves celles du début de la carte. Pour recommencer seulement l’arbre, clique sur **Réinitialiser** en bas à gauche du Centre puis confirme. Cette action efface les recherches techniques payantes sans rembourser l’or dépensé. Les bâtiments réparés, les études génétiques et les modules restent acquis. Tu gardes les modèles achetés et leurs améliorations.

La flèche en haut à gauche et **C** te ramènent directement en ville. **Échap** ferme d’abord la fenêtre ou le suivi en cours. Les flèches du clavier changent la recherche sélectionnée. Utilise **Tab** pour parcourir les commandes et **Entrée** pour valider.

### Laboratoire génétique

Au Centre technologique, étudie **Mécanique d’armement**, puis **Assemblage modulaire**. Tu peux alors réparer le **Laboratoire génétique** pour **235 pièces**, indépendamment de l’Usine et de l’Atelier.

Chaque ennemi rencontré en combat rejoint le **Bestiaire**, même si tu n’as pas encore réparé le laboratoire. Tu peux y consulter les capacités des **37 espèces**, boss et renforts compris. Touche le spécimen dans le terrarium pour lire les conseils de combat.

Dix espèces permettent de lancer une étude pour **85 à 310 pièces**. Une seule étude peut être en cours, jusqu’à sa validation.

1. Choisis une espèce dans **Études** et clique sur **Lancer l’étude**. Par exemple, l’étude du Pom coûte **85 pièces** et démarre à **0 / 20**, même si tu as déjà éliminé des Pom.
2. Élimine **20 Pom**. Le bandeau de combat indique ta progression d’une carte à l’autre. Les autres espèces ne font pas avancer le compteur.
3. Quand le bandeau indique **À valider au labo**, clique sur le compteur entre deux vagues pour ouvrir directement la fiche. Clique sur **Valider l’étude**. La validation est gratuite. Tu peux alors lancer une autre étude et fabriquer les modules associés à l’Atelier si tu remplis leurs autres conditions.

Après une défaite, tu gardes les fiches découvertes et les éliminations de l’étude payée avant l’entrée sur la carte. Si tu as lancé une étude en cours de carte, elle est annulée et remboursée avec les autres achats de la carte.

### L’Atelier des modules

Aux Docks, juste au-dessus de l’Usine, [l’Atelier des modules](atelier_luma/Guide/References/atelier_modules.jpg) remplace la Résidence des ateliers. Si tu avais déjà réparé la résidence, l’Atelier est prêt. Sinon, achète **Mécanique d’armement**, puis **Assemblage modulaire** (**180 pièces**) au Centre technologique. La réparation de l’Atelier coûte **310 pièces** et rapporte **2 points de bonheur** et **1 pièce par vague réussie**.

Clique sur le bâtiment réparé ou sur **Atelier** à gauche. Les [**56 modules**](MODULES.txt) se répartissent en **10 familles**. Tu peux en fabriquer 55. Les modules liés à une espèce apparaissent après sa découverte. Le filtre **Fabricables** tient compte des prérequis et de ton or disponible. Tu peux **fabriquer gratuitement les Constellations** dès leur découverte. Les autres fabrications coûtent entre **245 et 705 pièces**. Chaque module fabriqué reste dans ta collection. À 100 de bonheur, la ville offre **Harmonie de l’archipel**, qui augmente la cadence de chaque tour équipée de 8 % par modèle différent posé (maximum 40 %).

Dans **Skins → Tours**, la jauge **Constellations** suit tes achats, y compris ceux déjà enregistrés. L’Atelier révèle **Collection vivante** à 5 skins de tours, **Esprit de famille** à 15, **Maîtrise artistique** à 25 et **Fil de lumière** à 35. Les apparences classiques, les pilotes et les bâtiments sont exclus. Chaque module peut équiper une seule tour par carte. Les quatre peuvent être actifs ensemble.

Clique sur **Détail** pour voir toutes les étapes de fabrication. Chaque prérequis du schéma ouvre sa fiche. Par exemple, pour fabriquer **Point de fusion**, valide **Régénération cellulaire** et fabrique **Braises persistantes**. En combat, Point de fusion libère les dégâts restants de Braises persistantes et des Brasiers sous la cible. Tu peux équiper les deux modules sur la même tour ou les répartir entre deux tours.

Chaque tour accepte **deux modules différents**. Répare l’Atelier et débloque un premier module pour accéder à **Usine → Modules**. Ouvre ensuite un emplacement sur un modèle compatible que tu possèdes. Avant ou entre les vagues, sélectionne un module fabriqué et touche un emplacement sous le nom du modèle. Touche à nouveau le même emplacement pour retirer le module gratuitement. Pour personnaliser une seule tour, sélectionne-la sur la carte, ouvre **Ma ville → Atelier** et utilise les cases **Socle**. Le modèle garde ses réglages d’une carte à l’autre. Le socle retrouve les réglages du modèle si tu lui redonnes la même paire. Clique sur l’illustration de la fiche pour lire un exemple et les limites du module.

**Pendant la vague**, l’icône sous la tour s’allume quand son module agit. Sélectionne la tour pour lire la durée restante, le nombre de charges ou le bonus en cours. Par exemple, **Batterie de secours** s’allume dès que deux ennemis sont à portée et s’éteint quand il n’en reste qu’un. Un effet permanent comme **Pointe renforcée** est indiqué comme passif.

**Chambre de réserve** fonctionne sur les neuf modèles. Après 3 s sans tirer, la tour effectue son attaque de base puis la répète à 200 % des dégâts, sur une autre cible si possible. Luciole avec Tir double peut ainsi toucher deux fois chacune de ses deux cibles.

**Achats groupés** réduit de 30 % chaque amélioration du deuxième exemplaire payant équipé, jusqu’au niveau 5. La remise expire à la fin de la vague ou dès la revente d’une tour. Pour deux Lucioles équipées, améliorer la seconde coûte 67, 98, 140 et 189 pièces, soit 211 pièces économisées. Le prix de pose reste inchangé.

**Poste isolé**, **Chambre de réserve** et **Tir par salves** conservent les effets de l’arme et du second module. Deux de ces modules peuvent donner quatre attaques par cycle si toutes les conditions sont réunies. Par exemple, un Canon lourd isolé avec Tir par salves peut envoyer deux obus sur chacune de ses deux cibles.

Les marques suivent les ennemis. Leur cercle se vide jusqu’à leur expiration. Les mines clignotent sur le chemin et les flaques de **Réaction acide** restent visibles jusqu’à leur explosion ou leur disparition. Le feu d’une autre tour peut les allumer. Les ennemis marqués par **Dernier souffle** peuvent exploser en chaîne.

Quand l’Atelier est sélectionné sur la carte, appuie sur **S** pour [voir ses quatre apparences](atelier_luma/Guide/References/BleuNuit/ville.webp). Lagon remplace les pinces mécaniques par des pinces de crabe, Canopée par des branches fleuries et Éclipse par deux croissants de lune.

![L’Atelier des modules aux Docks avec les skins Lagon, Canopée et Éclipse, de gauche à droite](atelier_luma/Guide/References/atelier_modules_skins.png)

### Usine

Termine **Mécanique d’armement** au Centre technologique, puis répare l’[Usine](atelier_luma/Guide/References/usine.jpg) à Port-Croissant. Clique sur le bâtiment, puis choisis l’un des neuf modèles en bas de l’écran. Les flèches et la molette permettent de les parcourir en boucle.

Clique sur **Acheter** sous le modèle de ton choix. Luciole est disponible au départ. Givre coûte **360 pièces**, Comète **485**. Chaque modèle reste acquis pour les 30 cartes.

Les six autres modèles coûtent 180 pièces pour le Canon lourd, 210 pour le Sniper, 270 pour le Railgun, 250 pour l’Artillerie, 205 pour la Tour IEM et 225 pour la Tour inhibitrice. Tous peuvent être posés après achat.

Les neuf modèles possèdent leurs propres [améliorations](atelier_luma/Guide/References/ameliorations.jpg). Le prix affiché est celui du prochain palier. Les bonus prennent effet immédiatement sur les tours du même modèle, y compris celles déjà placées.

| Amélioration | Premier palier | Deuxième palier | Troisième palier |
| --- | ---: | ---: | ---: |
| Portée ou rayon d’explosion pour Artillerie | +6 % pour 135 | +12 % pour 320 | +18 % pour 535 |
| Vitesse de tir | +10 % pour 120 | +20 % pour 310 | +30 % pour 520 |
| Niveau maximal et dégâts à tous les rangs | 4 et +12 % pour 385 | 5 et +24 % pour 750 | — |
| Modules | Premier emplacement pour 180 | Second emplacement pour 360 | — |

Sur la carte, construis une tour sur un socle puis utilise **Améliorer** pour la faire progresser jusqu’au niveau autorisé. Les prix ci-dessous sont en pièces d’or pour chaque étape. Les étoiles indiquent le [niveau atteint](atelier_luma/Guide/References/niveau5.jpg).

| Modèle | Construction | Niveau 2 | Niveau 3 | Niveau 4 | Niveau 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Luciole | 75 | 95 | 140 | 200 | 270 |
| Givre | 100 | 95 | 145 | 185 | 235 |
| Comète | 150 | 140 | 210 | 270 | 360 |
| Canon lourd | 135 | 125 | 175 | 245 | 325 |
| Sniper | 140 | 125 | 185 | 235 | 320 |
| Railgun | 155 | 150 | 210 | 270 | 355 |
| Artillerie | 180 | 160 | 230 | 295 | 390 |
| Tour IEM | 105 | 100 | 145 | 185 | 240 |
| Tour inhibitrice | 100 | 95 | 135 | 180 | 230 |

Les huit paliers à l’usine coûtent au total 3 075 pièces par modèle. La [fiche des tours](EQUILIBRAGE_2026-12-24.html#armes) donne les dégâts à chaque rang avec et sans augmentation du plafond. Les paliers de cadence et de portée ne changent pas les dégâts par tir.

Pour Luciole, les **270 pièces** du niveau 5 incluent la [spécialisation](README.md#spécialiser-luciole). Clique sur **Spécialiser** et choisis le tir simultané sur deux cibles ou le bonus de 50 % sur les ennemis qui subissent un malus. Le choix reste attaché à cette tour jusqu’à sa vente ou à la fin de la partie. Une Luciole déjà au niveau 5 dans une ancienne sauvegarde peut se spécialiser gratuitement.

Pour Givre, les **235 pièces** du niveau 5 incluent la [spécialisation](README.md#spécialiser-givre). Le vent glacial ralentit en continu de 52 % les ennemis dans la zone. Avec la prison de glace, chaque onde de Givre conserve ses dégâts et son ralentissement de zone. La prison se recharge séparément en **3 s**. Elle immobilise une cible pendant 0,8 s et la laisse vulnérable aux autres tirs. Les boss se libèrent plus vite. Une Givre déjà au niveau 5 dans une ancienne sauvegarde peut aussi choisir gratuitement.

Pour [Comète, Sniper et la Tour inhibitrice](README.md#spécialiser-comète-sniper-et-la-tour-inhibitrice), le prix du niveau 5 couvre aussi la branche choisie. **Comète** (360 pièces) embrase le sol ou frappe toute sa zone. **Sniper** (320 pièces) gagne une portée infinie ou 3 % de dégâts par élimination. La **Tour inhibitrice** (230 pièces) renforce les tours proches ou retourne les soins contre les ennemis. Dans le labo des attaques, appuie sur **S** pour comparer les deux options.

**Artillerie** vise au hasard sur toute la carte dès le niveau 1. Ses améliorations de portée élargissent les explosions. Elle tire toutes les 1,8 s et inflige 36, 58, 90, 125 ou 216 dégâts selon son niveau. Au niveau 5, le rayon de base vaut 132. Avec tous les paliers de l’Usine, elle atteint 268 dégâts toutes les 1,38 s et un rayon de 155,76, avant modules.

La [Tour IEM, l’Artillerie et le Canon lourd](README.md#spécialiser-la-tour-iem-lartillerie-et-le-canon-lourd) ont aussi deux spécialisations au niveau 5. La bombe magnétique et le tapis de bombes se déclenchent automatiquement dès qu’une cible est disponible et que le délai de recharge est écoulé. Les autres choix ajoutent des effets aux attaques ordinaires.

Au niveau 5, le [Railgun](README.md#spécialiser-le-railgun) propose deux passifs pour **355 pièces**. **Rebond mural** prolonge le tir jusqu’au bord du terrain et le renvoie une fois. **Tir guidé** remonte la voie de la cible vers le portail et traverse les ennemis jusqu’à la première sortie de portée. Dans le labo, appuie sur **6** puis sur **S** pour comparer les tirs.

### Revenus de la ville

Chaque lieu réparé rapporte **1 à 21 pièces par vague défendue**. Le bonheur ajoute **25 pièces par palier atteint**. Le boss compte aussi. Pour toucher le bonus et le revenu de la ville, termine la vague avec au moins une élimination.

| Bonheur de la ville | Bonus cumulé par vague réussie |
| --- | ---: |
| 0 à 24 | 0 pièce |
| 25 à 49 | +25 pièces |
| 50 à 74 | +50 pièces |
| 75 à 99 | +75 pièces |
| 100 | +100 pièces |

Avec 44 lieux réparés et 100 de bonheur, la ville rapporte **469 pièces par vague défendue**. Le **+** du compteur d’or de la boutique affiche la part des lieux et celle du bonheur.

## Économiser et dépenser son or

Le montant indiqué sur **Lancer** inclut le bonus de fin de vague et le revenu de ta ville. Le butin des créatures arrêtées s’y ajoute. Le bilan de victoire distingue le total gagné, la part de la ville, les dépenses nettes sur les socles et la marge disponible avant les achats permanents. L’or conservé inclut aussi le solde d’entrée et déduit tous les achats. Ce solde reste disponible entre les cartes et à la réouverture du jeu. En cas de défaite, tu retrouves le solde de début de carte.

Hors ville, les cartes ordinaires rapportent au maximum **1 800 pièces** dans le premier biome, puis 72 de plus par biome. Les cartes de boss ajoutent 100 pièces et le butin du boss. La répartition entre le butin et le bonus varie selon les groupes.

- Les renforts ne rapportent pas d’or. Détruire Figuine avant l’éclosion permet de toucher son butin.
- Le Chapardeur peut emporter jusqu’à 25 pièces, dans la limite de 100 pièces par vague et du solde disponible. Il n’enlève aucun cœur. Arrête-le sur le retour pour récupérer son sac. La vague reste active jusqu’au départ du dernier voleur.

À chaque changement de carte ou relance, tu repars sans tour. Si tu as moins de 75 pièces et aucune tour dans le jardin, tu peux y placer une Luciole gratuitement sur le socle de ton choix.

Sur les autres cartes, **avant de lancer la vague 1**, tant que tu as posé moins de tours que de portails actifs en vague 1 et qu’aucun de tes modèles n’est abordable, la mention **Prêt** apparaît sur les tours débloquées. Choisis-en une et pose-la normalement (par exemple jusqu’à deux tours sur une carte à deux portails actifs en vague 1). Le prix est déduit à la pose, même si ton solde devient négatif. Tes gains remboursent automatiquement la somme manquante, sans intérêt. Une fois la vague 1 lancée, le prêt n’est plus disponible pour le reste de la carte. Tu dois pouvoir payer les améliorations et les tours suivantes.

La sauvegarde conserve le solde négatif. Si une relance ou un changement de carte te laisse avec une dette antérieure avant la vague 1, tu peux poser une Luciole de secours par portail actif sans alourdir ta dette. La retirer ne rapporte rien.

## Acheter un skin

Une fois la boutique débloquée, ouvre **Skins** depuis le bandeau ou la ville, ou clique directement sur son bâtiment. Le raccourci **S** fonctionne aussi en pause et à la fin de la carte. Le temps s’arrête pendant les achats. Clique sur un onglet ou utilise **←**, **→** ou **Tab**.

Sélectionne une apparence à droite. Clique à nouveau dessus ou utilise **Maj + son numéro** pour [agrandir un skin](atelier_luma/Guide/References/BleuNuit/apercu_tour.jpg). Utilise **Maj + ↑** ou **Maj + ↓** pour parcourir les skins du groupe. Clique sur [**Comparer**](atelier_luma/Guide/References/BleuNuit/comparaison_tours.jpg) ou appuie sur **C** pour voir côte à côte le skin équipé et ta sélection. Pour les tours, les flèches de comparaison changent de collection en gardant la même tour. Tu peux ouvrir les aperçus même si tu n’as pas assez d’or. **Échap** revient à l’écran précédent. Le **+** du compteur d’or rappelle comment gagner des pièces.

Clique sur [**Mes skins**](atelier_luma/Guide/References/BleuNuit/mes_skins.jpg) ou appuie sur **I** pour voir tes quinze apparences actuelles. Filtre par catégorie pour retrouver toutes tes apparences incluses ou achetées. Une vignette ouvre la fiche correspondante.

- [Tours](atelier_luma/Guide/References/BleuNuit/tours_modulaires.jpg) propose sept familles pour les neuf modèles. [Les petits pilotes](atelier_luma/Guide/References/petits_pilotes.jpg) sont inclus et équipés par défaut.
- [Pilotes](atelier_luma/Guide/References/BleuNuit/zelie.webp) propose six personnages. Chacun a une tenue classique gratuite et deux tenues à 240 pièces chacune, Lunaire et Amanite.
- [Serre](atelier_luma/Guide/References/BleuNuit/serre.webp) inclut la Classique et propose Lagon, Canopée et Éclipse à **160 pièces chacune**.
- [Ville](atelier_luma/Guide/References/BleuNuit/ville.webp) propose Lagon, Canopée et Éclipse pour le Centre technologique, l’Usine, le Laboratoire génétique et l’Atelier des modules. Le classique est inclus. Les douze variantes coûtent **160 pièces** chacune.

Dans **Tours**, choisis un modèle à droite. Les sept vignettes à gauche affichent alors ce modèle dans chaque famille. Par exemple, [sélectionne Comète](atelier_luma/Guide/References/BleuNuit/familles_comete.jpg), puis clique sur le nom d’une famille ou utilise **↑** et **↓**. Le cadre coloré indique la famille affichée au centre. La coche verte identifie le skin équipé. Le compteur à droite indique combien de skins tu possèdes dans la famille sélectionnée.

Tu peux mélanger les [sept familles](atelier_luma/Guide/References/tours_70.jpg). Après **Les petits pilotes**, tu trouveras **Les veilleurs du port**, **Les tisseurs de ciel**, **Les plis du vent**, **Le jardin des sentinelles**, **Les îlots vivants** et **La fanfare du port**.

Un skin coûte **20 pièces** pour Luciole, Canon lourd ou Sniper, **30 pièces** pour Givre, Railgun, Artillerie, Tour IEM ou Tour inhibitrice et **40 pièces** pour Comète. Chaque achat reste disponible sur les 30 cartes. Pour construire une nouvelle tour, il faut aussi débloquer son modèle à l’Usine.

**Retirer le skin** rétablit le petit pilote de la tour choisie. Les anciens achats du Bois, de Jardin de minuit et du Récif enchanté donnent respectivement accès aux Veilleurs du port, aux Tisseurs de ciel et aux Plis du vent pour les mêmes tours. Le jeu conserve les choix équipés.

Dans **Pilotes**, choisis le Guide, Zélie, Tao, Alba, Nils ou Mei. Utilise les portraits ou les flèches **↑** et **↓**. La coche indique qui apparaît en bas à gauche de la carte. Tu peux examiner les tenues sans changer de personnage. Clique sur **Équiper** ou **Confirmer l’achat** pour valider ton choix. Chaque achat est propre au pilote sélectionné. Par exemple, [Amanite pour Alba](atelier_luma/Guide/References/alba_amanite.jpg) permet d’afficher [Alba avec son chapeau de champignon](atelier_luma/Guide/References/guide_alba.jpg). Tous les pilotes suivent les mêmes règles de jeu.

Depuis **Ma ville**, clique sur **Skins** ou appuie sur **S** pour accéder directement à l’onglet **Ville**. Choisis le bâtiment à la souris ou avec **↑** et **↓**. Tu peux [mélanger les collections](atelier_luma/Guide/References/ville_melange.jpg) et choisir une apparence avant de réparer. Le bâtiment reste en ruine jusqu’à sa réparation.

Clique sur **Acheter** ou sélectionne une carte avec les touches **1** à **9**. Dans **Serre** et **Ville**, **1** équipe le style classique et **2** à **4** sélectionnent les trois collections. Vérifie le solde qui restera pour tes tours puis choisis **Confirmer l’achat** ou **Entrée**. **Échap** annule la confirmation.

Chaque skin s’achète une seule fois. Change gratuitement d’apparence avec **Équiper** ou reviens au classique. Tu peux combiner les collections du pilote et de la serre librement. Tes choix s’appliquent aux 30 cartes et à leurs aperçus. Les skins conservent les caractéristiques des tours et le tracé du chemin.

## Repartir de zéro

Au premier lancement de la Citadelle, tout le monde repart avec **0 or**, le port en ruine, les apparences classiques, les réglages par défaut et aucun record. Le nouveau profil utilise `user://citadelle.cfg`. Les anciennes sauvegardes `user://jardin.cfg` et `user://archipel.cfg` restent intactes et les anciens achats ne sont pas remboursés.

À la réouverture du jeu, tu retrouves la carte et la vague en cours avec tes cœurs, ton or et tes tours. Un combat interrompu revient en pause. Le jeu effectue une sauvegarde automatique toutes les cinq secondes pendant le combat et lorsqu’il est mis en pause ou fermé.

**Si tu perds ton dernier cœur**, le jeu [restaure la progression de début de carte](atelier_luma/Guide/References/point_de_depart.jpg) et l’enregistre immédiatement. Les gains et dépenses de cette tentative sont annulés, y compris les achats de skins, les réparations et les améliorations. Tes records et tes réglages restent intacts.

[La même carte redémarre](atelier_luma/Guide/References/retour_carte.jpg) après cinq secondes avec 12 cœurs, les socles libres et la vague 1 prête à lancer. Clique sur **Réessayer** ou appuie sur **Entrée** pour repartir plus tôt. Le décompte se met en pause si tu ouvres un autre menu.

Dans le menu de pause, **Recommencer** relance la carte à la vague 1 avec ton solde actuel et les emplacements libres. Après une victoire, **Rejouer** fait de même. Tu conserves tes bâtiments, tes recherches, les modèles et les améliorations de l’usine, les achats de la boutique et les records.

**Nouvelle partie** se trouve dans le [menu de pause](atelier_luma/Guide/References/pause.jpg). **Annuler** ou **Échap** conserve la progression. [**Tout effacer**](atelier_luma/Guide/References/nouvelle_partie.jpg) supprime définitivement le solde, la ville et tous ses achats, les skins achetés et les records de toutes les cartes. Les préférences audio, les réglages Admin et le mode d’affichage sont conservés.

Tu retrouves [le jardin vide](atelier_luma/Guide/References/zero_jardin.jpg) avec 12 cœurs, 0 or et les skins classiques. Place la Luciole offerte avant de lancer la vague. En arrêtant les 21 Pom de la première vague, tu gagnes 89 pièces, de quoi acheter une deuxième Luciole.

## Préparer une illustration

L’[atelier graphique](atelier_luma/COMMENCER_ICI.md) réunit les références du jardin et une scène de comparaison. Ouvre **atelier_luma/atelier.tscn** avec **F6** pour y tester une image. L’export **LUMA** exclut les outils et les planches.

## Modifier le niveau dans Godot

Les 30 cartes héritent de [ile.tscn](scenes/ile.tscn). Chaque carte se compose directement dans sa scène, par exemple [petales.tscn](scenes/petales.tscn). Le [guide de composition](ARCHITECTURE.md#une-carte) détaille les pièces réutilisables, les contrôles et les captures en jeu.

| Nœud | Modification |
| --- | --- |
| Chemin | La campagne affiche les pistes illustrées d’origine. Une retouche de courbe déclenche le dessin automatique de la piste. Active **Relief actif** et laisse **Relief précalculé** vide pour afficher les collines, terrasses, cours d’eau et ponts dynamiques. |
| Chemin → Relief précalculé | La carte 26 utilise un [décor précalculé](ARCHITECTURE.md#une-carte). Après un changement de tracé ou de socle, le jeu le masque jusqu’à sa mise à jour avec `atelier_luma/terrains/recompiler.sh`. |
| Chemin → Cours | Ajoute une courbe d’eau, de lave ou de faille. Le pont apparaît à l’intersection et suit la direction du chemin. |
| Portee | Active **Guider avant départ** pour montrer les trajets des portails ouverts. Les flèches disparaissent pendant le survol avec une tour à placer ou dès la première vague. |
| Chemin → Voies | Ajoute jusqu’à trois voies dans l’ordre d’ouverture. Pour chacune, indique la première vague active et dessine une courbe complète de son portail jusqu’à la porte de la serre. |
| Acces | Le premier portail et la serre suivent les points extrêmes de la courbe principale. Les autres portails sont créés au lancement. Déplace leurs sprites enfants pour ajuster les illustrations par rapport à la piste. |
| Socles | Déplace les repères, règle **Orientation** et laisse **Depart** sur **libre**. Pour un emplacement supplémentaire, instancie [socle.tscn](scenes/socle.tscn) avec un nom unique. |
| Decor | Règle le fond de l’île, la planète, les détails du terrain et les accessoires. Un [ancrage](scripts/presentation/map/terrain/ancrage.gd) peut lier un accessoire à un socle, une voie ou un cours d’eau. |
| Decor → Terrasse | Ajoute [terrasse.tscn](scenes/terrasse.tscn) et indique les socles à soutenir ou un contour libre. |
| Decor/Brise | Choisis l’ambiance et la quantité de particules. |
| Acteurs | Les instances de tours et de créatures sont ajoutées au lancement puis triées selon leur coordonnée Y. |
| Portee et Effets | Les flèches, rayons de portée, halos, effets de gel, impacts et récompenses sont dessinés en jeu. |

Les socles sont numérotés à partir de 01 dans les scènes et de 0 dans la simulation. La sauvegarde associe chaque tour à l’identifiant du socle, par défaut le nom du repère. Conserve cet identifiant et ceux des portails quand tu déplaces un élément. Relance le niveau pour jouer la nouvelle géométrie.

### Où modifier le jeu

| Objectif | Fichier ou dossier |
| --- | --- |
| Changer la vie, le budget ou les tours disponibles | [Les 30 définitions de niveau](content/levels) |
| Modifier les vagues, les récompenses ou le boss final | [Les six bestiaires](content/biomes) et [le calendrier des vagues](scripts/domain/definitions/biome_roster.gd) |
| Régler une tour, ses rangs et son attaque | [content/towers](content/towers) |
| Régler les caractéristiques d’une espèce | [content/species](content/species) |
| Modifier le prix des skins | [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Régler le prix, le revenu ou le bonheur d’un lieu | `coutOr`, `orParVague` et `bonheur` du plan de [l’archipel](ARCHITECTURE.md#ville) |
| Régler les paliers de bonheur et leur revenu | `HAPPINESS_THRESHOLDS` et `GOLD_PER_THRESHOLD` dans [CityState](scripts/domain/city_state.gd) |
| Régler le prix des skins de bâtiments | `BUILDING_PRICE` dans [skin_collection.gd](scripts/domain/skin_collection.gd) |
| Modifier le prix des recherches et les prérequis des tours | `TECH`, `GEN`, `MODULES` et `TOWERS` dans [research_catalog.gd](scripts/domain/definitions/research_catalog.gd) |
| Régler les prix et les bonus de l’usine | `MODEL_COST`, `UPGRADE_COST`, `BONUS_PERCENT` et `UPGRADE_LIMITS` dans [city_state.gd](scripts/domain/city_state.gd) |
| Remplacer les apparences des acteurs, les icônes ou la palette | [orbital.tres](content/styles/orbital.tres) et [bois.tres](content/styles/bois.tres) |
| Construire un autre niveau ou une autre carte | [scenes/niveau.tscn](scenes/niveau.tscn) et [scenes/carte.tscn](scenes/carte.tscn) |

## Vérifier et empaqueter

Depuis la racine du projet, importe les ressources puis lance les scénarios sans écran. Pour en choisir quelques-uns, consulte [les tests par fonctionnalité](ARCHITECTURE.md#points-dentrée-et-tests-ciblés) et lance par exemple `tests/verifier.sh partie reprise`.

```sh
godot --headless --import
godot --headless --script res://tests/architecture.gd
godot --headless --script res://tests/regles.gd
godot --headless --script res://tests/ciblage.gd
godot --headless --script res://tests/specialisations.gd
godot --headless --script res://tests/balance.gd
godot --headless --script res://tests/pret.gd
godot --headless --script res://tests/partie.gd
godot --headless --script res://tests/admin.gd
godot --headless --script res://tests/opale.gd
godot --headless --script res://tests/bois.gd
godot --headless --script res://tests/biomes.gd
godot --headless --script res://tests/modules.gd
godot --headless --script res://tests/modules_combat.gd
godot --headless --script res://tests/effets_modules.gd
godot --headless --script res://tests/equilibrage.gd
godot --headless --script res://tests/support/floraison.gd
godot --headless --script res://tests/bestiaire.gd
godot --headless --script res://tests/escales.gd
godot --headless --script res://tests/cartographie.gd
godot --headless --script res://tests/terrains.gd
godot --headless --script res://tests/portail.gd
godot --headless --script res://tests/givre.gd
godot --headless --script res://tests/comete.gd
godot --headless --script res://tests/visee.gd
godot --headless --script res://tests/zoom.gd
godot --headless --script res://tests/zoom_ville.gd
godot --headless --script res://tests/boutique.gd
godot --headless --script res://tests/galerie.gd
godot --headless --script res://tests/minuit.gd
godot --headless --script res://tests/recif.gd
godot --headless --script res://tests/pilotes.gd
godot --headless --script res://tests/checkpoint.gd
godot --headless --script res://tests/reprise.gd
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
- **pret** vérifie la pose à crédit avant la vague 1 jusqu’à une tour par portail actif, le verrouillage dès le lancement de la vague 1, la sauvegarde, la revente et le remboursement par les gains d’une vague.
- **partie** pilote la scène du jardin à la souris, au clavier et au tactile jusqu’aux écrans de fin.
- **admin** vérifie les achats à 0 or, le retour aux tarifs normaux, les reventes, les vols du Chapardeur, la victoire automatique et la sauvegarde des réglages.
- **opale** vérifie le passage du jardin au sillon d’opale, le tracé, la distance des seize socles, la victoire avec 12 cœurs et la défaite sans renforts.
- **bois** vérifie l’accès depuis la clairière, les images du bois, les dimensions du chemin, la charge de Mycélios, la victoire à vitesse ×3 et la défaite sans achat.
- **modules** vérifie le bestiaire, le paiement et la validation des études, les sauvegardes et les prérequis des 55 modules à fabriquer. Il contrôle aussi les arbres détaillés et le filtre **Fabricables**. Le test **ville** vérifie aussi la récompense des 100 points de bonheur.
- **constellations** vérifie les quatre paliers, les doublons, les bonus, les pistes ouvertes, les traversées répétées et la reprise en pleine vague.
- **modules_combat** compare les 247 associations de modules et de tours à des essais sans équipement. Il vérifie les activations, les expirations et la reprise des effets en cours.
- **effets_modules** vérifie les deux emplacements, les effets de combat et toutes les paires compatibles.
- **equilibrage** compare les profils depuis le jardin et suit les dépenses carte par carte.
- **floraison** compare une défense témoin, la Tour inhibitrice, Blessure profonde et des renforts sans anti-soin sur les cartes 22, 27 et 29.
- **biomes** parcourt les 30 niveaux depuis 0 or. Il vérifie les 1 204 socles, les six boss et les 330 vagues avec la même ville et le même portefeuille.
- **bestiaire** isole les capacités, les renforts, le ciblage, les soins, les boucliers et le trajet de l’or dérobé.
- **escales** vérifie les six îles, la correspondance entre les 30 pistes et les trajectoires, les flèches des 27 cartes à plusieurs entrées, les 13 accessoires, la pause, les portions à portée de Givre et les 120 combinaisons de carte et de serre.
- **cartographie** mesure les voies et la couverture de tir des socles, détecte les conflits de décor et peut capturer le jeu.
- **terrains** déplace des pistes, un cours d’eau et un socle en mémoire puis vérifie la reprise après réaménagement.
- **portail** vérifie les tracés, les vagues d’ouverture, la répartition des ennemis, les animations et la reprise à quatre entrées.
- **givre** contrôle les impulsions des sept apparences de Givre, la portée du vent et la superposition des tempêtes dans le jardin.
- **comete** vérifie la courbure des tirs horizontaux et verticaux, la stabilité de la traînée quand la cible tourne, les impacts simultanés à ×5, la pause, la revente, les skins et l’apparence de Givre.
- **zoom** contrôle les entrées à la souris, au clavier et au toucher dans les six biomes.
- **zoom_ville** vérifie l’ancrage de la molette, la continuité du mouvement, les tuiles des cinq îles et la fermeture pendant le chargement.
- **boutique** vérifie les récompenses des 330 vagues, la compatibilité des sauvegardes, le refus d’un achat trop cher, l’annulation, le débit unique et les apparences sur les tours existantes et nouvelles.
- **galerie** parcourt les 101 fiches au tactile et au clavier, vérifie les 15 emplacements de **Mes skins** et teste l’achat avec le solde exact.
- **visee** contrôle les huit directions de tir et le recul aux cinq rangs des 49 tours orientables. Il vérifie aussi le corps et les éclats des 21 tours fixes.
- **minuit** teste la migration du Bois, l’achat des Tisseurs de ciel, le retour aux petits pilotes, le rechargement sur une autre carte et le recul à vitesse ×5.
- **recif** vérifie la migration des trois anciennes familles, les neuf achats de la Fanfare, le mélange des familles, leur sauvegarde et les cinq rangs.
- **pilotes** teste le choix gratuit depuis le portrait, la pause pendant une vague, la tenue mémorisée de chaque pilote, les achats, les anciennes sauvegardes, le changement de carte, la défaite et la réinitialisation.
- **checkpoint** teste le retour à l’état initial après une défaite, la sauvegarde, le décompte, la relance volontaire et le passage à une autre carte.
- **reprise** vérifie la réouverture du jeu sur la carte active entre deux vagues et pendant un combat, la restauration des tours et projectiles et le point de départ après une défaite.
- **campagne** enchaîne les trois premières cartes à partir de 0 or avec la réparation du phare, du Centre et de l’Usine, les cinq recherches nécessaires, les deux modèles et les skins du pilote et de la serre. Il vérifie le solde après chaque achat, les apparences, l’annulation de la remise à zéro, l’effacement après confirmation et une victoire en repartant de zéro.
- **atlas** vérifie les 30 découvertes dans l’ordre, les variantes, les stratégies, les records, les effectifs par vague, la pause et la navigation entre niveaux.
- **defilement** vérifie les gestes sur le bandeau des tours, dans l’usine et sur l’atlas. Il contrôle les limites de chaque liste, l’absence d’achat pendant un glissement, le solde, le socle choisi et le zoom de la partie.
- **ville** contrôle les 44 réparations, la découverte des cinq îles, les quatre paliers de revenu du bonheur, les commandes, la sauvegarde et le verrouillage pendant une vague.
- **skins_ville** vérifie les douze achats, les 256 combinaisons d’apparences des bâtiments du port et leur persistance entre les cartes. Il teste aussi l’ouverture de l’Atelier depuis le cube de chaque skin.
- **calques** charge les 216 SVG, vérifie les socles des cinq îles, les ancrages et les accessoires de chaque lieu.
- **banque** vérifie le retrait de l’ancienne Banque sans remboursement, le revenu des lieux pendant les huit vagues du jardin, le changement de carte, la défaite et la remise à zéro.
- **recherche** parcourt les trois domaines et les neuf fiches, vérifie les raccourcis, le suivi des prérequis, la sauvegarde, le point de départ et la conservation des modèles après réinitialisation de l’arbre.
- **technologies** vérifie la reprise des anciens profils, les prix des études, les prérequis de l’usine et la pose des tours.
- **usine** contrôle les neuf fiches, l’achat des huit modèles payants, les prérequis, les 72 paliers des neuf tours, la portée et la cadence, les cinq rangs, la revente, la sauvegarde et la remise à zéro.
- **extensions** essaie une autre carte avec deux socles, une quatrième tour à quatre rangs, une attaque et une espèce de test, une seule vague et un thème modifié.
- **atelier** vérifie les exemples graphiques, les quatre familles et la comparaison avec la référence.

Pour produire uniquement les données d’exécution, un préréglage d’export nommé **LUMA** est fourni. Le paquet PCK contient les ressources importées et les scripts. Il se lance avec le moteur Godot et ne remplace pas le projet source.

```sh
godot --headless --export-pack LUMA ../LUMA_Godot.pck
godot --main-pack ../LUMA_Godot.pck
```

Pour un exécutable autonome, ajoute dans Godot le préréglage de la plateforme visée et les modèles d’export correspondants.
