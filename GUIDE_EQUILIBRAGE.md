# LUMA · Guide d’équilibrage de la campagne

**24 décembre 2026 · Deuxième passe** · [Bilan des dix profils](EQUILIBRAGE_2026-12-24.md) · [Rapport interactif par vague](EQUILIBRAGE_2026-12-24.html) · [Tier list des neuf tours](EQUILIBRAGE_2026-12-24.html#tiers) · [52 modules classés](EQUILIBRAGE_2026-12-24.html#modules)

Le jeu actuel compte 330 vagues réparties en séries de 8, 8, 12, 12 et 15 par biome. Les mesures du 24 décembre portent sur les 30 scènes locales et les neuf modèles. Les dix profils avec erreurs sont rejoués avant et après réglage. Deux témoins optimisés et des essais isolés complètent le bilan. Les [commandes de reproduction](EQUILIBRAGE_2026-12-24.md#reproduire-les-mesures) utilisent les nouvelles règles de décision.

**Réglages en jeu depuis le dernier rapport.** Le [tableau des neuf réglages](EQUILIBRAGE_2026-12-24.html#neuf) et la tier list décrivent les simulations précédentes. Les six valeurs suivantes et le retour à la finale d’origine de la carte 6 n’ont pas encore été évalués ensemble.

| Module | Effet actuel |
| --- | --- |
| Pointe renforcée | +20 % sur l’impact principal avant les protections |
| Batterie de secours | +25 % de dégâts et +10 % de temps de recharge dès deux ennemis à portée |
| Alternateur | Tir lourd à 130 %, tir rapide à 75 %, délai après le tir lourd à 72 % du cycle |
| Cœur dense | +40 % dans les 55 % centraux, sans réduction de rayon |
| Duel | +150 % sur cible isolée, soit 250 dégâts pour un tir de 100 |
| Mine de passage | 150 % des dégâts de la tour |

Chambre de réserve répète l’attaque des neuf modèles à 200 % après 3 s de repos. Acharnement ajoute +10 % par tir après le premier, jusqu’à +60 %. Brise-glace inflige 80 % des dégâts de base aux voisins.

**Effets répétés et économie.** Chaque sortie suivie d’un retour à portée prépare un nouvel impact à +70 % pour Déjà-vu. Chaque impact d’Hors saison sur une cible ralentie prolonge de 2 s ses marques actives de brûlure, de balise et de réduction des soins. Son bonus de dégâts reste à +45 %. Achats groupés réduit de 30 % chaque amélioration éligible des niveaux 2 à 5. La remise expire à la fin de la vague ou à la revente d’une tour.

**Artillerie en jeu.** La portée est infinie dès la pose. Chaque niveau tire toutes les 1,8 s avant les paliers d’Usine et inflige respectivement 36, 58, 90, 125 ou 216 dégâts. Le rang 5 coûte toujours 1 255 or au total, avec un rayon de base de 132. Avec tous les paliers, on obtient 268 dégâts toutes les 1,38 s dans un rayon de 155,76 avant modules. Les paliers de portée élargissent les explosions de 6, 12 puis 18 %, y compris celles du Tapis de bombes. Longue course atteint son plafond à 3 000 unités. Le [banc d’Artillerie](EQUILIBRAGE_2026-12-24.html#artillerie) compare cinq réglages par spécialisation sur dix vagues.

**La clairière étoilée.** La vague 8 retrouve sa puissance de 36 et ses 72 s de départs. Les 18 premiers Pom sont suivis de 27 Méduses, puis de 12 Pom, de 18 Méduses et enfin de 18 Filous. Les 93 ennemis totalisent 149 364 PV à +115 % de vitesse. La variante de 62 s du rapport reste identifiée dans les sauvegardes qui l’ont déjà commencée.

Le [comparatif historique des 17 modules](EQUILIBRAGE_2026-12-24.html#renforts) conserve les essais du renfort initial de 35 %. Harmonie de l’archipel confère +8 % par modèle distinct, jusqu’à +40 %. Sur une salve, Alternateur avance le second tir après un tir lourd tout en maintenant un cycle de 1,75.

**Luciole après la deuxième passe.** Au rang 4, ses dégâts de base sont de 49 et sa portée de 324. Au rang 5, ils sont de 65 et 335. Les trois premiers rangs sont inchangés. Les cinq socles déplacés, le calendrier des finales et les primes sont documentés dans le bilan. Les essais de paires sur la carte 6 sont reproductibles avec [duos.gd](tests/support/duos.gd). [classement.gd](tests/support/classement.gd) mesure les 51 modules de combat et la remise d’Achats groupés.

Les objectifs de la section 1 demeurent les critères de lecture. Les chiffres, les parcours et les seuils historiques ci-dessous permettent de retrouver les comparaisons du 18 décembre. Pour les valeurs en jeu, consulter les réglages ci-dessus et [la liste des modules](MODULES.txt).

**Document de reprise du 18 décembre 2026**

LUMA est un jeu de défense de tours. Le joueur protège une serre sur 30 cartes. Il dépense le même or pour tenir la prochaine vague, restaurer sa ville et améliorer durablement ses tours. **La décision centrale est de savoir combien dépenser maintenant pour pouvoir investir dans la suite.**

Pour reprendre le projet, lire d’abord les **intentions du créateur** (section 1). Les sections 2 à 5 expliquent les règles actuelles, la section 6 présente les sept campagnes de référence et les sections 7 et 8 indiquent quoi vérifier et comment. Les montants, seuils de test et compositions peuvent évoluer en respectant les intentions.

> Le [rapport HTML interactif](EQUILIBRAGE.html) et les [tableaux détaillés](EQUILIBRAGE.md) précèdent les réductions de cadence de Comète et de portée de Givre ainsi que le changement du Laboratoire génétique. Les tableaux de ce guide conservent les mesures du 18 décembre, antérieures au retrait du Lance-acide, à la suppression de certains modules et à la révision des prérequis. La [liste actuelle des modules](MODULES.txt) détaille les 51 fabrications et la récompense de ville.

## 1. Les règles fixées par le créateur

### Deux façons de gagner, avec une place pour les joueurs intermédiaires

| Style de jeu | Ce que le joueur maîtrise | Ce que le jeu doit lui permettre |
| --- | --- | --- |
| **Tactique** | Il choisit les virages, les doubles passages, les priorités de tir et les bonnes associations. Il investit dans quelques améliorations utiles. | Finir avec des revenus et un budget de défense plus faibles. Une bonne décision de placement doit pouvoir économiser plusieurs achats. |
| **Économie** | Il répare tôt les lieux rentables, surveille ses dépenses et finance des modèles, paliers et modules. | Compenser des placements imparfaits et certaines lacunes tactiques par plus de puissance de feu. Même riche, il doit encore lire les vagues et adapter sa défense. |
| **Mixte** | Il progresse sans optimiser chaque achat, peut se tromper de socle, revendre à perte ou investir un peu tard. | Pouvoir finir malgré des erreurs raisonnables. Une seule séquence d’achats gagnante serait un échec d’équilibrage. |

**Tout acheter** est un objectif de faisabilité mathématique. Une partie exceptionnelle doit permettre de gagner, de reconstruire toute la ville et d’acheter tous les modèles, toutes les recherches, toutes les améliorations et tous les modules. Le joueur ordinaire peut laisser une partie du catalogue de côté. Les apparences facultatives font l’objet d’un calcul séparé.

### Ce que la difficulté doit décourager ou empêcher

- **Gaspiller durablement et négliger la ville** doit finir par bloquer la progression. Une mauvaise dépense isolée doit rester rattrapable.
- **Ignorer à la fois les améliorations permanentes et les modules** doit mener à une impasse, même avec de l’or et beaucoup de tours. Aucune obligation distincte d’acheter chaque catégorie ou un module précis n’a été fixée.
- **Terminer avec seulement un, deux ou trois modèles** doit devenir trop difficile. Il faut que le joueur ait réellement besoin d’au moins **quatre modèles différents sur l’ensemble de la campagne**, Luciole comprise. Quatre exemplaires identiques ne comptent que pour un modèle.
- **Imposer un achat unique pour contrer une menace** enlèverait au joueur son choix de stratégie. Préserver plusieurs réponses crédibles, avec des coûts et des prérequis différents. La régénération en est le cas de référence.
- **Accumuler trop d’or sans arbitrage** rendrait la ville et le placement secondaires. Le créateur a jugé trop généreux les anciens soldes de 1 256 après la première planète pour un joueur dépensier et de plus de 20 000 en fin de partie. Ces exemples servent à repérer un excès de revenus.

**Aucun verrou de diversité.** Les ennemis, boss compris, ne doivent jamais compter les modèles achetés, posés ou ayant tiré pour devenir vulnérables. Le joueur peut gagner une carte avec moins de quatre modèles. La diversité doit découler des problèmes successifs à résoudre. Les tests comptent les modèles ayant tiré, puis il faut vérifier que le quatrième apporte une vraie solution en essayant de s’en passer.

### Ce qu’une prochaine passe doit couvrir

1. Revoir ensemble les gains et coûts en or, les PV des ennemis et boss, les dégâts avec et sans Usine, les effets des modules et la composition des vagues de chaque carte.
2. Partir avec **Luciole seule**. Respecter les déblocages réels et la liberté d’achat. Inclure les neuf modèles dans l’évaluation, même si un joueur donné n’en utilise qu’une partie.
3. Autoriser **jusqu’à deux modules distincts par tour**. Le module **Comité d’accueil** (`M074`) a été supprimé à la demande du créateur.
4. Dès le deuxième biome, réutiliser les espèces des biomes précédents pour composer des menaces variées. Préserver le temps d’apprentissage de chaque nouveauté.
5. Laisser normalement une **marge confortable après la défense d’une carte**. Engloutir tout le revenu local en poses et en rangs doit signaler une grosse erreur. Utiliser ensuite cette marge pour la ville ou l’Usine est un choix sain.
6. Rendre les résultats compréhensibles dans un rapport HTML, avec les dépenses **en jeu** et **hors jeu** séparées, et montrer quelles tours et quels modules paraissent trop forts ou trop faibles.

## 2. Départ, progression et déblocages

La campagne de référence traverse une seule fois les **6 planètes** de 5 cartes, chacune de **12 vagues**, soit 360 vagues. Une planète correspond ici à un biome. La ville possède son propre archipel de 5 îles. Le jeu autorise les retours par l’atlas. Les simulations de campagne ne comptent aucun revenu de carte répétée.

- **Départ** — 0 or, aucun achat, Luciole seule. Dans le jardin, plateau vide et solde inférieur à 75, la pose de secours est gratuite. Les sept Pom valent 28 or et la première prime 52, soit 80 or pour la suite. Un test qui crée `Simulation` sans lui transmettre le portefeuille peut accorder par erreur les 150 or par défaut du niveau.
- **Carte** — les tours et leurs rangs sont locaux. Chaque carte commence avec 12 cœurs. Il faut en garder au moins un après la vague 12. On obtient trois étoiles à 12 cœurs, deux de 7 à 11 et une de 1 à 6. Un boss qui passe retire 12 cœurs.
- **Défaite** — le jeu restaure l’or, les réparations, les achats, les équipements et les apparences d’entrée. Le bestiaire conserve les rencontres. Seule une étude déjà payée à l’entrée garde ses nouvelles éliminations. Un « blocage » indique l’échec d’une stratégie donnée. Le joueur peut réessayer et s’adapter.

### Ce qui doit être accessible au moment de l’achat

| Objectif | Chemin actuel | Coût permanent |
| --- | --- | ---: |
| Accéder à l’Usine | Centre technologique 185 → Mécanique d’armement 95 → Usine 285 | 565 |
| Régler les priorités de tir des tours compatibles | Centre technologique 185 → Mécanique d’armement 95 → Ciblage 155 | 435 depuis zéro |
| Obtenir Givre | Tronc commun → Dispersion des fluides 95 → Cryogénie 110 → modèle 360 | 1 130 depuis zéro |
| Obtenir Comète | Tronc commun → Calcul balistique 135 → Explosifs 145 → modèle 485 | 1 330 depuis zéro |
| Obtenir les deux | Payer le tronc commun une seule fois | 1 895 depuis zéro |
| Réparer le Laboratoire | Centre technologique 185 → Mécanique d’armement 95 → Assemblage modulaire 180 → Laboratoire 235 | 695 depuis zéro |
| Réparer l’Atelier | Centre technologique 185 → Mécanique d’armement 95 → Assemblage modulaire 180 → Atelier 310 | 770 depuis zéro |
| Équiper Poste isolé sur Luciole | Atelier compris 770 → Usine 285 → Poste isolé 245 → premier emplacement 180 | 1 480 depuis zéro |

Le prix d’un modèle exclut sa pose. L’accès aux îles dépend des réparations préalables. Les technologies, études génétiques et modules ont leurs propres conditions.

Depuis le 19 décembre, une rencontre ouvre la fiche du bestiaire. Le joueur paie le lancement d’une seule étude à la fois, puis élimine le nombre demandé d’ennemis de cette espèce. Il doit revenir au laboratoire pour valider gratuitement l’étude et libérer la place. Dans le parcours **Tout acheter** de `tests/support/parcours.gd`, le joueur lance l’étude de Frisson avant la carte 28 et la valide avant la carte 29 pour fabriquer les derniers modules.

## 3. Suivre l’or sans compter deux fois une dépense

Un seul portefeuille relie les cartes. **La durée de l’achat détermine sa catégorie**, même si l’achat est effectué entre deux vagues.

| Colonne | Calcul |
| --- | --- |
| Gains | Butin obtenu + primes versées + revenus de ville − vols non récupérés. Une restitution annule le vol correspondant. |
| En jeu | Poses + montées en rang sur la carte − remboursements effectifs. |
| Hors jeu | Réparations + technologies + génétique + modèles + paliers d’Usine + modules. Isoler les apparences si elles sont achetées. |
| Marge après défense | Gains − en jeu. C’est le montant produit par la carte pour investir ou épargner. |
| Solde de sortie | Solde d’entrée + marge après défense − hors jeu − éventuelles apparences comptées à part. |

**Exemple tiré du rapport** — carte 29, profil Économie. Le joueur entre avec 5 434, gagne 7 788, dépense 6 290 en défense et 0 hors jeu. Il produit **1 498** sur cette carte et repart avec **6 932**. Vérifier aussi la trésorerie avant chaque vague. La prime finale ne finance pas une tour dont on a besoin au départ.

### D’où vient la marge

- **Vagues.** Hors ville, une carte ordinaire du biome `b` numéroté de 1 à 6 rapporte au mieux `1 800 + 72 × (b − 1)`. Une carte de boss ajoute 100 et le butin du boss. Plafond de campagne actuel de 60 855, dont 36 556 de butin et 24 299 de primes.
- **Répartition.** Le jeu retranche le butin programmé du budget de vague pour calculer la prime. Si le résultat est inférieur à 5, le jeu accorde 5 et déduit l’avance des primes suivantes de la carte. Ajouter des ennemis peut avancer le versement sans augmenter le total. Les renforts ne paient rien. Une vague sans élimination ne verse ni prime ni revenu de ville.
- **Ville.** Les 44 lieux réparés produisent ensemble 369 par vague. Chaque seuil de bonheur atteint (25, 50, 75, 100) ajoute 25. Maximum de **469 par vague**, soit **5 628 par carte**. Le Marché couvert coûte 195 et rapporte 5 par vague. Il s’amortit en 39 vagues rémunérées, plus vite s’il débloque un seuil. Un investissement précoce a donc un effet durable.
- **Revente.** Avant le premier lancement de la carte, remboursement intégral. Ensuite, 75 % du montant réellement payé, arrondi à l’entier inférieur. Revendre une pose gratuite rapporte zéro pour cette pose. Garder les remises dans la base de calcul.

| Tout acheter le 18 décembre | 44 lieux | 21 technologies | 10 études | 9 modèles payants | 80 paliers | 64 modules | Total hors jeu |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Or | 18 795 | 3 355 | 1 810 | 2 370 | 30 750 | 25 645 | **82 725** |

Dans la référence, la ville fournit 104 895 des 165 750 gagnés. Après 75 200 de défense et 82 725 d’achats, il reste **7 825**. Les 87 apparences coûteraient 6 900 de plus, soit **925** de réserve. Ce calcul ne suffit pas à lui seul à établir la faisabilité. Il faut aussi réussir les 30 cartes avec les achats accessibles et payables à chaque instant.

## 4. Tours, Usine et modules

**L’Usine améliore les neuf modèles, y compris dans les campagnes simulées.** Chaque palier s’achète séparément pour un modèle et profite à tous ses exemplaires. Le pilote de campagne paie ces achats via `GameSession.upgrade_model`. Les essais isolés peuvent précharger les paliers pour comparer deux défenses.

| Branche permanente | Prix successifs | Effets totaux aux paliers successifs |
| --- | --- | --- |
| Portée | 135 / 320 / 535 | Rayon de base × 1,06 / 1,12 / 1,18 |
| Cadence | 120 / 310 / 520 | Délai de base entre tirs ÷ 1,10 / 1,20 / 1,30 |
| Plafond et dégâts | 385 / 750 | Rang maximal 4 puis 5, dégâts de tous les rangs +12 % puis +24 %, arrondis à l’entier le plus proche |
| Modules | 180 / 360 | Un puis deux emplacements par modèle, après réparation de l’Atelier et déblocage d’un premier module |

Les trois premières branches coûtent **3 075** par modèle, soit **3 615** avec les deux emplacements de modules. Sans palier de plafond, une tour peut déjà monter au rang 3. Débloquer le rang 5 laisse les montées locales à payer. Une Luciole de rang 3 inflige 36 dégâts. Acheter les deux paliers de plafond porte ses dégâts à 45 au même rang. Atteindre le rang 5 sur la carte coûte encore 200 + 270 et porte les dégâts à 93.

**Comparatif historique du 18 décembre.** Le [rapport du 24 décembre](EQUILIBRAGE_2026-12-24.html#tiers) donne les résultats des neuf modèles actuels et les [cinq niveaux d’Artillerie](EQUILIBRAGE_2026-12-24.html#artillerie).

| Modèle | Rôle | Modèle hors jeu | Pose en jeu | Cumul en jeu au rang 5 | Dégâts R3 sans Usine | R3 avec plafond 5 | R5 avec plafond 5 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Luciole | Tir rapide, finition | 0 | 75 | 780 | 36 | 45 | 93 |
| Givre | Ralentissement de zone | 360 | 100 | 760 | 15 | 19 | 35 |
| Comète | Explosion sur les groupes | 485 | 150 | 1 130 | 96 | 119 | 221 |
| Canon lourd | Gros impacts, blindés et boss | 180 | 135 | 1 005 | 167 | 207 | 434 |
| Sniper | Longue portée | 210 | 140 | 1 005 | 141 | 175 | 347 |
| Railgun | Transpercement en ligne | 270 | 155 | 1 140 | 148 | 184 | 365 |
| Artillerie | Bombardement sur toute la piste | 250 | 180 | 1 255 | 75 | 93 | 176 |
| Lance-acide | Zone corrosive persistante | 185 | 145 | 1 090 | 63 | 78 | 157 |
| Tour IEM | Boucliers et champs ennemis | 205 | 105 | 775 | 28 | 35 | 68 |
| Tour inhibitrice | Interruption des soins | 225 | 100 | 740 | 29 | 36 | 71 |

Prix avant remises, cumul incluant la pose. Dégâts de la statistique de base avant effets d’attaque, protections et modules. Pour comparer deux tours, tenir compte aussi des cibles touchées, du temps à portée et du temps de tir gagné par les autres tours grâce au contrôle.

**Atelier.** Un module fabriqué une fois est réutilisable sur tous les exemplaires compatibles. La paire choisie sur un socle remplace celle du modèle pour cette tour. Deux cases au total, sans doublon. Le montage est gratuit entre les vagues et figé au lancement. Parmi les 52 modules, 51 ont un effet de combat. **Harmonie de l’archipel** (`M103`) est offert à 100 points de bonheur et augmente la cadence de la tour équipée de 8 % par modèle différent posé, jusqu’à 40 %. Mesurer **Achats groupés** (`M102`) en or économisé. Pour deux poses payantes du même modèle équipé, le second exemplaire bénéficie de 30 % de remise sur chaque amélioration du niveau 2 au niveau 5, avec un prix arrondi au supérieur. Monter la seconde Luciole au niveau 5 coûte 494 pièces au lieu de 705, hors pose. La remise expire à la fin de la vague ou lors d’une revente.

### Retouches appliquées depuis la dernière simulation

- **Comète** — cadence diminuée d’environ 3 %, puis de 5 % supplémentaires. Le facteur total vaut `0,97 × 0,95 = 0,9215`, soit environ −7,85 % de tirs par seconde. Les délais actuels du rang 1 au rang 5 valent 1,621 / 1,509 / 1,398 / 1,307 / 1,229 seconde avant bonus. Pour ralentir une tour, augmenter son délai.
- **Givre** — rayon de frappe réduit d’environ 3 %. Rayons actuels de 219 / 241 / 264 / 283 / 303 avant bonus. La force du ralentissement reste inchangée.

## 5. Construire une difficulté qui laisse le choix

Chaque biome introduit quatre espèces ordinaires, à raison d’une découverte par carte, puis un boss à la vague 12 de la cinquième. Dès la carte 6, **chaque carte** fait revenir des espèces de tous les biomes antérieurs. Répartir les invités entre les vagues. Jouer sur les délais, la vitesse, les escortes et les intervalles pour que les groupes se rejoignent là où les placements comptent. Éviter d’exiger un contre avant son déblocage.

Les PV ordinaires valent `max(1, arrondi(PV de base × puissance))`. Pour la vague d’indice `i` de 0 à 11, la puissance vaut `max(1 + 0,11 × i, final_power × PRESSURE[i])`. Le paramètre `final_power` dépend de la carte. Vérifier la longueur du trajet et les doubles passages avant de le modifier. Les boss ont des PV fixes.

| Carte | 5 | 10 | 15 | 20 | 25 | 30 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Boss | Roi Pom | Mycélios | Sirocco | Amirale Floé | Dame Azalée | Umbro |
| PV | 2 650 | 5 200 | 8 600 | 14 500 | 21 400 | 29 500 |
| Butin | 90 | 110 | 130 | 150 | 175 | 200 |

| Menace | Réglage en vigueur | Choix à préserver |
| --- | --- | --- |
| Vent arrière | Cartes 21, 26, 30, vague 10. Vitesse +25 %, +135 %, +80 %. | Couvrir plusieurs passages ou retenir les groupes dans les zones de tir. |
| La déferlante | Carte 26, vague 9. Vitesse +205 %. Le blindage passe de 40 à 300 entre 1,5 et 3 fois la vitesse normale. | Ralentir diminue aussi le blindage. Associer Givre à Comète. Préparer aussi la vague rapide suivante. |
| Plaques de grès | Cartes 24 et 28, vague 10. Réduction de 26 puis 350 par impact, minimum 1 dégât. Carte 28, puissance des ennemis × 0,86 avant calcul des PV. | Tirs lourds et ralentissement, ou plusieurs Snipers avec Givre. L’essai Économie passe sans Canon lourd sur cette carte. |
| Floraison | Cartes 22, 27, 29, vague 10. Soins de 6 %, 12 %, 24 % des PV maximaux par seconde, par dixième de seconde. | Couper les soins, les réduire avec un module ou concentrer assez de dégâts. |

### Exemple de décision de conception · Floraison sur la carte 29

L’ancien taux de 74 % par seconde rendait la Tour inhibitrice trop déterminante. Le taux de 24 % conserve un intérêt à l’anti-soin tout en laissant trois réponses. Voici le dernier essai isolé de la vague 10, avec 12 cœurs, les paliers au maximum et des tours de rang 5. La colonne en jeu ne couvre que la défense locale.

| Défense | En jeu | Cœurs restants |
| --- | ---: | ---: |
| Témoin avec deux Canons lourds, Comète et Luciole | 3 920 | 0 |
| Deux Comètes, Givre et Tour inhibitrice pour interrompre les soins | 3 760 | 12 |
| Même témoin avec Blessure profonde à la place d’Acharnement sur les Canons et Luciole | 3 920 | 12 |
| Même témoin renforcé d’un Sniper et d’un Canon, sans anti-soin | 5 930 | 12 |

**Blessure profonde** (`M022`) convient à Luciole, au Sniper, au Canon lourd et au Railgun. La cible blessée reçoit 75 % de soins en moins pendant 3 secondes. Les impacts renouvellent la durée sans cumuler la réduction. Sous marquage continu, 24 % devient 6 %. Prévoir Inhibiteurs cellulaires (140), Pulsations de soin (255) et le module (490), en plus des bâtiments. Carillon apparaît sur la carte 22. Après le lancement de l’étude, éliminer trois Carillons et valider au Laboratoire.

Le joueur peut donc investir dans un équipement permanent ou engager 2 010 de plus sur cette défense. La [campagne Économie](EQUILIBRAGE.html#strategie) a aussi réussi la carte entière sans posséder la Tour inhibitrice ni Blessure profonde. Sur cette carte, les profils Mixte et Quatre modèles utilisent le module sans posséder la tour.

## 6. Les sept campagnes de référence

Les profils sont des joueurs automatisés déterministes, avec un ordre de placement et une politique d’achat. Les cinq premiers doivent pouvoir gagner. Les deux derniers servent à vérifier les conséquences de choix extrêmes. Les chiffres précèdent les retouches de Comète et Givre. Seules les cartes gagnées entrent dans les totaux, la défaite annulant les dépenses de la tentative.

| Profil et identifiant | Cartes gagnées | Modèles ayant tiré | Gains | En jeu | Hors jeu | Solde | Cœurs perdus cumulés |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Tout acheter · `parfait` | 30 | 10 | 165 750 | 75 200 | 82 725 | 7 825 | 0 |
| Tactique · `tactique` | 30 | 6 | 100 925 | 66 475 | 27 880 | 6 570 | 8 |
| Économie · `fortune` | 30 | 8 | 157 580 | 95 335 | 54 365 | 7 880 | 0 |
| Mixte · `mixte` | 30 | 8 | 122 502 | 81 767 | 33 930 | 6 805 | 0 |
| Quatre modèles · `quatuor` | 30 | 4 | 111 018 | 79 725 | 25 800 | 5 493 | 0 |
| Dépenses excessives · `prodigue` | 9 | 3 | 16 826 | 14 110 | 2 405 | 311 | 11 |
| Sans paliers ni modules · `sans` | 14 | 3 | 42 630 | 28 155 | 11 470 | 3 005 | 4 |

### Ce que chaque essai permet de vérifier

- **Tout acheter** achève les réparations carte 17 et finance les dix modèles avec tous leurs paliers. Le contrôle final porte sur ce que le joueur possède réellement.
- **Tactique** privilégie les doubles passages et réduit ses budgets dès la carte 12. **Économie** répare les 44 lieux et peut dépenser 28 860 de plus en défense que Tactique. Ces deux joueurs abordent les mêmes vagues.
- **Mixte** construit, améliore puis revend à perte une Luciole sur les cartes paires à partir de la quatrième. Cela éprouve une erreur récurrente précise. La tolérance à des placements médiocres ou à d’autres erreurs reste à vérifier avec des joueurs.
- **Quatre modèles** termine avec Luciole, Comète, Givre et Canon lourd. Ce quatuor est un exemple viable. Il faut conserver de la place pour d’autres combinaisons.
- **Dépenses excessives** achète quelques paliers mais ne répare que le Centre et l’Usine. Il lui reste 406 après la carte 5. Il dépense déjà 2 035 pour 1 896 gagnés carte 6 et échoue carte 10, vague 12.
- **Sans paliers ni modules** peut acheter des modèles et payer les rangs locaux 1 à 3. Il échoue carte 15, vague 12, face à Sirocco, les 13 socles au rang 3. Son problème est la puissance disponible malgré sa réserve.

**Point de vigilance.** Sur les 150 cartes jouées par les cinq profils gagnants, la défense absorbe plus de 90 % des gains à six reprises. Cela concerne Quatre modèles (cartes 26, 28, 29 et 30), Tactique (26) et Mixte (29). Sur la carte 26, Quatre modèles engage 4 225 sur 4 500, soit seulement **275** de marge. Tactique conserve 374 et termine à 9 cœurs. Vérifier ces cas en priorité. Une marge positive peut rester trop étroite pour l’expérience souhaitée. Le repère de 90 % sert ici à identifier les cartes les plus tendues.

## 7. Comment vérifier une prochaine modification

### Distinguer les intentions des seuils automatiques

Les seuils suivants viennent des [tests de campagne](tests/equilibrage.gd) et des [contrôles des biomes](tests/biomes.gd). Ils peuvent être réévalués avec une justification. Le jeu ne prélève aucun or à ces seuils et ne provoque aucune défaite programmée pour les atteindre.

| Cas | Contrôles actuels |
| --- | --- |
| Cinq profils gagnants | 30 victoires, au moins quatre modèles ayant tiré, défense inférieure aux gains sur chaque carte et à 75 % des gains cumulés, solde final inférieur à 10 000 avant apparences. |
| Quatre modèles | Exactement les quatre modèles attendus ont tiré. |
| Tout acheter | Les neuf modèles ont tiré. Aucun cœur perdu, achats fonctionnels complets et réserve suffisante pour les apparences. Le test des biomes impose aussi de conserver au moins 25 % des gains de **chaque** carte après défense. |
| Composition | Aucun ennemi avant sa découverte. Dès la carte 6, chaque biome précédent est représenté sur la carte et au moins 9 vagues sur 12 réunissent au moins trois espèces programmées. |
| Deux profils en échec | Au moins cinq victoires et moins de trente. La défaite restaure l’or d’entrée. Les cartes 10 et 15 observées peuvent changer. |
| Dépenses excessives | Au plus 500 après la carte 5, deux lieux réparés et moins de 1 000 au blocage. |
| Sans paliers ni modules | Au moins 30 lieux réparés, plus de 2 000 en réserve, plateau rempli au rang 3 sans module. |

### Vérifier qu’une quatrième tour apporte vraiment quelque chose

Le [test des trios](tests/support/trios.gd) essaie les 120 combinaisons de trois modèles parmi dix. Seules 36 incluent Luciole, indispensable au départ. Les épreuves sont isolées, dans cet ordre de filtrage. Les chiffres sont les nombres de trios qui ont passé **toutes les épreuves jusque-là**.

| Série | Départ | Carte 28 V10 | Carte 29 V10 | Carte 26 V9 et V10 | Carte 30 V12 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Budgets locaux de 4 100 / 4 400 / 3 700 / 5 350 | 120 | 38 | 9 | 0 | Aucun candidat |
| Avec Luciole, tous les socles au rang 5, budget libre | 36 | 15 | 15 | 0 | Aucun candidat |

Les essais autorisent les meilleurs paliers et plusieurs ordres de pose, avec des paires de modules fixées par modèle. Les deux vagues de la carte 26 gardent la même défense. **Aucun trio essayé n’a passé la série.** Il reste des placements, ciblages, échanges de modules et reventes inexplorés. Si un trio réussit, reproduire sa campagne depuis zéro et chercher quelle menace il neutralise trop facilement avant de modifier les vagues.

### Comparer les tours et modules

Le [tableau de puissance](EQUILIBRAGE.html#puissance) repose sur des essais isolés avec réserve et cœurs de test. Chaque tour est comparée à un socle vide dans 20 situations, soit 200 comparaisons. Pour les 63 modules de combat, 4 131 comparaisons sur 17 situations opposent la même tour avec et sans l’effet étudié. Ces essais ne mesurent ni le prix du chemin de déblocage ni la difficulté ressentie.

- **Score** — chaque ennemi programmé éliminé rapporte ses PV initiaux pondérés par la fraction du trajet restant. Diviser la somme par les PV programmés et multiplier par 100. Les renforts peuvent coûter des cœurs même s’ils sont exclus du score.
- **Rendement pour 1 000 or** — multiplier la somme des gains de score par 1 000 et diviser par la somme des coûts. Pour une tour, prendre pose et rangs. Pour un module, prendre son prix permanent. Comparer les tours entre elles et les modules entre eux.
- **Signaux du rapport** — pour les tours, faible sous 85 % de la médiane, très fort au-dessus de 125 %. Pour les modules, seuils de 50 % et 200 %. Examiner les cœurs sauvés, les meilleures situations et les synergies. Un module anti-soin peut être décisif malgré une moyenne basse.
- **Consigne de réglage du créateur** — renforcer nettement les éléments faibles, légèrement les intermédiaires et réduire légèrement les très forts. Vérifier le rôle sur des vagues adaptées avant toute retouche. Cette consigne guidait la passe précédente. Réévaluer les éléments concernés avant de reproduire les corrections.

## 8. Reprendre le travail dans le dépôt

| Question | Où vérifier |
| --- | --- |
| Quand l’or et les achats sont-ils conservés ? | [Session](scripts/application/game_session.gd), [restauration après défaite](scripts/application/level_checkpoint.gd), [transactions](scripts/domain/tower_shop.gd), [fin de vague](scripts/domain/simulation.gd) |
| Quels achats sont disponibles et rentables ? | [Ville et Usine](scripts/domain/city_state.gd), [archipel](ville/archipel/archipel.tres), [prérequis et prix](scripts/domain/definitions/research_catalog.gd) |
| Comment sont calculés les tirs et effets ? | [Statistiques des tours](content/towers), [attaques](scripts/domain/attacks), [combat](scripts/domain/combat.gd), [impacts](scripts/domain/module_impact.gd), [effets différés](scripts/domain/module_effects.gd) |
| Où régler une vague de campagne ? | [Niveaux et invités](content/levels), [espèces](content/species), [biomes](content/biomes), [génération par BiomeRoster.make_waves](scripts/domain/definitions/biome_roster.gd), [capacités spéciales](scripts/domain/encounters.gd) |
| Que décide le joueur automatisé ? | [Achats, budgets, socles et modèles](tests/support/parcours.gd), [relevé par vague](tests/support/releve.gd) |

Pour retrouver les ennemis actifs, partir des six ressources de biome et des invités de chaque niveau. Le dossier `content/species` conserve aussi des ressources inutilisées dans cette campagne, dont `roi_volcan`. Les 360 vagues sont générées depuis les biomes. Éditer une ancienne vague de `content/waves` ne suffit donc pas à modifier la campagne.

### Commandes pour une future campagne de tests

Depuis la racine du projet avec Godot 4.7.2. Importer les ressources au premier lancement. Les commandes suivantes sont fournies pour la prochaine session qui devra simuler le jeu.

```sh
godot --headless --path . --import

# Profils les plus sensibles, puis les sept profils et les contrôles complémentaires
godot --headless --script res://tests/equilibrage.gd -- quatuor tactique mixte
godot --headless --script res://tests/equilibrage.gd
godot --headless --script res://tests/biomes.gd
godot --headless --script res://tests/modules.gd
godot --headless --script res://tests/effets_modules.gd

# Relevé détaillé d’un profil et essais isolés
godot --headless --script res://tests/support/releve.gd -- quatuor
godot --headless --script res://tests/support/floraison.gd
godot --headless --script res://tests/support/trios.gd
godot --headless --script res://tests/support/trios.gd -- 0 1 libre
godot --headless --script res://tests/support/mesures.gd
```

Le test de campagne écrit dans la console. Les relevés et essais isolés produisent des fichiers JSON dans `user://`, le dossier utilisateur de Godot. Ces commandes ne régénèrent pas automatiquement les rapports.

**Pour la prochaine passe**, commencer par rejouer les profils avec les valeurs actuelles avant de changer d’autres chiffres. En cas d’écart, retrouver la première vague qui diverge, les achats déjà accessibles et la réserve à cet instant. Si les soldes sont excessifs, comparer une baisse de revenus à une difficulté accrue sur les cartes concernées. Si une tour devient incontournable, vérifier les solutions concurrentes et leurs prérequis. Conserver les anciens résultats pour comparer à conditions égales.

Publier ensuite un bilan HTML par profil, planète, carte et vague. Séparer gains, part de la ville, dépenses en jeu, achats hors jeu, marge et solde. Montrer les modèles qui ont tiré, leurs modules, les cœurs restants, les premières défaites et les limites des essais. Dater les résultats et signaler toute retouche ultérieure encore non testée.
