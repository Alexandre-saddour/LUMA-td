# LUMA · Vérification indépendante des optimisations

26 décembre 2026 · Revue de la livraison T00–T19 · [Audit](AUDIT_PERFORMANCES.md) · [Bilan initial](BILAN_PERFORMANCES.md)

**Conserver les optimisations.** Les trois paires rejouées sur la carte 30 confirment un gain de fluidité et de CPU en combat. Aucun nouvel échec fonctionnel identifié sur la livraison. Deux dépenses évitables restent reproductibles dans les menus. Le comportement thermique du Mac et l’adaptation automatique en combat prolongé au premier plan restent à mesurer.

## 1. Pause inactive après une sélection clavier · T01

**Reproduction.** Ouvrir la pause avec P, appuyer une fois sur Tab pour sélectionner Paramètres, puis ne plus interagir. Le bouton `settings` reste sélectionné. Le jeu reste à 60 images/s au-delà des 1,25 s prévues pour passer à 15. La simulation reste bien arrêtée.

| Mesure en fenêtre au premier plan | Sans sélection | Après Tab |
|---|---:|---:|
| Images/s | 15,0 | 60,0 |
| CPU du jeu, en % d’un cœur | 5,7 | 17,7 |
| Redessins du nœud `Menus` en 3 s | 0 | 0 |

Trois paires alternées sur la carte 30. Attente de 1,9 s avant chaque mesure de 3 s. Aucune transition, aucun bandeau ni défilement actif. La consommation de temps CPU triple pour une sélection fixe.

