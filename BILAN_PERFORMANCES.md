# LUMA · Bilan des performances

26 décembre 2026 · Validation T19 et revue indépendante des 20 tâches

**Suite de l’audit** · [Résultats T20 à T24](SUIVI_PERFORMANCES.md#t20-à-t24) sur la portée, le dessin des tours, la pause au clavier, les confirmations et la fenêtre minimisée. Les [résultats T25 à T28](SUIVI_PERFORMANCES.md#t25-à-t28) complètent le bilan pour les effets des tours de rang V. Les [mesures T29 à T32](SUIVI_PERFORMANCES.md#t29-à-t32) détaillent le regroupement des détonations, des badges et des auras, le calcul des trajectoires et le poids du paquet. Les [résultats T33 à T38](SUIVI_PERFORMANCES.md#t33-à-t38) couvrent les créatures, les soins, la glace, les modules et les tirs de quatre tours, avec 448 comparaisons visuelles.

## Mise à jour après T19 · Compression des tours et portraits

**361,45 Mio récupérés** sur le paquet de données. Le même projet, avec les ajouts locaux intervenus depuis T19, passe de 885 161 592 à 506 155 480 octets, soit **844,16 → 482,71 Mio** (−42,8 %). La compression sans perte remplace les imports bruts de T12 et T15. La préparation en arrière-plan, les vignettes et la qualité des textures sont conservées. Les 93 textures décodées, niveaux réduits inclus, et 18 captures de pose et de boutique correspondent octet par octet. La taille des textures importées baisse de 258,41 Mio pour les planches et de 103,03 Mio pour les portraits.

| Mesure en ms | Imports bruts | Compression sans perte |
|---|---:|---:|
| Première pose après préparation, mise à jour seule, p95 | 0,585 | 0,638 |
| Même pose avec le premier dessin, p95 | 10,60 | 11,23 |
| Première pose sans anticipation, mise à jour seule, p95 | 5,07 | 16,12 |
| Même pose avec le premier dessin, p95 | 21,70 | 34,72 |
| Portrait préparé, sélection et premier dessin, médiane | 35,19 | 35,43 |
| Portrait absent du cache, sélection et premier dessin, médiane | 39,99 | 67,25 |

Trois paires alternées par scénario sur M1 Pro en 1 920 × 1 080. Les neuf planches sont prêtes au bout de 34 dessins en médiane contre 10 avant compression, dans la fenêtre de préparation de 90 dessins forcés. Le p95 de cette fenêtre passe de 3,26 à 4,43 ms. Le p95 de pose correspond au plus lent des neuf modèles de chaque passage, puis à la médiane des trois passages. Une commande qui devance le chargement peut encore provoquer un à-coup. Voir le [protocole](build/audit-performance/compression/REPRODUCTION.md) et les [mesures de chargement](build/audit-performance/compression/mesures.txt).

**En combat.** Sur la carte 30 avec 60 tours de rang III, la médiane des p95 du temps par image à ×1 passe de **19,24 à 19,84 ms**. Les six paires indiquent une hausse comprise entre 1,3 et 4,8 %. À ×5, la médiane passe de **21,75 à 21,73 ms**. Les deux premiers essais à ×5 dépassaient +5 %, les quatre suivants se situent entre −3,9 et +0,2 %. Ces mesures portent sur 240 puis 300 images de la vague 15 en rendu forcé, fenêtre minimisée. D’autres instances Godot tournaient pendant quatre des six paires. Le léger surcoût observé à ×1 reste à surveiller. Sa cause et son effet sur la cadence en jeu prolongé restent incertains. Voir les [six paires](build/audit-performance/compression/mesures-six-paires.txt).

**Contrôles.** Les états de la simulation et les nombres d’appels de dessin concordent. Les [captures animées](build/audit-performance/compression/ecarts-pixels-finaux.txt) diffèrent sur 55 à 87 pixels sur 2 073 600 entre variantes, contre 54 à 89 entre répétitions d’une même variante. Les ajouts du bestiaire avaient invalidé l’index des aperçus de l’atlas sur les deux versions. La régénération a actualisé son empreinte et sa somme de contrôle en conservant les 48 009 600 octets d’images. Les [24 scénarios ciblés](build/audit-performance/compression/validation.txt) passent après reprise des contrôles de l’atlas. Le moteur macOS a relu les 30 niveaux, les aperçus, les planches, les icônes et les portraits du paquet de données Linux sur un profil temporaire.

## Bilan historique de T00 à T19

Les résultats ci-dessous décrivent la version testée avant ce changement de compression. Les tailles de paquet de cette série et le coût des imports bruts de T12 et T15 restent indiqués pour rendre la comparaison initiale reproductible.

Sur la carte 30 chargée, le **p95 à ×5 passe de 27,63 à 21,51 ms** à cadence de simulation identique. Le gain se retrouve en jeu avec la limite de 60 images/s. Le CPU passe de 89,9 à 68,9 % d’un cœur et la cadence de 53,3 à 58,2 images/s. Des images dépassent encore les 16,67 ms requises pour tenir 60 images/s. La préparation, les menus et l’Atelier demandent moins de calcul.

Le coût principal est **+485,12 Mio pour le PCK**. La RAM de fin de combat augmente aussi. La confirmation d’un voyage vers la carte 30 présente davantage d’à-coups, alors que la sélection et la première vue jouable accélèrent. Le contrôle automatique en présence d’une surcharge reste à éprouver au premier plan sur une longue durée. Les mesures ne permettent aucune conclusion sur la température de la machine.

Dans **Pause → Paramètres → Cadence d’affichage**, Automatique démarre à la fréquence de l’écran jusqu’à 120 images/s, ou à 60 si la fréquence est inconnue. Seul un combat visible et prolongé au premier plan peut déclencher une réduction de charge à 60. Une vague ultérieure permet de réessayer la fréquence haute. Fluidité et Économie d’énergie fixent respectivement un plafond de 120 et 60 et restent prioritaires jusqu’au retour volontaire à Automatique. Les menus actifs sont limités à 60, la pause inactive à 15. Un plafond externe inférieur reste prioritaire. VSync, définition, effets, pas de 1/60 s et vitesses de jeu sont conservés.

Les 12 sous-agents ont travaillé successivement, chacun avec un contexte neuf. Le dernier a mené la revue indépendante. Le coordinateur a corrigé la reprise et rappelé le sous-agent du lot 11 pour rejouer les séances longues et les diagnostics.

Les deux versions partent de la révision `18b3f4d13af3e517a964e3bab506541155d7f958` avec les 38 changements locaux initiaux. **T00** désigne la copie figée avant travaux. Les comparaisons de coût par image, les paires en fenêtre à 60 et les voyages datent du premier T19. La correction après revue porte uniquement sur la première trame après une pause inactive. Les séries concernées sont identifiées ci-dessous. Le suivi et la modification indépendante de `GUIDE_EQUILIBRAGE.md` sont exclus des coûts du jeu. Mesures locales sur Apple M1 Pro 32 Gio, macOS 26.2, Godot 4.7.2, GL Compatibility.

## Revue indépendante et correction

Le douzième sous-agent a vérifié les 4 297 empreintes de départ, relu les résultats bruts avant le bilan et recalculé les coûts par image. Ses trois paires à 60 tours de rang V reproduisent le gain au p95, de 38,40 à 24,45 ms. Les 61 comparaisons graphiques, les 32 400 pas de simulation, les 63 contrôles d’adaptation et les huit fermetures ou interruptions sont détaillés dans le [rapport indépendant](build/audit-performance/revue12/REVUE.md). Les quatre mêmes scénarios échouent parmi les 36 rejoués.

**Une régression de reprise a été corrigée.** La première commande réveillait le jeu, mais la simulation recevait encore environ 67 ms écoulées en pause. À ×5 sous plafond de 60 images/s, la revue a observé 20 pas sur la première image au lieu des 5 de T00. Le contrôleur mémorise désormais la pause inactive jusqu’au traitement de la trame suivante. La reprise directe consomme au plus une image au plafond de jeu, avec la même durée pour la simulation, les animations, les bandeaux et l’horloge de sauvegarde.

| Reprise directe à 60 images/s | T00 | Avant correction, médiane | Après correction, trois passages |
|---|---:|---:|---:|
| Clavier à ×1 | 1 pas | 4 pas | 1 / 1 / 1 pas |
| Souris à ×5 | 5 pas | 20 pas | 5 / 5 / 5 pas |
| Tactile à ×5 | 5 pas | 20 pas | 5 / 5 / 5 pas |

Les [24 reprises en fenêtre](build/audit-performance/corrections/reprises.csv) incluent trois paires alternées et deux passages supplémentaires à 42 et 120 images/s. La première commande est traitée dans tous les cas. À 42 et 120, les intervalles réinjectés avant application de la vitesse valent 23,81 et 8,33 ms. La fraction de pas reste dans la réserve. Le test [cadence](tests/cadence.gd) vérifie aussi que la trame suivante conserve toute sa durée.

Neuf essais supplémentaires à 42, 75 et 120 images/s vérifient la reprise immédiate, le clic 250 ms après un survol et la reprise après sélection d’Économie. Si le menu a déjà repris sa cadence active, la simulation reçoit l’intervalle de cette image. La transition garde son plafond de 60 et le jeu retrouve ensuite le plafond choisi, toujours sous la limite externe.

**Contrôles rejoués après correction.** Le nouveau test échoue sur les six couples de cadence et de vitesse avec le code précédent, puis passe avec la correction. La série couvre les 66 scénarios, dont les 49 du contrat, ainsi que le domaine isolé et les 32 400 pas détaillés plus bas. Sur trois pauses de 180 images, aucun dessin supplémentaire des effets. Les contrôles de cadence de la revue, huit lancements de persistance, deux départs interrompus, six essais audio et le contrôle de l’export sont conformes. Les [journaux de validation](build/audit-performance/corrections/validation.txt) distinguent les quatre échecs hérités.

La revue confirme les compromis de chargement des tours, de l’atlas et de la ville. Sur la carte 1, le p95 des 45 premières images **après** l’ouverture de l’atlas passe de 4,79 à 5,87 ms dans le lot T13. L’appel d’ouverture lui-même passe de 230 à 21 ms. Sur la carte 30, la hausse de 3,87 à 4,35 ms au repos disparaît sur la série prolongée de 720 images à chaud, de 3,96 à 3,90 ms. La première transition du port vide varie aussi selon l’ordre des essais T14. Les trois premières paires donnent 11,66 → 13,83 ms, les trois inversées 9,89 → 9,30 ms. Le gain de disponibilité de la ville se mesure sur les retours répétés.

## Coût à contenu et cadence de simulation identiques

Trois paires alternées, T00 puis livraison, ordre inversé sur la deuxième. Les valeurs sont les médianes de trois passages par version. La colonne CPU donne les millisecondes de temps processeur du jeu par image. Les autres durées couvrent la boucle complète en millisecondes. Le p95 est le délai sous lequel passent 95 % des images.

| Cas | T00 p50 / p95 / p99 | Livraison p50 / p95 / p99 | CPU avant → après | Appels Canvas avant → après |
|---|---:|---:|---:|---:|
| Préparation 1 | 4,37 / 5,76 / 6,69 | 1,61 / 1,92 / 2,39 | 3,48 → 1,01 | 317 → 108 |
| Vague 1 | 4,65 / 5,91 / 6,48 | 1,84 / 2,26 / 2,97 | 3,69 → 1,28 | 331 → 122 |
| Pause 1 | 2,90 / 4,00 / 5,10 | 2,42 / 4,18 / 4,43 | 1,92 → 1,26 | 350 → 141 |
| Ville complète | 20,01 / 23,26 / 24,27 | 13,26 / 15,49 / 16,67 | 13,41 → 8,83 | 1 713 → 890 |
| Recherche | 21,22 / 24,53 / 25,12 | 2,25 / 2,87 / 3,93 | 14,83 → 1,74 | 2 102 → 392 |
| Skins | 23,70 / 27,90 / 29,14 | 2,40 / 2,83 / 3,13 | 16,24 → 1,39 | 1 908 → 163 |
| Préparation 30 | 8,21 / 9,25 / 10,33 | 5,47 / 6,81 / 7,51 | 7,02 → 4,27 | 706 → 447 |
| Vague 15 à ×1 | 15,64 / 24,04 / 27,13 | 11,01 / 18,33 / 21,81 | 14,89 → 10,23 | 1 073 → 650 |
| Vague 15 à ×5 | 17,67 / 27,63 / 29,96 | 12,34 / 21,51 / 24,50 | 17,40 → 12,07 | 1 055 → 632 |
| Pause 30 | 10,08 / 11,87 / 12,74 | 5,86 / 7,53 / 8,13 | 8,34 → 4,36 | 1 435 → 1 012 |
| Atlas 30 | 11,58 / 13,17 / 13,75 | 2,48 / 2,99 / 3,32 | 9,23 → 1,84 | 1 717 → 397 |
| 60 tours de rang V | 36,19 / 42,29 / 44,14 | 21,82 / 26,92 / 29,74 | 36,47 → 20,76 | 2 694 → 1 345 |

Un pas de 1/60 s et un rendu forcé par cycle, 1 920 × 1 080, audio Dummy. Les deux passages de la vague 15 se suivent sur la carte 30 avec 60 tours de rang III. Ils couvrent des instants distincts. La pause 1 est le seul p95 en hausse sur ce tableau, avec +3,9 %, +5,4 % puis −8,9 % selon la paire. T00 inclut au rang V le coût des erreurs de triangulation.

Sur **les 30 cartes**, le p95 baisse en préparation et en première vague sur chacune. La médiane de leurs p95 passe de 6,02 à 2,87 ms puis de 7,08 à 3,67 ms. Le premier chargement et l’instanciation de la carte 1 passent de 4,01 à 2,96 s. L’entrée synchrone dans l’atlas passe de 236 à 20 ms sur la carte 1 et de 101 à 27 ms sur la 30. Sur le même état de vague, le p95 de l’écriture de profil reste voisin de 3,8 ms.

Le temps CPU cumulé du banc E02 passe de 49,90 à 26,65 s. Le **pic de RAM résidente** médian du banc passe de 1 596 à 1 416 Mio. La mesure en fin de vague ×5 augmente de 1 233 à 1 350 Mio et celle en fin d’atlas 30 de 1 213 à 1 364 Mio. Le compteur vidéo baisse de 891 à 810 Mio en préparation 1, de 959 à 831 Mio à ×5 et de 1 083 à 840 Mio dans l’atlas 30. Le système partage la mémoire graphique et la mémoire centrale. Additionner les compteurs surestimerait l’occupation.

## Jeu seul et avec l’Atelier

Fenêtre de 1 920 × 1 080 sur écran 120 Hz, VSync, CoreAudio, hors focus et son coupé en arrière-plan. Trois paires par configuration. La carte 30 a 60 tours de rang III. Les deux versions reçoivent une limite externe de 60. La livraison descend à 15 en pause inactive. Les images/s comptent les dessins Godot. Le CPU est en pourcentage d’un cœur.

| Situation | Images/s | p95 en ms | CPU du jeu | CPU de l’Atelier |
|---|---:|---:|---:|---:|
| Seul ×1 | 58,1 → 59,7 | 22,05 → 18,46 | 70,5 → 47,5 | — |
| Seul ×5 | 53,3 → 58,2 | 28,80 → 21,64 | 89,9 → 68,9 | — |
| Seul en pause | 60,0 → 15,0 | 17,67 → 67,59 | 52,5 → 11,1 | — |
| Atelier ouvert ×1 | 57,0 → 59,6 | 24,38 → 18,51 | 73,6 → 47,9 | 70,4 → 0,6 |
| Atelier ouvert ×5 | 50,0 → 58,0 | 32,81 → 21,59 | 91,1 → 69,5 | 70,7 → 0,6 |
| Atelier ouvert en pause | 60,0 → 15,0 | 17,49 → 68,10 | 55,5 → 11,1 | 66,5 → 0,8 |

Sur l’ensemble du parcours de 27 s, le CPU du jeu seul passe de 66,5 à 40,2 %. Avec l’Atelier, le jeu passe de 69,6 à 40,3 % et l’outil de 68,9 à 0,6 %. Le p95 global du jeu seul monte de 22,14 à 26,30 ms en incluant les dessins volontairement espacés de la pause. La transition vers la pause passe de 21,44 à 19,72 ms. Avec l’Atelier, le p95 de l’atlas monte de 17,38 à 18,23 ms, celui de sa transition baisse de 32,89 à 18,42 ms.

## Trois modes en fenêtre après correction

Les six séances ont été refaites après la correction de reprise. Deux séances de **15 minutes par mode**, sur secteur, dans la même fenêtre à 120 Hz, sans Atelier ni limite externe. Ordre Auto, Fluidité, Économie, Fluidité, Économie, Auto. Chaque séance reprend trois fois les mêmes 19 étapes avec 60 tours sur la carte 30, sauvegardes actives. Le tableau de combat donne les moyennes des deux séances par mode et le cumul des pics. La progression indique les secondes de jeu par seconde réelle.

| Mode et vitesse | Plafond demandé → appliqué | Images/s | p50 / p95 / p99 en ms | Hors budget | Pics > 33 / > 50 ms | Progression |
|---|---:|---:|---:|---:|---:|---:|
| Auto ×1 | 120 → 120 | 97,66 | 8,84 / 18,65 / 21,78 | 60,2 % | 5 / 2 | 1,000 |
| Auto ×5 | 120 → 120 | 80,75 | 9,73 / 24,24 / 27,34 | 77,4 % | 2 / 0 | 5,002 |
| Fluidité ×1 | 120 → 120 | 97,34 | 8,84 / 18,72 / 21,90 | 60,4 % | 4 / 2 | 1,000 |
| Fluidité ×5 | 120 → 120 | 80,58 | 9,79 / 24,10 / 27,16 | 77,8 % | 2 / 0 | 5,002 |
| Économie ×1 | 60 → 60 | 58,73 | 16,69 / 20,04 / 22,66 | 55,7 % | 4 / 4 | 1,000 |
| Économie ×5 | 60 → 60 | 54,63 | 16,80 / 25,39 / 27,94 | 63,0 % | 1 / 0 | 5,002 |

Le dépassement du budget compte même quelques microsecondes au-delà de 8,33 ms ou 16,67 ms selon le plafond. Les menus et transitions demandent 60 images/s. La pause demande 15 après stabilisation, sans progression. Les 18 notifications simulées de perte de focus déclenchent la pause. La poursuite en arrière-plan conserve ×1 et la coupure du son. Les fenêtres sont restées **hors focus** sur toute la mesure. L’adaptation automatique est donc suspendue, et aucune bascule de charge ne survient pendant ces six séances.

**Dix-huit reprises en combat à ×1.** Les 66,67 à 66,69 ms fournies par le moteur au réveil donnent une avance de 8,33 ms à 120 et 16,67 ms à 60, réserve comprise. L’horloge de sauvegarde concorde dans les 18 cas. Le premier dessin arrive entre 14,88 et 34,33 ms après la commande, avec une médiane de 28,29 ms. La deuxième trame reçoit son intervalle entier, de 30,18 à 53,04 ms, ce qui laisse des pointes à la reprise. La médiane des p95 sur les 18 séquences de deux secondes passe de 16,79 à 16,70 ms entre les deux séries T19. La vitesse sur ces segments courts se situe entre 1,0069 et 1,0102 seconde de jeu par seconde réelle selon la séance. La vérification image par image tient compte de la réserve de simulation et des limites du segment.

**Critère de charge.** Après deux secondes de stabilisation, le [contrôleur de cadence](scripts/presentation/display_cadence.gd) exige trois périodes consécutives de quatre secondes sous 80 % de la cible, avec un p95 supérieur à 1,5 fois le budget de trame dans chaque période. À 120 images/s, cela signifie moins de 96 images/s et un p95 supérieur à 12,5 ms. Pour retenter la fréquence haute, le jeu attend au moins 60 secondes de combat actif et une nouvelle vague. Un échec double le délai, jusqu’à 480 secondes.

**Adaptation avec focus simulé.** La relecture des intervalles des deux séances Auto situe la première réduction à 42,14 et 42,15 s. Deux essais graphiques distincts simulent uniquement les deux conditions de focus dans un contrôleur de test. Les dessins réels entraînent une baisse à 60 en 42,14 s dans les deux essais. Le premier confirme que le choix manuel Fluidité annule cette baisse. Économie puis le retour volontaire à Auto sont appliqués et enregistrés. Dans le second essai, après 69,81 s de combat actif à 60, le contrôleur réessaie 120 au début de la quatrième vague et valide la remontée en 14,01 s. Le test `cadence` couvre aussi une surcharge persistante, un essai interrompu manuellement et le délai doublé après échec.

| Mode | CPU du jeu, % d’un cœur | Énergie du processus, J | Pic RSS moyen, Mio | Pic vidéo moyen, Mio |
|---|---:|---:|---:|---:|
| Auto | 62,36 / 62,75 | 1 343 / 1 346 | 1 253 | 909 |
| Fluidité | 62,70 / 62,34 | 1 340 / 1 338 | 1 219 | 911 |
| Économie | 52,50 / 52,72 | 1 032 / 1 034 | 1 204 | 910 |

Les couples CPU et énergie donnent les deux séances dans leur ordre d’exécution. Le compteur logiciel macOS `ri_energy_nj` attribue au jeu **22,9 % d’énergie en moins en Économie** qu’en Fluidité, soit en moyenne 1 033 contre 1 339 J par séance. La charge CPU moyenne passe de 62,52 à 52,61 % d’un cœur. Le premier T19 donnait environ 20 % d’écart d’énergie. La charge externe a varié entre les séries. On ne peut pas attribuer cette variation au correctif. Sur la dernière série, la charge système médiane à une minute varie de 2,90 à 37,01 selon la séance et environ 17,3 Gio de mémoire d’échange sont utilisés. Deux passages par mode limitent la précision de la comparaison.

La pression thermique macOS est restée à 0, valeur nominale également possible en l’absence de renseignement. Aucun avertissement `pmset`. Température en degrés, énergie totale de la machine, temps et puissance GPU sur ces séances indisponibles. L’accès à `powermetrics` nécessitait des droits administrateur.

## Voyages depuis l’atlas

Six paires alternées sous plafond de 60 images/s. Le premier dessin de l’atlas inclut sa sélection. Le p95 porte sur 40 dessins de confirmation. Le p99 couvre ces dessins et les 35 qui suivent la validation. Toutes les valeurs sont en ms.

| Destination | Atlas et sélection | p95 confirmation | Premier dessin après validation | p99 complet |
|---|---:|---:|---:|---:|
| 6 | 539,3 → 62,7 | 22,42 → 22,62 | 41,36 → 26,27 | 41,36 → 27,02 |
| 7, même biome | 177,8 → 30,1 | 21,20 → 21,49 | 35,29 → 26,14 | 35,29 → 26,14 |
| 16 | 499,9 → 40,5 | 21,49 → 20,96 | 40,05 → 24,84 | 40,05 → 27,58 |
| 30 | 481,5 → 42,4 | 21,60 → 23,81 | 41,93 → 29,41 | 41,93 → 29,41 |

Les **24 premières arrivées** accélèrent. Le p95 de confirmation augmente de plus de 5 % dans deux des six paires de la carte 6 et quatre des six paires de la carte 30. Sur la 30, le p95 complet passe de 21,88 à 24,00 ms, avec une hausse supérieure à 5 % sur 5 paires. Sur les trois plus grands intervalles de confirmation de chaque passage, 17 sur 18 précèdent le repère de scène chargée. Les 25 derniers dessins de confirmation retrouvent un p95 de 19,70 ms contre 21,58 à T00. Le CPU entre demande de voyage et fin des 75 dessins augmente de 0,40 à 0,48 s sur la 30. L’ouverture et la sélection précèdent cette mesure.

Trois essais par variante sur la livraison isolent ce coût. Sur la carte 30, désactiver la préparation audio ramène le p95 de confirmation de 22,17 à 19,81 ms et repousse la première vue de 27,28 à 38,12 ms. Désactiver aussi la préparation de la scène donne 22,42 et 170,56 ms. Sur la carte 6, la livraison améliore les deux mesures face au témoin sans préparation audio. La baisse du délai d’arrivée et des plus fortes pointes justifie de conserver T13 et T18. Les chiffres de confirmation dépendent de la carte et de l’ordre des essais.

## Fidélité, progression et livraison

- **62 scénarios réussis sur 66**, dont 15 des 16 demandés par T19. Les listes d’erreurs triées sont identiques à T00 dans les quatre échecs, `portail` (76), `biomes` (53), `terrains` (14) et `escales` (44). Les parcours `atlas`, `partie`, `ciblage`, `zoom` et `pression` passent après correction des mises en situation. Le domaine isolé passe. Les rapports de cartographie sont identiques sur 30 cartes, 80 voies et 1 204 socles, sans conflit.
- **32 400 pas et 12 états initiaux** reproduisent les empreintes antérieures à T10, en continu et avec reprise. Dans le banc du domaine, p95 de 7,15 à 4,46 ms à ×5 avec 60 tours de rang III. À temps simulé égal, le test des six couples mode/vitesse retrouve les mêmes événements et résultats. Le décalage d’effets transitoires après reprise au rang V existe aussi sur T00.
- **Images.** Cinq captures HUD identiques. À 1 920, 2 560 et 5 120 pixels de large, 15 comparaisons de jeu, pause, atlas et retour, écart maximal 30/255. Sur 10 comparaisons entre modes aux mêmes instants, 459 pixels différents sur 20,74 millions, maximum 21/255. Sur les 21 vues de tours et d’étoiles, deux pixels dépassent 32/255. Les deux sondes de rang V passent de 120 et 95 erreurs de triangulation à zéro. Aucun effet manquant observé.
- **Ville et transitions.** Les états de la simulation concordent sur les 35 captures du parcours. Les 37 933 pixels qui dépassent 32/255 se concentrent dans la ville et ses transitions. Le témoin qui maintient l’animation sous les menus opaques ramène cet écart de 23 308 pixels à zéro au retour sur la carte. La phase de certaines animations à l’ouverture diffère encore, sans cause établie. À phase fixée, les 21 cadrages et sélections concordent, avec 2 046 écarts d’un niveau sur 47,69 millions de pixels.
- **Persistance.** Seize démarrages couvrent les deux préférences manuelles avec et sans histoire, erreurs du fichier temporaire, nouvelle partie et relance. Les deux parcours du menu rétablissent le réglage externe d’origine, libre ou limité à 75 images/s. Deux fermetures pendant la préparation de la carte 17 et six interruptions ou confirmations audio réussissent. Une fermeture immédiate après réactivation de la musique signale encore des références Ogg dans deux essais sur trois sur T00 et un sur trois à la livraison. Le contrôle avec attente les libère dans les deux versions.
- **Distribution.** Le PCK du preset Linux passe de 375 098 728 à 883 779 180 octets, soit **+508 680 452 octets (+135,6 %)**. Le PCK corrigé ajoute 432 octets au premier export T19. Le dépôt hors bilans, preuves et modification indépendante du guide augmente de 123,92 Mio. Les deux paquets s’ouvrent avec le moteur macOS dans un dossier vide et un profil neuf. Contrôle de 30 scènes et aperçus, 63 planches, 63 icônes de boutique, 30 vignettes de pilotes, 1 278 entrées de ville, effets et exclusions des tests et de l’Atelier. Les quatre voyages fonctionnent dans les deux paquets. Une réimportation sans cache de projet passe les sept tests de ressources. L’exécution native sous Linux et le démarrage sans cache du système restent à vérifier.

## Décisions par tâche

**18 tâches retenues**, référence et validation comprises. Deux pistes sont rejetées, l’écriture asynchrone des sauvegardes et le passage à Metal par défaut. Les chiffres de cette section isolent **l’effet propre à chaque lot**. Les colonnes avant et après du bilan global comparent directement T00 à la livraison. Le [suivi détaillé](SUIVI_PERFORMANCES.md) conserve les 20 fiches, les scénarios, les compromis et les commandes.

| Tâche | Décision | Motif et limites |
|---|---|---|
| T00 | Retenu | Référence locale figée, 4 297 fichiers vérifiés et profils de test séparés. Les mesures historiques de l’audit précèdent des changements locaux. |
| T01 | Retenu | Trois modes persistants, pause à 15 au repos, menus à 60. Reprise corrigée après revue. CPU en préparation réduit de 28,1 % à 120 Hz et de 15,5 % à 144 Hz en Économie, sous la cible de 25 % sur ce dernier écran. |
| T02 | Retenu | Au repos sans plafond externe, l’Atelier passe de 32,94 à 0,98 % d’un cœur. Réveil et sept captures stabilisées conformes. Deux enregistrements dans la même seconde peuvent échapper à la détection. |
| T03 | Retenu | Le masquage des couches recouvertes ramène Recherche, Skins et l’atlas 30 de 2 102, 1 909 et 1 717 appels à 392, 164 et 397. L’ambiance de la ville s’arrête sous les panneaux opaques et reprend à une phase différente. |
| T04 | Retenu | Le correctif des étoiles supprime 120 puis 95 erreurs de triangulation dans les deux sondes. Le gain est fonctionnel. Le p95 du premier stress a augmenté, puis l’écart a été limité à 4,4 % en essai isolé. |
| T05 | Retenu | Sur la carte 29, les appels des particules des quatre portails passent de 332 à 4, ceux de Brise de 96 à 1. Le p95 de préparation descend de 8,46 à 4,02 ms. |
| T06 | Retenu | Surcoût des auras de rang V réduit de 1 207 à 281 appels. P95 à 60 tours de 36,66 à 29,16 ms après correction T04, avec 21 Mio vidéo de plus. |
| T07 | Retenu | En pause stable, aucun nouveau dessin des effets sur 180 images. Vue médiane de 884 à 144 µs. Copie GPU écartée pour son surcoût à grande définition. |
| T08 | Retenu | Ville complète de 1 492 à 890 appels et de 18,11 à 13,09 ms en médiane. Première transition du port vide parfois plus lente. |
| T09 | Retenu | La sélection ajoute 50 appels au lieu de 346 et son p95 passe de 16,81 à 13,43 ms. Les commandes et les jauges restent testées. |
| T10 | Retenu | À 60 tours de rang III et ×5, le p95 du domaine tombe de 7,09 à 4,45 ms. Les traces restent identiques, y compris les reprises. |
| T11 | Retenu | La vue gagne 15,3 % au p95 au rang V et 16,7 % à ×5. L’objectif de 20 % reste hors d’atteinte dans ce lot isolé. |
| T12 | Retenu | Après préparation, p95 de première mise à jour de 15,80 à 0,58 ms et de 25,27 à 10,55 ms avec dessin. Le p95 des 90 trames de préparation augmente de 2,81 à 3,61 ms. Pose immédiate avec dessin de 32,92 à 26,86 ms. Environ 258 Mio supplémentaires dans le paquet. |
| T13 | Retenu | Sur les cartes 1 et 30, ouverture synchrone de l’atlas de 230 et 97 à 21 et 18 ms. Rétention vidéo de 182 et 123 à 8,5 et 6,9 Mio. Les aperçus ajoutent 45,8 Mio. Le p95 de certaines confirmations augmente. |
| T14 | Retenu | Les ressources précalculées réduisent le cumul des chantiers de 2 024 à 429 ms, avec 21 cadrages identiques. Sur dix retours, la ville est prête en 242 ms contre 340. Le pack ajoute 43,5 Mio. La variante préparant toutes les tuiles est écartée. |
| T15 | Retenu | Le compteur vidéo en préparation baisse de 153,51 Mio. Le premier dessin passe de 5,61 à 4,17 s. Les vignettes et imports ajoutent 136 Mio au paquet. |
| T16 | Rejeté | Écriture synchrone conservée. Le témoin sans écriture ne réduit pas le p95 réel, de 22,90 à 22,96 ms. Les sauvegardes peuvent encore causer des pointes. |
| T17 | Rejeté | GL Compatibility conservé. Sur l’export macOS de test à 144 Hz avec VSync, Metal abaisse la cadence en préparation de 60 à 48 images/s et porte le premier lancement de 3,43 à 24,20 s. |
| T18 | Retenu | Prélecture de la musique et de la fanfare de destination. Les 18 arrivées accélèrent. Le p95 de confirmation sur la carte 6 passe de 19,00 à 21,52 ms dans ce lot isolé. |
| T19 | Retenu | Validation après correction de T01 et rejeu des six séances. Temps par image et CPU en baisse en combat. Les 18 reprises respectent le pas et l’horloge de sauvegarde. Quatre échecs hérités et premier plan prolongé non vérifié. |

## Vérifier les résultats

Les preuves sous `build` sont conservées dans l’espace de travail local. Elles occupent environ 3,6 Gio et sont exclues de l’export. Chaque protocole décrit les profils isolés et les conditions du test.

- Le [suivi des lots](SUIVI_PERFORMANCES.md) conserve les 20 fiches et les essais écartés. Les différences de sources par lot se trouvent dans `build/coord-perf/NN/delta.diff`.
- Le [premier T19](build/audit-performance/lot11/REPRODUCTION.md) documente les comparaisons avec T00. Voir [les vérifications](build/audit-performance/lot11/validation.txt), [les paires en fenêtre](build/audit-performance/lot11/fenetres-paires.csv) et [les voyages](build/audit-performance/lot11/visites-synthese.csv).
- La [revue indépendante](build/audit-performance/revue12/REVUE.md) décrit le défaut de reprise avant correction. Le [rejeu ciblé](build/audit-performance/corrections/REPRODUCTION.md) couvre les 66 scénarios, les 33 essais de reprise, les traces et le paquet corrigé.
- Le [rejeu des séances longues](build/audit-performance/validation-finale/REPRODUCTION.md) détaille les [mesures par mode](build/audit-performance/validation-finale/TABLEAUX.md) et les [36 trames contrôlées](build/audit-performance/validation-finale/reprises.csv). Le [recalcul indépendant du coordinateur](build/audit-performance/corrections/endurance.txt) repart des intervalles et des compteurs bruts.

Les deux commandes suivantes relisent les preuves locales sans lancer le jeu. La première vérifie aussi les empreintes des fichiers et nécessite donc la copie exacte de la livraison T19 avant les modifications suivantes.

```sh
python3 -B build/audit-performance/corrections/verifier.py
python3 -B build/audit-performance/corrections/endurance.py
```