**Cause.** La [navigation clavier](scripts/presentation/hud/menu_controls.gd#L51) stocke le bouton choisi dans `hud.hover`. Le [contrôleur de cadence](scripts/presentation/display_cadence.gd#L121) repousse alors `_awake_until` à chaque image tant que la valeur est renseignée.

**Correction proposée.** Distinguer une sélection persistante d’un survol actif ou d’une animation. Conserver la sélection et le [réveil sur entrée](scripts/niveau.gd#L536). Ajouter un test dans [cadence.gd](tests/cadence.gd) couvrant Tab, flèches, attente, Entrée puis retour. Exiger 15 au repos, 60 dès l’interaction, aucun premier appui perdu et aucun rattrapage de la simulation à ×1 ou ×5. Préserver les animations en cours et les limites externes.

## 2. Scènes entièrement recouvertes pendant les confirmations · T03

**Reproduction.** Depuis la ville de la carte 1, ouvrir Skins et demander l’achat de `luciole_A`, directement puis depuis l’aperçu. Autre cas, ouvrir l’atlas sur la carte 30 chargée et demander le voyage vers une carte déjà visitée. Attendre la fin de la transition et du chargement. La boutique ou l’atlas couvre alors le jeu, qui continue de dessiner les couches inférieures.

| Confirmation à 1 920 × 1 080 | Appels de dessin Canvas, actuel → masqué | p95 du rendu isolé en ms, actuel → masqué |
|---|---:|---:|
| Achat direct | 1 091 → 197 | 9,19 → 2,30 |
| Achat depuis l’aperçu | 975 → 98 | 8,79 → 2,04 |
| Atlas depuis 30 vers 1 | 1 216 → 439 | 12,12 → 8,44 |
| Atlas depuis 1 vers 30 | 409 → 397 | 7,84 → 7,42 |

**Méthode.** Scène figée, trois paires alternées par cas dans un `SubViewport`. Cinq dessins de stabilisation puis 60 dessins forcés par bloc. Seule la visibilité des plans inférieurs change, via `_occulter` pour l’achat ou `visible` sur le niveau pour l’atlas. Médiane des p95. Comparaison des octets de l’image avant et après chaque bloc. Images identiques dans les quatre cas. Même résultat lors des contrôles complémentaires à 1 920 × 1 200 et 3 840 × 1 080, bords inclus. Les temps isolent le coût du rendu. Ils ne mesurent ni la fréquence en jeu ni les pointes pendant le chargement du voyage.

**Cause.** [HUD.refresh](scripts/presentation/hud/hud.gd#L248) conserve la boutique sous `purchase` et l’atlas sous `switch` quand [le menu parent](scripts/presentation/menu_navigation.gd#L16) est l’atlas. [HUD.covers_battle](scripts/presentation/hud/hud.gd#L169) ne traite que `skins` et `atlas` pour ces deux vues. [Niveau.actualiser](scripts/niveau.gd#L572) réaffiche donc le combat et, pour l’achat, la ville.

**Correction proposée.** Étendre le masquage à `purchase` avec boutique visible et opaque, puis à `switch` uniquement si `MenuNavigation.backdrop(_session.flow) == "atlas"` et si l’atlas recouvre toute la vue. Conserver les protections des dialogues, transitions, fonds transparents et autres parents de `switch`. Contrôler achat, annulation, retour, voyage, inversion de transition, zoom et sélection. Comparer les images en mouvement aux bords de l’écran et garder une pause transparente comme témoin. Rejouer `tests/verifier.sh transitions ville zoom_ville boutique galerie skins_ville atlas ecrans_larges pause`.

## 3. Mesures indépendantes en jeu

Apple M1 Pro, macOS, Godot 4.7.2, GL Compatibility, fenêtre 1 920 × 1 080, écran 120 Hz, VSync, audio Dummy, profils isolés. Carte 30, vague 15, 60 tours de rang III, graine 417. Même plafond externe de 60 images/s. Trois paires dans l’ordre AB, BA, AB. Médiane des trois mesures par version. Le p95 est le temps sous lequel se situent 95 % des intervalles entre dessins.

| Séquence | Images/s avant → après | p95 en ms avant → après | CPU en % d’un cœur avant → après | Énergie du processus en J avant → après |
|---|---:|---:|---:|---:|
| Combat ×1, 6 s | 57,69 → 59,48 | 22,79 → 17,73 | 73,0 → 49,2 | 10,90 → 7,28 |
| Combat ×5, 6 s | 52,26 → 57,77 | 30,88 → 22,65 | 90,8 → 71,1 | 14,63 → 11,39 |
| Pause au repos, 2,5 s | 60,01 → 15,00 | 17,16 → 67,00 | 55,6 → 7,2 | 3,48 → 0,45 |

À ×5, le p95 baisse de **26,6 %** et le CPU de **21,7 %**. Les trois paires vont dans le même sens. La simulation avance à ×4,96 puis ×4,98. Les images les plus lentes dépassent encore les 16,67 ms nécessaires pour tenir 60 images/s. En pause, l’intervalle augmente volontairement pour économiser les ressources. Ces essais courts ont connu des changements de premier plan et d’autres traitements sur le Mac. Les écarts précis varieront avec la charge.

**Auto et réglages.** Le jeu détecte les 120 Hz. Le passage manuel Fluidité → Économie → Auto applique les plafonds 120 → 60 → 120 et enregistre chaque choix dans le profil temporaire. Les tests de cadence et les cas simulés de changement d’écran et de charge passent. Sur 46 s de combat, la fenêtre a perdu le premier plan avant la vague. Auto a correctement ignoré les 3 795 intervalles. Leur injection directe dans `_observe` déclenche une réduction après 14,01 s. **La boucle complète reste à vérifier au premier plan.** Rejouer sans plafond externe sur un écran supérieur à 60 Hz. Journaliser le focus natif, le plafond et les temps de trame pendant une surcharge soutenue, puis pendant au moins 60 s de jeu actif et la vague suivante. Vérifier la remontée, l’interruption par choix manuel et sa persistance au redémarrage.

**Chauffe.** Les six journaux de 15 minutes déjà disponibles couvrent deux séances par mode hors premier plan. Leur recalcul donne 1 339 J en Fluidité et 1 033 J en Économie, soit 22,9 % d’énergie en moins attribuée au processus. Cette comparaison porte sur deux réglages de la livraison. La température du Mac et la consommation totale de la machine restent inconnues.

## 4. Contrôles de non-régression

- **Tests.** Import et `tests/isolation.sh` réussis. 62 succès sur 66 scénarios rejoués séparément. Échecs de `portail` (76 erreurs), `biomes` (53), `terrains` (14) et `escales` (44). Les 187 messages triés sont identiques octet pour octet à ceux des quatre scénarios rejoués sur T00.
- **Simulation et cartes.** 32 400 pas et 12 états initiaux conformes aux traces d’avant T10, en continu et avec reprise. Le décalage d’effets transitoires entre partie continue et reprise au rang V existe déjà dans la référence. États finaux égaux. Rapport cartographique identique à T00 sur 30 cartes, 80 voies et 1 204 socles. Aucun conflit.
- **Effets et rendu.** 21 nouvelles captures en 1 920 × 1 080 comparées à T00, carte 30, rang V, effets d’attaque, étoiles, zoom et pause. Sur 43 545 600 pixels, 90 249 diffèrent, dont 1 924 de plus de 8 niveaux et 3 de plus de 32 sur un canal. Maximum 35/255. Aucun signe de dégradation importante sur cet échantillon. Aucune erreur de triangulation relevée. En pause, aucun nouveau dessin d’effet sur les 180 images de contrôle.
- **Archives recalculées.** Pour les 30 cartes, le p95 baisse en préparation et en première vague. Les médianes par carte passent respectivement de 6,02 à 2,87 ms et de 7,08 à 3,67 ms sur le banc de rendu. Ces mesures excluent l’attente de la cadence écran.
- **Compromis déjà signalés dans le bilan.** PCK Linux plus gros de 485,12 Mio. Mémoire résidente de fin de combat ×5 de 1 233 à 1 350 Mio. Pour un voyage vers la carte 30, l’ouverture et la sélection accélèrent de 481,5 à 42,4 ms tandis que le p95 de la confirmation passe de 21,60 à 23,81 ms. Mesurer cette dernière étape séparément après toute modification du préchargement.

## 5. Périmètre et preuves

A correspond à la copie T00 avant travaux, révision `18b3f4d13af3e517a964e3bab506541155d7f958` avec les 38 changements locaux initiaux. Les 4 297 empreintes ont été contrôlées. B correspond à la livraison corrigée après revue. Ses 4 369 fichiers concordent avec `build/coord-perf/final/manifest.json` après les essais. Les 20 décisions T00–T19 ont été retrouvées, dont l’abandon de la sauvegarde asynchrone et du passage à Metal.

**Intégration séparée.** Des changements de contenu et de combat sont intervenus pendant la revue. La première série de mesures a été écartée et les comparaisons reprises sur copies figées. Sur l’instantané du 26 décembre à 18 h 13 min 25 s, l’isolation et les huit scénarios `cadence pause reprise checkpoint ciblage transitions galerie atlas` passent. Les quatre échecs historiques conservent les mêmes messages. Les deux cas de rendu caché restent reproductibles. Des fichiers ont encore changé depuis cette capture. Les résultats complets portent sur la livraison optimisée.

**Preuves locales hors Git.** Dans `build/verification-performance.nt16Mb/`, consulter `constats.txt`, `serie-isolee/rejeu.csv`, `serie-isolee/relecture.log`, `occultation.log`, `serie-isolee/achat.log`, `serie-isolee/large-*.log`, `tests.txt`, `temoin.txt`, `traces.txt`, `pixels-A.csv` et `integration-*.txt`. Le dossier `build/audit-performance/` contient les références et les journaux antérieurs. Aucun correctif appliqué au jeu pendant cette vérification.

## 6. Trois pistes supplémentaires testées sur copie

Le 26 décembre à 18 h 41, j’ai figé le projet courant pour tester trois prototypes séparément sur le M1 Pro. Aucun n’est intégré au jeu. Les résultats décrivent trois situations différentes et leurs gains ne s’additionnent pas. Les mesures portent sur la carte 30, vague 15, avec 60 tours, sauf indication contraire.

### A. Réutiliser la portée des tours · priorité en combat à ×5

[Combat._activate](scripts/domain/combat.gd#L351) lit [TowerState.radius](scripts/domain/tower_state.gd#L128) à chaque pas avec des ennemis. Ce calcul repasse par les bonus de ville et de collection. À ×5, 60 tours représentent jusqu’à 18 000 lectures par seconde de temps réel.

Le prototype mémorise la portée au lancement et à la reprise. Il garde le calcul dynamique pour `FIRE_RING` et la portée infinie pour `SKY_EYE`. Sur trois passages par rang, 720 appels de cinq pas, sans rendu, le **temps CPU de la simulation** baisse de **11,8 % au rang III** et de **9,5 % au rang V**. Le p95 par appel passe de 5,04 à 4,88 ms et de 3,10 à 2,77 ms respectivement. Les 32 400 pas et 12 états initiaux concordent sur 15, 30 et 60 tours des deux rangs, en continu et avec reprise. Les comparaisons couvrent cibles, événements ordonnés et sauvegardes.

**À réaliser.** Mémoriser la composante stable par tour. L’invalider aussi après construction, réparation, amélioration en pleine vague, modification des bonus de ville, de la collection ou des [constellations](scripts/domain/simulation.gd#L106). Ne pas sérialiser la valeur dérivée. Conserver les calculs aux limites, l’ordre des cibles et les sorties de zone. Ajouter des tests de mutation en pleine vague aux traces ci-dessus. Rejouer `ciblage constellations modules_combat synergies reprise checkpoint` et mesurer ensuite le gain en fenêtre. Les comparaisons simplifiées des chaînes de caractères testées séparément n’ont pas apporté de gain fiable.

### B. Éviter les recalculs entre deux pas de simulation · à tester à haute fréquence

La [simulation](scripts/application/game_session.gd#L289) avance par pas de 1/60 s. Dans les six séances T19, hors premier plan, environ 40 % des intervalles à ×1 en Auto et Fluidité ne contiennent aucun pas, contre 0,3 % en Économie. À ×5, cette proportion tombe sous 0,1 % dans les trois modes. Seuls les intervalles en vague sans transition, sans menu et avec un seul dessin sont comptés.

Le prototype réutilise les commandes de dessin des [acteurs](scripts/presentation/map/map_view.gd#L266) et [effets](scripts/presentation/map/effets.gd#L247) inchangés. Les projectiles et certaines attaques disposaient déjà de protections. Sur un banc imposant 1/120 s par appel, 72 des 144 passages par série ne font pas avancer le combat. Le temps CPU par image baisse de 9,9 % au rang III et de 28,3 % au rang V. Le nombre d’appels de dessin reste identique image par image. Sur 20 comparaisons, 2 354 pixels diffèrent sur 41,47 millions, contre 2 313 entre rendus témoins successifs. Aucun écart supérieur à 32/255 entre les variantes.

**Réserve.** Le p95 du temps total par image au rang III se dégrade de 12,94 à 13,98 ms dans cette série. Au rang V, il passe de 23,33 à 21,54 ms. Ces mesures à pas imposé ne prouvent aucun gain en FPS réels. Tester séparément tours, créatures et effets en fenêtre native à 60 et 120 Hz. Conserver les animations de montage, caméra, portails et interface. Invalider au changement de cible, de sélection, de modèle, d’état ou d’effet, même si l’horloge ne bouge pas. Écarter toute variante qui dégrade la régularité des images en jeu.

### C. Réduire les mises à jour quand la fenêtre est minimisée · priorité si le jeu continue en arrière-plan

Avec `run_in_background` activé et le mode Auto sur écran 120 Hz, la [boucle du niveau](scripts/niveau.gd#L578) peut encore tourner 120 fois par seconde alors que la fenêtre minimisée ne dessine rien. J’ai temporairement imposé un plafond de 30 dans une instance de test. Chaque cas comporte trois paires alternées de 3,6 s par variante. La fenêtre était minimisée, sans focus et sans possibilité de dessin sur tous les cycles.

| Vitesse | CPU en % d’un cœur, 120 → 30 | Baisse relative | Vitesse simulée médiane |
|---|---:|---:|---:|
| ×1 | 31,5 → 12,1 | 61,6 % | 0,998 → 1,005 |
| ×5 | 63,3 → 27,8 | 56,1 % | 5,00 → 5,00 |

**À réaliser.** Tester le plafond temporaire de 30 dans [DisplayCadence.frame](scripts/presentation/display_cadence.gd#L103) uniquement si la fenêtre est minimisée et que le joueur a autorisé la progression en arrière-plan. Respecter tout plafond inférieur et préserver le mode enregistré. Une fenêtre visible sur un autre écran doit garder sa cadence même sans focus. Garder les pas de simulation à 1/60 s. Rétablir la cadence dès la restauration. Le test a retrouvé 120 en retirant la limite. Valider encore la restauration réelle, la première commande, le son, les sauvegardes périodiques et la fin de vague sur des séances longues. Aucun enregistrement périodique n’est tombé dans les intervalles chronométrés.

**Traces locales.** Dans `build/pistes-performance.KpPYJp/`, consulter `dom1.log`, `constats.txt`, `controle.txt`, `fx4.txt`, `images.txt` et `fond1.txt`. Dans `fx4.log`, `TERMINE 20` compte les 20 écarts à l’égalité stricte des pixels. Les 20 comparaisons témoins varient elles aussi. Les mesures graphiques viennent du banc Godot à pas imposé, les mesures en arrière-plan de la boucle native. Les essais utilisent des profils temporaires et l’audio Dummy en mode graphique. La copie de travail et les captures temporaires ont été supprimées après analyse.
