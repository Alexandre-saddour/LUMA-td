# LUMA · Audit de performances pour l’agent d’implémentation

```json
{"schema":"luma-perf/1","date":"2026-12-26","revision":"18b3f4d13af3e517a964e3bab506541155d7f958","etat":"audit_seul","correctifs_appliques":[],"objectif":"Réduire le travail par seconde et les à-coups à qualité visuelle constante. Adapter la cadence à l’écran puis aux performances en combat. Respecter le mode manuel du joueur.","arbitrage":"Accepter davantage de données installées pour réduire les coûts en jeu. Mesurer séparément disque, mémoire et temps de trame.","plateforme":{"os":"macOS 26.2 arm64","soc":"Apple M1 Pro","ram_gio":32,"godot":"4.7.2.stable.official.ed1daf0bf","rendu":"gl_compatibility, OpenGL 4.1 Metal - 90.5","lancement":"projet local via godot","export_macos_teste":false},"temperature_mesuree":false,"puissance_mesuree":false,"politique_cadence":"T01.reglage"}
```

**Avancement au 27 décembre 2026.** Le bloc ci-dessus décrit la référence initiale. Voir le [bilan T00 à T19](BILAN_PERFORMANCES.md) puis les [mesures et décisions T20 à T24](SUIVI_PERFORMANCES.md#t20-à-t24) pour les cinq [pistes complémentaires](OPTIMISATIONS_COMPLEMENTAIRES.md). Les [mesures T25 à T28](SUIVI_PERFORMANCES.md#t25-à-t28) couvrent les badges, les auras, Blizzard et Cercle de feu. Les [mesures T29 à T32](SUIVI_PERFORMANCES.md#t29-à-t32) détaillent le regroupement des détonations, des badges et des auras, le calcul des trajectoires et le poids du paquet. Les [résultats T33 à T38](SUIVI_PERFORMANCES.md#t33-à-t38) couvrent les créatures, les soins, la glace, les modules et les tirs de quatre tours, avec 448 comparaisons visuelles.

## Contrat d’exécution

Les mesures de référence précèdent des modifications concurrentes du profil, de l’histoire, du HUD, de la boutique et de la ville. Relever les écarts locaux et refaire les cas concernés sur la révision à modifier. Préserver le travail en cours.

- Lire `AGENTS.md`, `ARCHITECTURE.md`, la politique T01 et le JSONL ci-dessous. Racine des chemins = racine Git. Les cibles sont des chemins suivis éventuellement de `#symbole`. Les ID E renvoient aux preuves. Extraire les sondes seulement au moment des mesures. Pour charger uniquement le plan, utiliser `sed '/^## Preuves/,$d' AUDIT_PERFORMANCES.md`.
- Traiter les tâches par ordre de ligne en respectant `apres`. P0 = mesures et premiers correctifs à fort levier, P1 = coûts soutenus, P2 = latence et mémoire, P3 = expériences conditionnelles. Les objectifs chiffrés de `acceptation` sont des cibles proposées sur la même machine. Une suppression temporaire de dessins mesure le coût maximal évitable, elle ne valide aucun remplacement visuel.
- Exécuter un changement à la fois. Noter avant/après, révision, moteur, backend, taille réelle, Hz, focus, images produites, état du jeu et bruit de fond. Quantifier médiane/p95/p99, CPU processus, appels Canvas, mémoire vidéo, RAM résidente et delta des fichiers livrés. Vérifier le gain sur au moins trois paires alternées, examiner toute régression p95 reproductible > 5 % et annuler l’optimisation en cause si le compromis n’est pas favorable. Archiver les pics isolés et leurs événements.
- Conserver le pas du domaine, la progression, les entrées, la vitesse ×1 à ×5, le son, les animations, le zoom et la lisibilité. Respecter `GameSession.skip_story` dans les deux états et `GameSession.services_unlocked` pour Ville et Skins, défaite comprise. Vérifier changement de carte, chargement, nouvelle partie et première victoire. Ne jamais utiliser un profil utilisateur comme banc.
- Préserver courbes, poignées, ordre et identifiants des socles/portails, projection, transformations, vagues et équilibre. Pour toute intervention ou évaluation artistique d’une carte, appliquer `.agents/skills/luma-map-art/SKILL.md`, ses références et les contrôles de `AGENTS.md`. Cet audit est technique.
- Les tests indiqués dans `tests` sont les noms à passer à `tests/verifier.sh` après import. E12 documente deux tests déjà en échec. Conserver leurs journaux initiaux, comparer le détail, isoler les régressions et séparer les corrections fonctionnelles. Ne pas assouplir les assertions pour valider un gain.
- Rendre par tâche un enregistrement `{id,decision,revision,protocole,avant,apres,delta_disque_octets,delta_memoire_mio,tests,ecarts,risques}`. Décisions possibles `retenu`, `rejeté`, `différé`. Les pistes conditionnelles demandent une preuve de coût avant refonte. Les mesures d’énergie en session longue restent à faire.

## T01 · Cadence d’affichage et choix du joueur

**Décision validée.** Proposer dans **Pause → Paramètres → Cadence d’affichage** les trois modes ci-dessous. Le mode `Automatique` est sélectionné au premier lancement. Les modes manuels restent prioritaires jusqu’au retour volontaire à `Automatique`. Les valeurs sont des plafonds de rendu. La simulation reste à `GameSession.STEP = 1/60 s` et conserve les vitesses ×1 à ×5.

| Mode | Préparation et combat | Menus actifs, ville, transitions et pause interactive | Pause inactive |
| --- | --- | --- | --- |
| Automatique, par défaut | Jusqu’à 120 FPS selon l’écran puis les performances réelles en combat | 60 FPS | 15 FPS |
| Fluidité | Jusqu’à 120 FPS, sans adaptation à la charge | 60 FPS | 15 FPS |
| Économie d’énergie | Jusqu’à 60 FPS, sans adaptation à la charge | 60 FPS | 15 FPS |

**Qualité identique dans tous les modes.** Conserver la résolution de rendu, la netteté, l’anticrénelage, le nombre de particules, les trajectoires, les durées, les couleurs, l’éclairage, les transparences et les animations. Accepter des ressources installées plus volumineuses pour y parvenir. Comparer les effets aux mêmes instants simulés et à cadence égale. Si une optimisation appauvrit visiblement le rendu, la retravailler ou l’écarter. Le changement de cadence peut modifier la perception du mouvement.

### Décision au lancement

1. Lire `parametres/mode_affichage` avant de choisir la cadence. Appliquer le réglage sans écran de calibration, y compris au chargement d’une sauvegarde. Un choix manuel reste enregistré même si l’écran ou la charge empêchent d’atteindre sa cible.
2. En Auto, lire la fréquence de l’écran qui porte la fenêtre du jeu avec `DisplayServer.screen_get_refresh_rate(get_window().current_screen)`. Si le résultat est positif et fini, partir sur `min(120, roundi(hz))`. En cas d’information indisponible, démarrer à 60 et réessayer après stabilisation de la fenêtre. Conserver la synchronisation verticale. Un écran 60 Hz donne une cible de 60, un 90 Hz de 90 et un 144 Hz de 120. [Écran courant dans Godot](https://docs.godotengine.org/en/stable/classes/class_window.html#class-window-property-current-screen) et [fréquence signalée](https://docs.godotengine.org/en/stable/classes/class_displayserver.html#class-displayserver-method-screen-get-refresh-rate).
3. Relever localement la taille effectivement rendue et le backend. Pour les diagnostics, Godot expose aussi le [modèle de GPU](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-get-video-adapter-name) et le [modèle de CPU](https://docs.godotengine.org/en/stable/classes/class_os.html#class-os-method-get-processor-name). Ces noms peuvent manquer. Aucun classement arbitraire par marque ou nombre de cœurs. Les observations du combat déterminent le niveau soutenable.
4. Appliquer le plafond de l’état courant avec [Engine.max_fps](https://docs.godotengine.org/en/stable/classes/class_engine.html#class-engine-property-max-fps). Respecter un plafond externe inférieur, conservé séparément de la dernière valeur écrite par le jeu. Actualiser le contexte lors d’un changement d’écran, de taille de rendu, du plein écran ou du retour de focus. Après un changement matériel, écarter les mesures devenues incompatibles sans modifier la préférence. Ne pas réinitialiser une décision valide sur chaque événement de redimensionnement ou ouverture de menu.

### Ajustement en combat réservé à Automatique

- Mesurer passivement les intervalles réels entre images en vague visible, au premier plan, après stabilisation. Utiliser une horloge monotone et le delta de `Engine.get_frames_drawn()`. Distinguer images réellement dessinées, boucles de traitement et pas de simulation. Écarter chargement initial, redimensionnement, changement de focus, occultation, menu, dialogue et transition. Mesurer séparément les pointes de sauvegarde ou de compilation. Aucun test de charge artificiel chez le joueur.
- Employer des fenêtres de temps réel et des statistiques bornées. Les seuils suivants sont **une hypothèse à valider**. Après 2 s de stabilisation, prendre trois fenêtres consécutives de 4 s. Si la cible est supérieure à 60 et que chacune reste sous 80 % de la cible avec un p95 supérieur à 1,5 fois le budget de trame, tester un palier de 60 FPS. Une seule pointe ne suffit pas. Conserver le palier stable en préparation et à la reprise. Si le temps d’observation est insuffisant, conserver la cible. Mesurer aussi des vagues courtes à ×5.
- Prévoir une remontée contrôlée. Après au moins 60 s de jeu actif au palier réduit, essayer la cible initiale lors d’une vague suivante, une seule fois par période de récupération. Valider sur les nouvelles images réellement rendues. Revenir au palier précédent si la charge demeure excessive et espacer les essais en cas d’échec. Ne pas estimer la marge à 120 à partir des intervalles déjà plafonnés à 60. Si la machine est en difficulté à 60, conserver la qualité et documenter le coût restant.
- Un choix manuel interrompt toute décision automatique et toute remontée en cours, même au milieu d’une fenêtre de mesure. Le menu garde son propre plafond. Au retour au jeu, utiliser immédiatement le mode sélectionné. Ne jamais sauvegarder un palier temporaire comme préférence ni écrire le profil à chaque mesure. Le retour explicite en Auto repart des conditions actuelles.
- Seule une pause stable et inactive peut descendre à 15 FPS. Une entrée, un survol actif, une animation, un bandeau, un défilement ou un retour de focus réveille le menu sans perdre la première action. Une perte de focus suit `LevelControls.focus_lost`. Si `run_in_background` est actif, préserver la progression, suspendre les mesures adaptatives et respecter `mute_in_background`.

### Matrice d’acceptation T01

| Cas à automatiser ou à rejouer | Résultat attendu |
| --- | --- |
| Profil neuf, ancien ou valeur invalide | Auto et aucune perte des autres préférences |
| Écrans simulés à 59,94 / 90 / 120 / 144 Hz et fréquence indisponible | Cibles initiales Auto de 60 / 90 / 120 / 120 / 60 FPS |
| Auto sur écran rapide, combat stable, pic isolé, surcharge durable puis récupération | Aucun changement sur le pic, adaptation justifiée sur la surcharge, remontée vérifiée en combat, aucune oscillation |
| Bascule en Fluidité ou Économie pendant une adaptation | Ajustement annulé, sélection visible et appliquée dès la reprise, aucun retour automatique à un autre mode |
| Écran 60 Hz puis 144 Hz en Fluidité | Préférence intacte, plafond de 120 disponible sur le second écran, VSync conservée |
| Paramètres à la souris, au clavier et au toucher puis changement de carte, nouvelle partie et relance | Choix conservé, son, arrière-plan, navigation, progression et reprise intacts |
| Pause inactive, reprise rapide, transitions, premier plan et arrière-plan | 15 uniquement au repos, 60 dans les menus actifs, cadence de jeu rétablie, aucune perte de commande ni de temps simulé |
| Même vague rejouée aux trois modes et à ×1 puis ×5 | Mêmes événements et résultat à temps simulé égal. Aucun effet visuel supprimé ou simplifié |

Les seuils proposés ne sont pas des gains mesurés. E01 compare 60 FPS à la cadence libre en préparation. E02 utilise un banc à pas imposé. Évaluer T01 sur la boucle réelle, indépendamment des optimisations de dessin. Les règles et valeurs de configuration sont également incluses dans `T01.reglage` du JSONL.

## File de tâches

```jsonl
{"id":"T00","priorite":"P0","type":"mesure","apres":[],"preuves":["E01","E02","E12"],"cibles":["project.godot","scripts/niveau.gd#_process","scripts/application/game_session.gd#advance","tests/verifier.sh"],"action":"Extraire les sondes et documenter les échecs hérités. Sur une vraie session de test avec préférences isolées et audio actif, ajouter une mesure passive sans imposer de plafond. Relever avant modification la fréquence de l’écran courant, la taille rendue, le backend, les intervalles réels, les images dessinées et le temps simulé. Distinguer préparation, vague, menus, pause, chargements et focus. Après T01, répéter dans chaque mode, à état comparable.","precautions":"La sonde repetition force des plafonds pour reproduire E01. Elle ne valide pas T01. Séparer jeu seul, Atelier seul et cohabitation quand ces états sont disponibles. Ne fermer aucun processus utilisateur. Ne pas extrapoler les µs du banc forcé à des FPS réels.","acceptation":"Référence reproductible sur les cartes 1 et 30, en fenêtre visible, en pause et avec ou sans focus. Mesurer séparément le coût par image et par seconde. Archiver les tests E12 et les séquences visuelles de référence.","tests":["partie","transitions","portail","atlas","reprise","skip_story"]}
{"id":"T01","priorite":"P0","type":"parametres_et_cadence","apres":["T00"],"preuves":["E01","E02"],"cibles":["scripts/niveau.gd#_ready","scripts/niveau.gd#_process","scripts/niveau.gd#_input","scripts/niveau.gd#_resize_display","scripts/niveau.gd#_on_focus_exited","scripts/niveau.gd#_on_focus_entered","scripts/niveau.gd#_notification","scripts/niveau.gd#_exit_tree","scripts/application/game_session.gd#inherit_from","scripts/application/game_session.gd#advance","scripts/infrastructure/preferences.gd#read","scripts/infrastructure/preferences.gd#save","scripts/infrastructure/preferences.gd#reset_progress","scripts/presentation/hud/hud_layout.gd#menu_buttons","scripts/presentation/hud/menus.gd#_settings","scripts/presentation/hud/menu_controls.gd#handle_key","scripts/presentation/hud/menu_controls.gd#activate","scripts/presentation/hud/hud.gd#refresh","scripts/presentation/level_controls.gd#focus_lost","tests/partie.gd"],"action":"Ajouter un sélecteur de mode persistant et un contrôleur de cadence unique côté présentation. Appliquer le protocole T01 avant la première image jouable puis à chaque changement d’état. Auto choisit le plafond initial selon l’écran et ajuste uniquement la cadence à partir de vagues représentatives. Un choix manuel suspend immédiatement toute adaptation à la charge. Appliquer 60 FPS maximum aux menus actifs et 15 uniquement à la pause stabilisée sans interaction. Réveiller dès la première entrée ou animation.","precautions":"Conserver GameSession.STEP, le temps du jeu à ×1…×5, run_in_background et mute_in_background. Les bornes de delta sont 0,1 s dans Niveau, 0,04 s pour ScreenTransition et 0,05 s pour les succès et la boutique. Toute baisse de résolution, du nombre de particules ou de la richesse des VFX est exclue. Les modes manuels restent sélectionnés même quand le matériel limite la cadence effective.","acceptation":"Passer la matrice T01 et les tests de persistance. Vérifier la priorité manuelle sur charge prolongée, l’absence d’oscillation en Auto et le réveil sans entrée perdue. En charge soutenable, même progression à temps égal à un pas près et pause sans avance. Sur E01, viser une réduction CPU ≥ 25 % en préparation en mode Économie face à la cadence libre et ≥ 50 % en pause inactive face à pause60. Aucune promesse de 120 FPS soutenus.","tests":["partie","transitions","ecrans_larges","defilement","skip_story","succes_ui","audio","reprise","checkpoint","campagne"],"reglage":{"chemin_ui":["Pause","Paramètres","Cadence d’affichage"],"preference":"parametres/mode_affichage","defaut":"auto","modes":[{"id":"auto","libelle":"Automatique","aide":"Adapte la cadence à ton écran et aux performances en combat.","jeu_max_fps":120,"adaptation_combat":true},{"id":"fluidite","libelle":"Fluidité","aide":"Jusqu’à 120 images/s en jeu.","jeu_max_fps":120,"adaptation_combat":false},{"id":"eco","libelle":"Économie d’énergie","aide":"Jusqu’à 60 images/s en jeu pour limiter la consommation.","jeu_max_fps":60,"adaptation_combat":false}],"menus_max_fps":60,"pause_inactive_max_fps":15,"auto_si_hz_inconnu":60,"vsync":"conserver","simulation_hz":60,"qualite_graphique":"inchangée","priorite_choix_manuel":true},"implementation":["Prévoir une ligne dans le vrai menu Paramètres. Adapter le cadre DIALOGS.settings, MENUS.settings et les zones de clic. Préserver les curseurs son et musique et les options d’arrière-plan. Afficher mode, aide et plafond courant en jeu, distinct du plafond temporaire du menu. Actualiser le HUD seulement si la valeur affichée change.","Prendre en charge souris, tactile et clavier, avec Tab et Maj+Tab, flèches, Entrée ou Espace et retour. Dans tests/partie.gd, remplacer l’attente de cinq entrées par la vérification des actions existantes et du nouveau sélecteur. Tester leur ordre, leur activation et les zones sans chevauchement.","Lire et valider le mode dans Preferences.read. Clé absente ou invalide → auto. Enregistrer la préférence via preferences_changed uniquement au choix du joueur. Conserver le mode dans GameSession.inherit_from, y compris nouvelle partie, reset_progress, relance et reprise. Garder les mesures et plafonds temporaires hors de RunSnapshot et du profil.","Centraliser Engine.max_fps dans la couche d’affichage, respecter une contrainte externe plus basse, garder VSync et restaurer l’état global en sortie. Éviter les effets sur éditeur, headless, imports, captures et Atelier. Ne pas introduire de temporisation bloquante ni de plafond global à 60."]}
{"id":"T02","priorite":"P0","type":"outil_independant","apres":["T00"],"preuves":["E01"],"cibles":["atelier_luma/atelier.gd#_ready","atelier_luma/atelier.gd#_rafraichir","atelier_luma/apercu.gd","export_presets.cfg"],"action":"Dans l’Atelier visuel statique uniquement, tester OS.low_processor_usage_mode et un plafond de repos à 15 images/s ou moins. Réveiller à l’entrée, sur modification du fichier, mouvement de curseur, comparaison, focus et redimensionnement. Sauver puis restaurer les valeurs globales. Mesurer un processus de test sans toucher aux instances de travail.","precautions":"Le mode économique seul n’a pas suffi dans la pause du jeu. L’Atelier est exclu du preset d’export et indépendant de Niveau. Les laboratoires animés ont leurs propres horloges. Ne jamais fermer ni minimiser l’instance de l’utilisateur.","acceptation":"Avec fenêtre comparable, réduire de moitié au minimum le CPU au repos dans la nouvelle instance. Aucun retard perceptible de curseur, comparaison Espace, import d’exemple, niveaux de gris et retour de focus vérifiés. Vérifier plusieurs instances et leur coût cumulé.","tests":[]}
{"id":"T03","priorite":"P0","type":"jeu","apres":["T00"],"preuves":["E02","E03","E09"],"cibles":["scripts/niveau.gd#actualiser","scripts/presentation/menu_navigation.gd#backdrop","scripts/presentation/hud/hud.gd#refresh","scripts/presentation/hud/screen_transition.gd#_reset_nodes","ville/ville.gd#_visibilite","ville/archipel/carte.gd#_activer_ambiance"],"action":"Centraliser la visibilité des plans. Commencer par tech et skins ouverts depuis city, puis valider séparément city, atlas et achievements. Masquer le combat et ExtendedSky après fin de transition si l’écran les couvre entièrement. Suspendre aussi le rendu de l’archipel derrière les panneaux opaques avec un état indépendant de la navigation. Rétablir les plans nécessaires avant capture, retour, inversion, voyage et redimensionnement. Vérifier les redraws et le CPU des sous-arbres invisibles.","precautions":"Un simple city.hide() peut réinitialiser le panneau, le zoom et le chantier. Masquer _map_layer peut libérer les mécanismes. Gérer explicitement leur cycle de vie, conserver l’état métier. Respecter backdrop, visiting_city, _voyage, _snapshot, _reset_nodes et les nuages. Garder les fonds visibles sous pause, volets, confirmations et cas non prouvés opaques.","acceptation":"Réduire d’au moins 65 % les appels de tech et skins dans E03, viser ≤ 500 chacun et ≤ 500 sur atlas30. Pixels identiques à état figé en 16:9 et écran élargi, y compris les bords. Même zoom et sélection au retour, aucun flash sur inversion. Contrôle négatif pause inchangé.","tests":["transitions","ville","zoom_ville","reconstruction","skins_ville","recherche","boutique","galerie","succes_ui","atlas","ecrans_larges"]}
{"id":"T04","priorite":"P0","type":"correctif","apres":["T00"],"preuves":["E06"],"cibles":["scripts/presentation/vfx/specialization.gd#_spark","scripts/presentation/vfx/abilities.gd#blast","scripts/presentation/map/effets.gd#_draw"],"action":"Reproduire les erreurs de triangulation avec armes puis details. Préparer l’étoile en repère local de rayon unité, la trianguler une fois, soumettre des triangles indexés avec centre et rayon appliqués ensuite, ou employer un quad texturé équivalent. Écarter les primitives réellement nulles. Vérifier toutes les utilisations de _spark, dont celles sous transformations existantes.","precautions":"Éviter de trianguler les sommets minuscules déjà translatés en grandes coordonnées. Ne pas supprimer l’effet, capter les erreurs ou masquer les logs. La sonde POLY reproduit volontairement l’ancien calcul, elle peut toujours annoncer des polygones invalides après correction.","acceptation":"Zéro ERROR: dans armes et details graphiques aux trois répétitions, y compris carpet et magnet. Ajouter un test graphique aux deux rayons E06 et sous zoom. Rebaser les temps du rang V avant d’en attribuer le coût.","tests":["specialisations_combat","effets_modules","labo_attaques","labo_modules"]}
{"id":"T05","priorite":"P1","type":"jeu","apres":["T00"],"preuves":["E04","E05"],"cibles":["scripts/presentation/map/portail.gd#_draw","scripts/presentation/map/portail.gdshader","scripts/presentation/map/brise.gd#_draw","scripts/presentation/vfx/batch.gd#quad","scripts/presentation/map/map_view.gd#_installer_portails"],"action":"Prototyper d’abord les étincelles, puis Brise. Préparer hors jeu un petit atlas avec marges, niveaux de mipmap et transparence propres pour halos, étoiles, disques et traits. Utiliser un seul maillage indexé par portail ou plan compatible avec UV adaptés, dans l’ordre actuel, sur le modèle de batch.gd. Réutiliser les tableaux et indices. Mesurer aussi le coût du mélange des pixels transparents.","precautions":"Préserver le shader du portail parent, la période de 8 s indépendante de la vitesse, le gel en pause, _repos, les étiquettes des portes fermées en miroir et les changements de vague. Brise suit game.time et une graine fixe. Tester les six ambiances. Éviter les séquences d’images pleine carte.","acceptation":"Carte 29 en préparation, viser ≤ 40 appels supplémentaires pour les particules des 4 entrées contre 332 et ≤ 12 pour Brise contre 96. Contrôler 1, 12, 23, 29 et 30, les ouvertures progressives et la médiane des 30 cartes. Gain de temps ou CPU à qualité égale. Conserver nombre, durée, trajectoires, intensité, transparence et densité des particules visibles.","tests":["portail","transitions","zoom","ecrans_larges","biomes","reprise"]}
{"id":"T06","priorite":"P1","type":"jeu","apres":["T04"],"preuves":["E05","E06"],"cibles":["scripts/presentation/actors/tour.gd#actualiser","scripts/presentation/actors/tour.gd#_draw","scripts/presentation/vfx/specialization.gd#aura","scripts/presentation/vfx/specialization.gd#emblem","scripts/presentation/vfx/batch.gd"],"action":"Préparer les emblèmes fixes à plusieurs tailles dans un atlas, ou leurs géométries indexées. Conserver en temps réel position, rotation, pulsation, flash et teintes. Regrouper les arcs et emblèmes compatibles par tour derrière son sprite. Ne recalculer la disposition des étoiles de rang qu’au changement de rang ou de style. Distinguer les étoiles d’harmonie animées. Refaire le test ISO par plan.","precautions":"Les accents passent derrière chaque tour, attention au tri entre tours et ennemis, au montage, à la transparence et aux exceptions BLIZZARD, ICE_PRISON, DOUBLE_SHOT et TEAMWORK. Les icônes de choix partagent ce code. Ne pas fusionner globalement des plans qui se chevauchent.","acceptation":"Sur ISO de E06, viser un surcoût des auras ≤ 300 appels contre 1 207. Après T04 mesurer une baisse du p95 de t60-1-0 et vérifier t15-1-0, toutes les spécialisations, les rangs, le recul et la pause. Comparer les auras en mouvement à cadence identique avant et après. Conserver chaque motif et sa fréquence d’animation.","tests":["specialisations","specialisations_combat","pose_tours","visee","minuit","givre","zoom","modules_combat","reprise"]}
{"id":"T07","priorite":"P1","type":"jeu","apres":["T03"],"preuves":["E02","E03","E06"],"cibles":["scripts/niveau.gd#actualiser","scripts/presentation/map/map_view.gd#actualiser","scripts/presentation/map/effets.gd#actualiser","scripts/presentation/map/portee.gd#actualiser","scripts/presentation/vfx/attack_fx.gd#invalider","scripts/presentation/hud/screen_transition.gd#_update_veil"],"action":"Découpler synchro du plateau et rafraîchissement des menus. Après la première image cohérente en pause ou sous un écran couvrant, sauter les boucles stables et les queue_redraw de Effets et _marquages. Conserver l’image sous le volet. Si son rendu reste coûteux, tester une capture GPU unique du fond seul et réutiliser le filtre, sans lecture vers le CPU. Mesurer le coût mémoire et libérer à la reprise.","precautions":"game.time seul est insuffisant. Invalider sur bind, reprise, redémarrage, vente, achat, réparation, amélioration, équipement, changement de vague, ciblage, survol, module, caméra, changement de taille et transition. Continuer HUD, prologue, succès, menus, commandes, audio et chargements. Aucun saut d’animation à la reprise.","acceptation":"Après stabilisation, 0 signal draw de Effets sur 180 images de pause sans événement contre 180. En pause30, viser vue p50 < 400 µs. Aucun résidu visible après modification à temps constant. Comparer pause avant/après, reprise et voyages.","tests":["partie","transitions","reprise","checkpoint","skip_story","succes_ui","pose_tours","tour_cassee","zoom","ecrans_larges"]}
{"id":"T08","priorite":"P1","type":"jeu","apres":["T03"],"preuves":["E03","E09"],"cibles":["ville/archipel/carte.gd#_draw","ville/archipel/carte.gd#_dessiner_elements","ville/archipel/vie/ambiance.gd","ville/archipel/vie/habitants.gd","ville/archipel/vie/mecanismes.gd","ville/archipel/navettes.gd"],"action":"Commencer par les groupes les plus coûteux de E09. Réunir les pièces des habitants en atlas avec bordures et UV. Conserver chaque pose et l’ordre de peinture. Regrouper les points statiques de route par une géométrie réutilisée. Tester des calques statiques intercalés entre éléments animés et reconstruire uniquement les groupes modifiés par zoom, densité, fondu, chantier ou skin.","precautions":"L’ambiance avance déjà à 30 Hz. Le tri intercale personnages, ombres, balustrades, bâtiments, navettes et chantier.premier_plan. Le nombre de commandes retirées diffère du nombre d’appels économisés. Garder les marges de visibilité, les masques de clic animés et les transitions.","acceptation":"Sur la ville débloquée, viser < 1 050 appels hors combat et p50 inférieur à 16,7 ms au banc. Vérifier la ville initiale aussi, les cinq îles, le zoom, les dix allers-retours, les chantiers et le changement de tenue.","tests":["vie_ville","ville","navettes","calques","zoom_ville","reconstruction","skins_ville","transitions"]}
{"id":"T09","priorite":"P1","type":"jeu","apres":["T07"],"preuves":["E02","E05","E06"],"cibles":["scripts/presentation/hud/hud.gd#refresh","scripts/presentation/hud/hud.gd#_module_activity","scripts/presentation/hud/skin_shop.gd#_process","scripts/presentation/map/portee.gd#_cercle","scripts/presentation/map/portee.gd#_fleches","scripts/presentation/map/portee.gd#_reperer_passages"],"action":"Instrumenter HUD et Portee séparément avec et sans sélection. Scinder les invalidations du bandeau, des cartes, du panneau de tour et des menus. Redessiner seulement le compte à rebours animé. Remplacer les nombreux arcs pointillés du cercle par un anneau paramétré ou un lot, réutiliser les chevrons et les flèches fixes en vague. Isoler ensuite les nuages et animations de boutique de son interface fixe.","precautions":"La signature du HUD inclut survol, soldes, notices, déblocages et tour sélectionnée. Préserver le guidage animé avant départ et le balayage temporel du cercle. Les passages dépendent de la route, du rayon, de la projection et des bonus, dont INF. Ne pas dégrader le tactile ni l’accessibilité des actions.","acceptation":"Réduire d’au moins 50 % le supplément de 247 appels de t15-1-1 face à t15-1-0, à situation identique. Un changement de compte à rebours seul ne doit pas reconstruire les menus. Aucune perte de survol, jauge, texte, sélection ni ciblage.","tests":["partie","pilotes","defilement","ecrans_larges","zoom","ciblage","usine","modules","boutique","galerie","succes_ui"]}
{"id":"T10","priorite":"P1","type":"jeu","apres":["T00"],"preuves":["E02","E07"],"cibles":["scripts/domain/combat.gd#_activate","scripts/domain/combat.gd#_extra_shot","scripts/domain/combat.gd#_preferred","scripts/domain/ground_path.gd#ground_delta","scripts/domain/tower_state.gd#radius","scripts/domain/module_effects.gd#boundary","scripts/domain/simulation.gd#step"],"action":"Avant modification, produire une trace différentielle par pas avec IDs, cibles, tirs, dégâts, RNG, gains et snapshots. Chronométrer séparément recherche, effets, tirs et callbacks. Sortir les invariants de tour des boucles, dont position, M035, M091 et rayon dans _extra_shot. Tester un rejet conservateur par axes en coordonnées projetées avec marge numérique, puis la distance originale pour les candidats et cas limites. N’introduire un index spatial par pas que si le coût reste prouvé.","precautions":"_activate inclut les tirs. Garder l’ordre des socles et des mobs, les égalités, priorité stratégique, Aimantin, M013, M035 avec sortie de zone, révélation M091, cible tuée en cours de pas, jumeaux, prison, zone infinie, anneaux et barrage aléatoire. Le vent avant et après mouvement a deux rôles. Continuer visée, effets et suivi pendant le cooldown. Aucun cache de cibles inter-pas.","acceptation":"Rejouer les six cas E07, vérifier les traces et les résultats exacts, y compris reprise intermédiaire. Viser −20 % de p95 sur 60 tours III à ×5 sans pénalité mesurable sur 15 tours. Lancer aussi tests/isolation.sh.","tests":["ciblage","regles","partie","modules_combat","synergies","effets_modules","specialisations_combat","reprise","checkpoint","pression"]}
{"id":"T11","priorite":"P1","type":"jeu","apres":["T04","T07"],"preuves":["E02","E05","E06"],"cibles":["scripts/presentation/map/map_view.gd#_afficher_tour","scripts/presentation/map/map_view.gd#_afficher_creatures","scripts/presentation/map/effets.gd#actualiser","scripts/presentation/vfx/module_fx.gd#update","scripts/presentation/vfx/attack_fx.gd#_intensite","scripts/presentation/map/givre.gd","scripts/presentation/map/comete.gd","scripts/domain/research.gd#loadout"],"action":"Ajouter compteurs et durées par bloc. Invalider les socles sur changement réel, calculer une fois par image les occultations tour ou ruine × créatures si profitable. Réutiliser les listes temporaires, éliminer les recherches de modules vides et parcourir seulement les badges actifs ou en extinction. Profiler les boucles de recouvrement entre effets et les recherches de projectiles. Regrouper les effets récurrents dans les lots existants. N’introduire un parc d’acteurs réutilisables que si instantiate et queue_free ressortent en pointe.","precautions":"attack_fx évite déjà le recalcul à temps constant et module_fx limite les bursts à 96. Garder les effets différés après vente, build_id, disparition du dernier état, niveaux d’harmonie et priorité visuelle. E06 avec très peu de mobs ne justifie pas à lui seul un index spatial. Toute réutilisation exige remise à zéro des connexions, matériaux, historiques, identifiants et ordre.","acceptation":"Enregistrer p95 vue de vague15x5 et t60-1-0, viser −20 % après T07 à charge comparable. Vérifier l’absence de croissance continue après dix redémarrages et de marques résiduelles après vente, gel, rechargement et changement de skin.","tests":["modules_combat","synergies","effets_modules","labo_modules","labo_attaques","givre","comete","visee","tour_cassee","pose_tours","reprise"]}
{"id":"T12","priorite":"P2","type":"disque","apres":["T00"],"preuves":["E08","E10"],"cibles":["scripts/presentation/style/tower_skin.gd#combat_rig","scripts/presentation/map/socle.gd#_icone","scripts/presentation/actors/tour.gd#configure","scripts/presentation/map/map_view.gd#_configurer_tour","scripts/presentation/vfx/pose/montage.gd"],"action":"Distinguer chargement des pièces, instanciation, premier envoi GPU et compilation de shader. Préparer les rigs du catalogue actif en arrière-plan avec références bornées, priorité à la carte choisie et au premier survol. Si le décodage domine, préparer des planches de textures par modèle et style à la construction du jeu. Mesurer aussi la première pose normale au rang I avec son montage.","precautions":"Ne pas bloquer le survol sur un chargement en cours. Un load_threaded_get prématuré peut attendre. Préserver pose immédiate, orientation, recul, animation de montage, reconfiguration du skin et sortie de scène. Éviter de tout charger au démarrage.","acceptation":"Vérifier neuf modèles à froid puis à chaud. Viser p95 < 5 ms sur le premier actualiser après préparation, conserver la qualité au zoom et mesurer le premier dessin réel et la RAM supplémentaire.","tests":["pose_tours","visee","tour_cassee","minuit","zoom","recif","comete","givre","reprise"]}
{"id":"T13","priorite":"P2","type":"disque","apres":["T00"],"preuves":["E03","E08","E12"],"cibles":["scripts/niveau.gd#_afficher_menu","scripts/niveau.gd#_apercu","scripts/niveau.gd#_preparer_voisines","scripts/niveau.gd#_instancier_niveau","scripts/niveau.gd#_exit_tree","scripts/presentation/hud/map_atlas.gd#add_map","scripts/presentation/hud/map_atlas.gd#_arrange","tests/atlas.gd","export_presets.cfg"],"action":"Dissocier les métadonnées de niveau, bestiaire, records et accès des aperçus. Générer hors jeu les bases statiques des 30 miniatures 832×468 avec le cadrage actuel. Dessiner les parties personnalisables par-dessus dans le bon ordre ou composer seulement les variantes nécessaires. Préparer les voisines de façon bornée. Éviter d’attendre les tâches d’aperçu à l’ouverture, au défilement et au départ. Tester l’éviction après fermeture et le coût de réouverture.","precautions":"Les vues actuelles sont déjà UPDATE_ONCE et les pages lointaines évincées. Garder les socles, la serre, les ruines, les starters et skins à jour. Séparer la sélection et la validation d’accès de la disponibilité de l’image, conserver picture_rect et la transition. Les tests inspectent page.view. Couvrir un cache absent ou périmé, les permissions et la navigation 16→17 avant toute migration du contrat de test.","acceptation":"Viser entrée synchrone < 50 ms, mesurer ouverture jusqu’à trois cartes nettes et premier défilement, aucun blanc ni saccade déplacée. Réduire la rétention après fermeture d’au moins 50 % face à E08. Comparer les 30 pages, écran élargi, clavier, tactile, annulation et changements de niveau.","tests":["atlas","bestiaire","partie","transitions","pilotes","zoom","reprise","campagne"]}
{"id":"T14","priorite":"P2","type":"disque","apres":["T08"],"preuves":["E09"],"cibles":["ville/archipel/preparer_textures.gd","ville/archipel/textures.gd#lire","ville/archipel/illustrations.gd","ville/archipel/carte.gd#_opaque","ville/archipel/pieces_reconstruction.gd#preparer","ville/archipel/vie/mecanismes.gd","ville/archipel/reconstruction.gd","export_presets.cfg"],"action":"Étendre le générateur du pack de ville ou produire un second pack indexé. Priorité aux pièces 512 et masques de mécanismes, puis aux masques de clic 160/384. Tester aussi les pièces de reconstruction 640, des niveaux #mi indépendants et des tuiles avec mipmaps déjà calculés. Chronométrer lecture, décompression, CPU worker et transfert au fil principal séparément. Versionner le format et les dépendances, inclure les fichiers à l’export.","precautions":"Reproduire les groupes FINS et exceptions de port-8 et port-10, rognage, origine, indice, ordre, marges de tuile, seuil alpha 0,14 et cas spécial des vitres de navette. Garder une voie de repli vérifiée pour données absentes ou périmées, un cache en mémoire borné et les budgets de transfert existants.","acceptation":"Pour les entrées préparées, aucune rasterisation SVG en jeu. Comparer les bits, tailles, coordonnées, animations et clics à plusieurs zooms. Mesurer premier affichage, chantier, aller-retour, occupation du pack et pics de RAM. Préférer les variantes qui réduisent réellement temps et énergie.","tests":["ville","vie_ville","navettes","calques","reconstruction","zoom_ville","skins_ville","transitions"]}
{"id":"T15","priorite":"P2","type":"disque","apres":["T00"],"preuves":["E08","E10"],"cibles":["scripts/presentation/hud/shop_art.gd","scripts/presentation/hud/research_canvas.gd","scripts/presentation/hud/nuees_scenery.gd","scripts/presentation/hud/factory_list.gd","scripts/presentation/hud/hud_canvas.gd","scripts/presentation/hud/hud.gd","scripts/luma.gd#_load_campaign"],"action":"Tracer les références qui gardent les textures en cache. Séparer ressources indispensables et grands portraits ou décors exclusifs aux menus. Générer vignettes et icônes verrouillées à l’avance, conserver le HD à la demande. Précharger par petits lots pendant une période disponible avant le premier affichage. Tester plusieurs tailles d’import et formats sur le moteur cible. Mesurer avant de modifier le chargement du catalogue déjà mutualisé.","precautions":"PORTRAITS, ART, PLANET et SCENERY contiennent des preload. Les textures Nuees, ART et certains dessins de boutique servent aussi en combat ou en transition. Préserver les ressources partagées. Éviter un load synchrone dans _draw, les atlas géants et le déplacement du pic vers la première ouverture.","acceptation":"Viser −150 Mio sur RENDER_VIDEO_MEM_USED en préparation. Confirmer avec RSS et temps au premier affichage. Vérifier démarrage, retour au combat, premier achat, comparaison, prologue et dix cycles de menus. Aucune texture manquante ni perte au zoom.","tests":["boutique","galerie","recherche","usine","modules","skins_ville","transitions","ecrans_larges","skip_story","succes_ui"]}
{"id":"T16","priorite":"P2","type":"conditionnel","apres":["T00"],"preuves":["E08"],"cibles":["scripts/niveau.gd#_write_profile","scripts/niveau.gd#_lier_partie","scripts/niveau.gd#_notification","scripts/infrastructure/preferences.gd#save","scripts/infrastructure/preferences.gd#_write","scripts/infrastructure/run_snapshot.gd"],"action":"Tracer la corrélation des pics avec les écritures toutes les 5 secondes en vague, les achats, les curseurs et les menus. Si confirmée, supprimer d’abord les écritures strictement identiques dans un même cycle sûr. Évaluer ensuite un seul producteur de captures immuables sur le fil principal et une file sérialisée pour les sauvegardes périodiques, avec contrôle de génération, vidage et remontée des erreurs.","precautions":"Maintenir la durabilité des actions et la capture après résolution des succès. Respecter .tmp puis renommage, sections historiques et version 7, dernière génération gagnante, fermeture, suspension, changement de carte, reset et checkpoint. Aucune lecture des objets de jeu depuis un worker. Une ancienne sauvegarde ne doit jamais recréer une partie effacée.","acceptation":"Si retenu, réduire de moitié le p95 du blocage de sauvegarde sur le fil principal. Tester saturation, erreurs d’écriture, sortie immédiate, réouverture après succès, reset pendant sauvegarde et reprise identique.","tests":["reprise","checkpoint","specialisations_combat","skip_story","succes","campagne","partie","admin"]}
{"id":"T17","priorite":"P3","type":"experience","apres":["T01","T03","T05","T06"],"preuves":["E01","E02","E11"],"cibles":["project.godot","scripts/niveau.gd#_resize_display","scripts/presentation/hud/screen_transition.gd#_snapshot","scripts/presentation/hud/pause_filter.gdshader","scripts/presentation/map/extended_sky.gd#refresh","scripts/presentation/map/portail.gdshader","scripts/presentation/hud/battle_clouds.gd"],"action":"À plafond identique, mesurer le temps GPU par passe avec un outil adapté au backend. Comparer les tailles de fenêtre uniquement au banc, à ratio et projection identiques. Isoler voiles, copies écran, fonds, nuages, particules transparentes et transitions. Tester séparément Mobile/Metal sur Mac sans changer la configuration générale.","precautions":"La résolution de rendu et la qualité des VFX sont indépendantes du mode de cadence. Ne pas activer de mise à l’échelle dégradée. ExtendedSky masque déjà son fond en vue normale classique. _snapshot est ponctuel. Le filtre de pause lit l’écran. Distinguer coûts récurrents et transitoires. Conserver le mapping tactile, les marges, le plein écran, la netteté et les autres plateformes. Comparer à froid et à chaud sur une version distribuable avant toute décision de moteur.","acceptation":"Retenir un changement uniquement si charge ou latence diminuent sur plusieurs scènes à qualité validée et sans régression de compatibilité. Publier mesures CPU et GPU distinctes, p95, mémoire, défauts de rendu et compilation initiale.","tests":["ecrans_larges","zoom","zoom_ville","transitions","portail","comete","givre","minuit","galerie","succes_ui"]}
{"id":"T18","priorite":"P3","type":"conditionnel","apres":["T00"],"preuves":["E08","E11"],"cibles":["scripts/presentation/audio.gd#listen","scripts/presentation/combat_audio.gd#_process","scripts/presentation/combat_audio.gd#_play","scripts/presentation/menu_audio.gd"],"action":"Comparer un même replay avec sortie audio réelle, son coupé, musique seule puis mélange complet. Mesurer changement de thème, chargement de score et victoire, salves à ×5 et activité hors focus. Si nécessaire préparer les thèmes voisins et éviter les traitements inaudibles récurrents.","precautions":"Le mixage borne déjà les tirs et les voix. Préserver la priorité, la spatialisation, les alertes, le retour immédiat du son, le réglage de fond et les règles de narration. Dummy ne mesure pas ce chemin complet.","acceptation":"Conserver le son et les transitions musicales. Consigner le coût mesuré et ne modifier le chemin audio que si une amélioration reproductible existe.","tests":["sons_combat","audio","partie","reconstruction","succes_ui","skip_story"]}
{"id":"T19","priorite":"P1","type":"validation_transversale","apres":["T00","T01"],"preuves":["E01","E02","E04","E06","E07","E12"],"cibles":["ARCHITECTURE.md","tests/verifier.sh","tests/isolation.sh","tests/support/captures_hud.gd","export_presets.cfg"],"action":"Rejouer les scénarios pertinents à chaque lot puis le protocole final complet. Comparer d’abord avant/après à cadence égale, puis Auto, Fluidité et Économie d’énergie en temps réel sur Mac. Contrôler les ressources générées, le démarrage sans cache local et les changements répétés de niveau. Séparer les tests de performance et les tests fonctionnels headless.","precautions":"Dépend de tous les changements retenus pour le verdict final. Ne pas présenter une baisse des appels comme une baisse proportionnelle des watts. Ne pas imposer des seuils temporels fixes sur un serveur partagé.","acceptation":"Produire la matrice finale par révision, résultat des tests, décisions rejetées et écarts résiduels. Inclure CPU et latences du jeu seul, du jeu avec Atelier si disponible et du jeu en pause. Distinguer température, énergie et indicateurs indirects. Inclure par mode le plafond demandé, le plafond appliqué, les FPS observés, les bascules et leur cause, les écarts visuels et la progression à ×1 et ×5.","tests":["architecture","partie","transitions","ecrans_larges","skip_story","campagne","reprise","checkpoint","portail","atlas","ciblage","modules_combat","specialisations_combat","vie_ville","audio","sons_combat"]}
```

## Preuves

### E01 · Fenêtre réelle, cadence et autre instance

`project.godot` ouvre le jeu en mode maximisé (2), canevas logique 1920×1080, `canvas_items/expand`, override de fenêtre 1280×720. Résultat local mesuré par `root.size` et lecture unique de la texture avant chaque séquence, 5120×2530 = 12 953 600 pixels par image, soit 6,25 fois le repère logique 1920×1080. Zone logique visible 2185×1080. Écran annoncé à 144 Hz, VSync 1, `Engine.max_fps=0`. Aucune hypothèse sur la dalle physique ou l’écran habituel du joueur.

`repetition.gd` et `regarder.py`, carte 1 en préparation, profil temporaire, `preferences=false`, `skip_story=true`, son coupé, pilote Dummy, boucle normale. 45 cycles de chauffe puis 4 s par mesure. `cpu_pct` = 100 × Δ(CPU utilisateur + système du PID Godot) / Δ(temps mural), 100 % = un cœur. `rendus` = delta de `Engine.get_frames_drawn()`. Les sept premières fenêtres étaient sans focus, toutes leurs images ont été dessinées. Conserver cette distinction en reproduisant.

```csv
cas,plafond,eco,focus,cycles,rendus,ips,cpu_pct,intervalle_p50_ms,intervalle_p95_ms,intervalle_p99_ms,jeu_s,appels_moyens
prep_A,60,0,0,242,242,60.3,31.1,16.625,17.301,20.254,4.03,327
prep_B,0,0,0,451,451,112.6,47.1,8.413,13.120,14.480,4.02,327
prep_A2,60,0,0,241,241,60.1,30.2,16.641,17.369,17.477,4.02,327
prep_B2,0,0,0,414,414,103.4,47.2,9.448,13.929,18.399,4.00,327
pause,60,0,0,241,241,60.2,19.2,16.655,17.185,17.540,0,336
pause_eco,60,1,0,241,241,60.2,18.0,16.629,17.240,17.585,0,336
pause_15,15,0,0,61,61,15.0,4.4,66.665,67.113,67.347,0,336
pause_focus,60,0,1,241,241,60.1,21.7,16.630,17.567,21.718,0,336
```

- A/B intercalé en préparation, moyenne 108,0 → 60,2 images/s (−44,3 %) et 47,15 → 30,65 % d’un cœur (−35,0 % de temps CPU par seconde). Pause à 60 → 15, 19,2 → 4,4 % (−77,1 %). `OS.low_processor_usage_mode` seul a laissé 241 rendus sur 241 cycles. Le volume de travail évitable est mesuré. La température et l’énergie économisées restent inconnues. Ces résultats soutiennent le choix du mode Économie d’énergie. Ils ne mesurent ni le mode Auto ni le gain à 120 FPS. Dans cette préparation à 103–113 FPS, un plafond à 120 seul pourrait avoir peu d’effet.
- Contrôle de validité sur un autre passage, fenêtre réduite à 2560×1264. Le compteur Godot indique 0 rendu sur 361 cycles puis 61 sur 857. Données de coût écartées. Ne jamais déduire d’un compteur de cycles seul l’effet d’un redimensionnement. Le compteur global GPU de la machine variait déjà entre 50 et 70 % avant lancement. Aucune attribution de ce compteur au jeu.
- Processus indépendant déjà actif dans le répertoire du projet avec la scène `atelier_luma/atelier.tscn`, durée de vie supérieure à 55 h. Trois fenêtres consécutives de 5,01 s comptabilisées par `ps -p PID -o time=` ont consommé 2,46 / 2,47 / 2,92 s CPU, soit 49,1 / 49,3 / 58,3 % d’un cœur. État de focus et interactions de cette instance inconnus. `atelier_luma/atelier.gd#_ready` synchronise le jardin une fois puis branche l’UI. Le processus a sa propre boucle de rendu. Aucun changement appliqué à cette instance. Le preset Linux exclut `atelier_luma/*`. Charge susceptible de contribuer à la chauffe locale et au bruit des chronométrages, sans être incluse dans le temps CPU du PID de test. L’essai distinct de cadence de l’Atelier n’a pas donné de série complète.

### E02 · Rendu contrôlé et simulation

`banc.gd` puis `armes.gd`, processus séparés, `SubViewport` 1920×1080, UPDATE_ALWAYS, 3D coupée, fenêtre racine minimisée, `--disable-render-loop --disable-vsync --fixed-fps 60` et un `RenderingServer.force_draw(false)` par cycle. Ce sont des durées murales de boucle artificielle. Les files de commandes du pilote, les autres processus et l’attente du moteur influencent le total. La durée GPU isolée et la cadence d’un export restent inconnues. Les budgets de rendu sont de 8,33 ms à 120 FPS et 16,67 ms à 60 FPS. Les comparer aux mesures de la boucle réelle.

- Session de test avec prologue terminé, 100 000 pièces, ville débloquée, histoire ignorée, arrière-plan actif, audio Dummy, sans préférences, sauf mesure volontaire de stockage temporaire. Pas d’entrée humaine. Le banc remplace `Niveau._process` par les appels explicites décrits en annexe. Un plafond ne peut pas être validé avec ce banc.
- `sim` mesure notices et `session.advance(1/60)`, signaux synchrones compris. `vue` mesure `Niveau.actualiser` et la préparation des voisines dans l’atlas. `total` couvre ces blocs, l’attente du prochain `process_frame`, les autres traitements et le rendu forcé. Éviter de soustraire les quantiles pour attribuer le reste au GPU. Appels = Canvas de cette vue, mémoire = moniteur vidéo du processus entier en Mio, nœuds = arbre entier. `fx_max` compte uniquement `Effets.actifs`. p50 = élément trié d’indice entier n/2, p95 et p99 par rang supérieur.
- `prep` à `apres_atlas` concernent la carte 1. Vague 1 avec Luciole au socle 0 après 360 cycles. `prep30` à `atlas30` concernent la carte 30 chargée artificiellement de 60 tours de rang III. Vague 15 après 360 cycles puis 240 cycles à ×1 et les 300 cycles suivants à ×5. Contenu différent, exclure tout ratio direct ×1/×5. Chauffe habituelle de 75 cycles, 120 pour les menus. E06 définit les cas `t…`, dont deux avec erreurs graphiques.

```csv
cas,n,sim_p50_us,sim_p95_us,vue_p50_us,vue_p95_us,total_p50_us,total_p95_us,total_p99_us,appels_p50,video_mio,noeuds,mobs_p50,mobs_fin,fx_max
prep,180,14,21,189,247,5379,10000,11325,317,891,149,0,0,0
city,180,6,12,186,346,20756,26035,28918,1713,960,149,0,0,0
tech,180,6,15,195,380,22492,29475,39168,2104,973,149,0,0,0
skins,180,6,15,197,379,24325,31780,33139,1909,982,149,0,0,0
vague1,180,125,228,248,449,6124,10035,11891,331,959,190,4,6,1
pause1,180,6,14,278,462,3557,6963,8524,350,960,190,6,6,1
achievements,180,7,17,304,536,6039,9144,11332,701,962,190,6,6,1
atlas1,180,7,16,294,510,5851,9119,11098,577,1146,495,6,6,1
apres_atlas,180,6,14,297,445,3383,6267,6284,350,1145,495,6,6,1
prep30,180,53,153,798,1502,12027,17725,27807,706,960,1231,0,0,0
vague15,240,732,1220,2315,3215,21379,31161,37807,1073,961,1251,4,5,10
vague15x5,300,3023,5045,2258,3342,21693,35048,40629,1055,961,1279,5,12,11
pause30,180,7,19,1078,1933,12591,17560,19935,1435,961,1279,12,12,9
atlas30,180,7,19,980,1727,14137,18051,20893,1717,1085,1747,12,12,9
t15-0-0,180,1454,1715,851,1083,13765,18550,20529,786,941,502,9,10,11
t15-1-0,180,1235,1518,1535,1839,20755,24661,25731,1250,942,516,5,6,10
t15-1-1,180,1213,1527,1532,1927,22275,25552,26972,1497,942,516,5,6,10
t30-1-0,180,1292,1668,2857,3274,28786,34088,35786,1734,942,789,1,3,10
t60-1-0,180,1713,2360,4119,4798,41622,47219,50884,2694,944,1355,0,2,14
```

Les signaux `draw` de `Effets` sont émis 180 fois sur 180 en préparation, tech, skins et pause. `Archipel` est redessiné 90 fois sur 180 même sous tech et skins. `Boutique` est redessinée 180 fois sur 180 dans skins. `scripts/niveau.gd#actualiser` transmet souvent zéro comme delta à la carte mais parcourt encore tours, créatures et effets. `scripts/presentation/map/effets.gd#actualiser` redemande systématiquement deux dessins. Distinguer invalidation CPU, commandes Canvas conservées et coût de leur rendu à chaque image.

### E03 · Suppression expérimentale de plans masqués

`banc.gd#occlusion` fige le traitement après animation, attend 4 images à chaque étape et compare les octets obtenus par `get_image().get_data()` à l’original. Ces lectures sont hors chronométrage. Étape A = masquer carte et ciel étendu, B = A plus la ville sous tech ou skins. Un échantillon stabilisé par cas à 1920×1080. B sans autre plan applicable répète A.

```csv
cas,initial,appels_A,octets_identiques_A,appels_B,octets_identiques_B
city,1692,1471,true,1471,true
tech,2086,1865,true,392,true
skins,1909,1688,true,166,true
achievements,701,466,true,466,true
atlas1,577,342,true,342,true
atlas30,1717,397,true,397,true
pause1,350,113,false,113,false
pause30,1435,113,false,113,false
```

`ab.gd` laisse les animations actives et mesure séparément les plans. Par paire les appels et le total médian en µs passent de 1713 / 22743 à 1471 / 20904 pour city sans plateau, de 1883 / 23502 à 441 / 3657 pour tech sans `city._map_layer` une fois le plateau masqué, de 1905 / 27166 à 436 / 7694 pour skins sans cette couche. Les transitions peuvent réafficher le plateau entre séquences. Ces observations complètent le contrôle figé. Les suppressions directes des sondes ont des effets de bord, notamment `ville/ville.gd#_reset_state` et `mecanismes.suspendre`. Réserver ces manipulations au diagnostic.

### E04 · Campagne complète

`campagne.gd` charge les 30 scènes locales dans l’ordre, sans forcer le relief. 12 cycles de chauffe puis 30 mesurés en préparation. Pose d’une Luciole au socle 0, lancement, 480 pas de session sans rendu, 12 cycles de chauffe puis 30 mesurés. Chaque colonne de mesure donne la médiane locale selon E02. C’est une comparaison des ouvertures et de la préparation. Les phases tardives sont échantillonnées séparément.

```csv
n,voies,socles,prep_calls,prep_sim_us,prep_vue_us,prep_frame_us,v1_calls,v1_sim_us,v1_vue_us,v1_frame_us
1,1,15,317,18,219,6766,415,133,269,8583
2,1,16,327,19,236,7280,423,127,284,7017
3,2,30,351,18,244,6244,400,137,343,8252
4,2,30,442,20,261,8109,502,135,302,8210
5,3,45,366,20,279,6093,446,153,344,7398
6,1,18,318,19,237,5846,416,140,293,6895
7,2,30,347,20,256,5839,425,143,306,7884
8,2,30,442,21,279,7740,502,140,300,8966
9,3,45,364,15,230,5548,448,163,328,8933
10,3,45,549,17,259,9215,593,140,306,9986
11,2,30,313,16,226,5733,375,133,287,6226
12,2,30,222,16,220,4700,300,117,270,5351
13,3,45,330,17,242,5926,390,124,294,6140
14,3,45,421,16,235,5739,463,131,315,7322
15,3,45,241,16,268,3860,321,126,297,5525
16,2,30,286,20,266,5570,365,129,282,6471
17,2,30,377,16,229,6445,433,116,294,7449
18,3,45,392,19,276,6499,454,132,307,8971
19,3,45,484,18,278,7579,474,149,348,8456
20,4,60,407,20,288,6621,407,138,396,7379
21,2,30,443,20,277,7390,447,157,377,9088
22,3,45,453,21,299,7279,511,143,337,9265
23,3,45,550,20,281,9821,596,185,362,10912
24,3,45,366,23,318,7278,440,122,327,7643
25,4,60,472,22,328,8263,536,152,363,9896
26,3,45,422,17,258,6385,489,141,321,9551
27,3,45,513,18,280,8515,496,142,352,9457
28,4,60,437,19,292,8230,493,112,306,8909
29,4,60,619,18,278,9812,643,141,351,9429
30,4,60,442,19,288,6829,509,138,331,9079
```

80 voies, 1 204 socles. Médianes des médianes de préparation puis d’ouverture, respectivement 399,5 / 447,5 appels, 19 / 138 µs de simulation, 267 / 311 µs de vue, 6693,5 / 8354 µs au total. Carte 29 en tête des appels, carte 23 en tête du temps d’ouverture de vague. Carte 12 à faible nombre d’appels pour le contrôle. `Chemin.illustration_active` est vrai partout, `relief_actif` faux partout, `piste` absent et `lits` vide. Les cartes 3 et 26 référencent un relief précalculé inactif. Aucune extension de fond active en cadrage initial 16:9. Une nouvelle génération globale des chemins ou du relief aurait peu de prise sur les coûts observés.

### E05 · Appels par plan de combat

`calques.gd` laisse le jeu figé et masque une catégorie à la fois. Chaque delta est la différence avec la scène entière, après 3 cycles. Les groupes s’emboîtent, le regroupement du moteur peut changer avec l’ordre. Ne pas additionner. `particules` masque les enfants `_portails` et laisse le shader du parent. `rangs` est inclus dans `acteurs`. La scène `pleine` est un instant différent de E02.

```csv
cas,appels,delta_particules,delta_acces,delta_brise,delta_decor,delta_socles,delta_portee,delta_acteurs,delta_rangs,delta_effets,delta_hud
prep1,317,83,87,128,131,1,0,0,0,1,96
prep12,222,94,99,1,6,1,18,0,0,1,96
prep23,550,249,257,128,136,1,54,0,0,1,100
prep29,619,332,342,96,102,1,72,0,0,1,100
prep30,442,188,196,96,104,1,36,0,0,1,103
pleine,913,332,342,96,104,1,1,213,60,69,182
```

`portail.gd#_draw` alterne halos, cercles anticrénelés et étoiles, avec 2 éclats, 11 poussières et 17 braises par portail ouvert. `brise.gd` utilise un générateur déterministe et plusieurs primitives par particule selon l’ambiance. Prioriser ces plans avant les socles vides, déjà très bien regroupés. `portee.gd` calcule les passages par échantillons de 4 unités quand l’index ou le rayon change. Son cercle animé demande un arc par segment d’environ 25 unités.

### E06 · Rang V et erreur graphique reproductible

`armes.gd` recommence la carte 30, force la vague 15, vitesse ×5. Dans `tN-S-C`, N tours régulièrement réparties avec 9 modèles cycliques, S=0 pour rang III, S=1 pour rang V avec spécialisations alternées et modules M005/M103, C=1 pour sélection du socle 0. 105 cycles de chauffe puis 180 mesurés dans E02. Stress artificiel qui isole la densité d’effets. Les ennemis survivent moins longtemps au rang V.

- `t15-1-0` et `t15-1-1` finissent avec 12 éliminations et 6 ennemis, 1 250 puis 1 497 appels. Dans le second cas, HUD et Portee ont chacun 180 redraws. Le delta inclut tout le changement de sélection.
- `armes.gd` déclenche 25 erreurs Godot de triangulation durant le cas à 30 tours et 95 à 60 tours. Les deux séries temporelles concernées incluent le coût de journalisation. Chemin unique observé, `scripts/presentation/map/effets.gd:294` → `scripts/presentation/vfx/abilities.gd:156` → `scripts/presentation/vfx/specialization.gd:48`. Message exact `ERROR: Invalid polygon data, triangulation failed.`
- `details.gd` rejoue uniquement les 60 tours. Il reproduit 95 erreurs et 95 résultats vides de `Geometry2D.triangulate_polygon` sur les mêmes étoiles de 8 sommets. Cas `carpet`, centre de détonation (5518.069, 2371.502), rayon de détonation 155,76, f≈0,97701149, rayon d’étoile 0,321839, 9 échecs sur 15. Autre cas `carpet` à (5666.076, 2409.944), f≈0,94827586, rayon d’étoile 0,724138, 5 sur 15. `magnet` à (647.9286, 1817.158), rayon de détonation 200, f≈0,97701149, 2 sur 15. Les tailles ne sont pas nulles. L’hypothèse numérique est une perte de précision liée à la taille et à la position. Le test après correction doit vérifier les dessins réels.
- En fin de cette sonde, image figée à 2 850 appels. Retirer seulement `_specialisation` du dessin de chaque acteur et conserver tous les états du domaine ramène à 1 643 appels (−1 207, soit −42,4 %). Sans étoiles de rang et d’harmonie 2 730, sans acteurs 1 383, sans Effets 2 256, restauration 2 850. Les emblèmes et arcs animés de `SpecializationFX.aura` sont un coût majeur même avec très peu d’ennemis. Garder leur information visuelle.

### E07 · Domaine seul à vitesse ×5

`simulation.gd` en mode headless, carte 30 vague 15, session sans vue ni écouteurs de présentation sur le jeu chronométré. N tours comme E06, 720 appels à `advance(STEP)`, chaque appel couvre cinq pas, 60 secondes de temps simulé. Colonnes de durée par appel en µs sans instrumentation. Les trois dernières colonnes sont des cumuls d’un **second** passage instrumenté en µs, temps inclusifs. Les résultats vie, éliminations et or concordent entre les deux passages de chaque cas.

```csv
tours,rang,vie,elimines,or,mobs_p50,mobs_max,advance_p50_us,advance_p95_us,advance_p99_us,chrono_total_us,chrono_resolve_us,chrono_activate_us
15,3,5,13,93704,11,21,2094,4678,8436,1433977,1007029,871262
30,3,6,14,87510,11,22,3132,5666,7302,2628782,2120039,1903480
60,3,12,33,74776,6,18,3340,8169,8804,3819508,3358457,3027830
15,5,11,33,85716,7,15,1461,2859,3507,1194742,877020,717467
30,5,12,45,71728,4,13,1858,4190,4552,1668248,1376755,1147594
60,5,12,51,42826,1,6,1767,4008,4658,1568492,1413462,1134157
```

Au rang III, `Combat._activate` et ce qu’il appelle prennent environ 61 / 72 / 79 % du passage instrumenté. La boucle examine potentiellement tours × ennemis à chaque pas, jusqu’à 300 pas par seconde réelle à ×5 si le jeu suit la cadence. Le rayon tient compte de la ville, des modules et de la spécialisation. `GroundPath.distance` travaille sur (dx, dy / y_scale). Les temps instrumentés varient avec la charge système. Mesurer les sous-blocs avant d’attribuer ce pourcentage au seul test de portée.

### E08 · Pointes et changements d’état

- Premier `OPEN 1` du banc, `load + instantiate` 4114,566 ms puis initialisation comprenant `add_child` 42,361 ms. Le premier appel inclut les dépendances, le code et la session. `OPEN 30` après libération du niveau 1 dans le même processus, 485,082 puis 19,817 ms. Ni démarrage complet mesuré ni garantie de cache disque froid. `Luma.campaign` remplit une fois son catalogue en parcourant les niveaux et leurs espèces.
- `POSE` chronomètre seulement le premier `j.actualiser` juste après pose et deux améliorations, sans rendre entre les poses. Coûts des 9 premiers modèles en µs dans l’ordre du catalogue, `[14453,15933,13321,13616,12373,13336,16980,13823,18487]`. Deuxième série `[349,327,300,317,442,460,347,353,355]`. `TowerSkin.combat_rig` appelle `load(rig_path())`. La part exacte du chargement par rapport à la création des acteurs demande une mesure distincte.
- `ENTER atlas` chronomètre `session.menu("atlas")`, 285,262 ms sur la carte 1 et 152,558 ms sur la 30. L’appel inclut la configuration synchronisée par signaux, sans écriture de profil ni attente du rendu. Avant atlas1, 960 Mio et 190 nœuds en pause. Après fermeture, 1145 Mio et 495 nœuds, soit +185 Mio et +305 nœuds. Rétention observée sur un aller-retour, fuite non établie.
- `MapAtlas._page` peut demander immédiatement une scène, `add_map` conserve un MapView, une Simulation et un SubViewport de 832×468 en UPDATE_ONCE par page. Trois cartes visibles, préparation des voisines déjà en partie asynchrone, éviction existante des pages éloignées. `_instancier_niveau` et le drainage de `_apercus_en_charge` à la sortie peuvent attendre une ressource. Budget théorique pour 30 bases RGBA8 sans mipmaps ≈ 44,56 Mio bruts, avant compression, variantes et empaquetage.
- `SAVE` sur la carte 30, 60 tours III, 12 ennemis, fichier isolé de 53 865 octets. 1 écriture d’amorçage puis 30 répétitions. `RunSnapshot.capture` seule p50/p95/max = 0,389 / 0,601 / 0,606 ms. `Preferences.save` avec sa propre capture, lecture de la configuration, fichier temporaire et renommage = 3,559 / 4,632 / 4,708 ms. Ne pas additionner. `Niveau._process` lance en vague un enregistrement toutes les 5 s écoulées, en plus de ceux des événements et du cycle de vie. Risque de saccades ponctuelles, priorité secondaire pour la chauffe continue.

### E09 · Ville et données à produire hors jeu

`ville.gd` et `points.gd` de l’annexe. Profil débloqué, combat et ciel étendu masqués, attente de fin de travail des textures et mécanismes, traitement figé. La sonde réémet les commandes de la carte. Chacune retire un groupe indépendamment. Deux images de référence à 1494 appels dans chaque expérience.

```csv
groupe,quantite_retiree,appels_restants,delta
habitants_pilote,57,1074,420
batiments,44,1182,312
sol,5,1323,171
autres_commandes,57,1398,96
pointilles,159,1176,318
ciel,1,1379,115
navettes,1,1481,13
```

Le sol inclut son animation, les bâtiments peuvent inclure des mécanismes. Les 159 points statiques sont 159 `draw_circle` anticrénelés. Leurs positions sont déjà précalculées. Les habitants sont assemblés à partir de plusieurs textures. La ville teste déjà l’intersection des éléments avec la vue. La réduction des appels et la réduction du temps total doivent être mesurées séparément.

- Reconstruction expérimentale en série des mécanismes visibles avec `Mecanisme.preparer`, 59 pièces pour 22 363 216 octets d’images et 189,503 ms cumulés. C’est le coût d’un calcul de sonde. Le jeu le répartit déjà en tâche de fond et limite la création de textures par trame. Masquer l’archipel peut vider `_actifs` et `_file`.
- `_opaque` sur les 96 clés sans masque restées à tester, p50 294 µs, p95 528 µs, max 775 µs, 2 450 400 positions binaires, soit environ 0,29 Mio si compactées à 1 bit par position. Ce lot ne représente pas un seul clic. Les masques de mécanismes mobiles sont distincts.
- `ville/archipel/textures.bin` contient déjà 61 049 465 octets au format LUM1, index par bloc ZSTD. `preparer_textures.gd` prépare base, #hd, portraits, sols et tuiles. `textures.gd#lire` reconstruit les mipmaps manquants des tuiles et décompresse le bloc HD avant de retirer le premier niveau pour #mi. `illustrations.gd` répartit le détail en lots de 1 800 000 pixels avec budget de 1 800 µs et cache de 26 000 000 pixels. Les bases restent accessibles de façon synchrone.
- Tout artefact dérivé doit avoir un générateur reproductible, une clé de version basée sur sources, options, tailles et ordre, un contrôle des fichiers périmés et une vérification d’inclusion dans l’export. Comptabiliser l’écart d’installation sur les fichiers distribués. Garder les données volumineuses sur disque et charger les variantes utiles. Éviter les suites de grandes images précalculées quand une petite texture amortit le même travail.

### E10 · Textures déjà référencées en préparation

Inventaire `ResourceLoader.has_cached` des `Texture2D` sous `res://assets` au premier niveau de `campagne.gd` avant visite des menus. `texture_cost.py` lit les fichiers d’import locaux. 373 textures, 94,54 Mio de fichiers importés, équivalent théorique 822,67 Mio en RGBA8, facteur 4/3 si génération des mipmaps. Le moniteur vidéo du banc affiche 891 Mio. Ces trois mesures couvrent des périmètres différents, sans équivalence directe avec la RAM physique ni la taille d’une installation.

```csv
famille,n,rgba8_equivalent_mio,imports_mio
boutique,76,363.4,56.8
recherche,131,221.0,10.3
atlas,14,91.2,6.1
succes,10,37.4,5.2
skins,9,34.0,5.4
hud,33,31.0,0.4
pilotes,25,18.5,6.8
racine,14,17.1,1.3
bestiaire,61,9.2,2.2
```

`boutique/nuees` représente 141,32 Mio à l’intérieur de boutique. `assets/recherche/hud/planet-icone.svg` fait 2880×2112, environ 30,9 Mio théoriques. `ShopArt.PORTRAITS` référence 30 portraits, alors que `retain_portraits` borne d’autres ressources de tours. `factory_list.gd` récupère une image de texture, la redimensionne et conserve les icônes verrouillées créées. Vérifier l’usage commun avec le HUD, les transitions et les skins avant d’extraire une dépendance. Utiliser des chargements différés avec anticipation uniquement si l’on évite de reporter la latence au premier clic.

### E11 · Résolution, backend, effets plein écran et son

`ab.gd`, même contenu logique 16:9 et 100 cycles après 42 de chauffe par résolution. Total médian en µs dans l’ordre réel des passages.

```csv
largeur,hauteur,prep_us,pause_us,prep_appels,pause_appels
1920,1080,6556,3437,317,336
3840,2160,7058,5868,317,336
2560,1440,6273,3632,317,336
1920,1080,5859,3351,317,336
```

Le poids des pixels est surtout visible en pause dans cette série. `ScreenTransition._snapshot` utilise déjà une capture GPU UPDATE_ONCE. `_filtered_frame` sert pendant l’animation, `_veil` peut rester visible à profondeur positive et `pause_filter.gdshader` lit `hint_screen_texture`. `ExtendedSky.refresh` évite déjà le fond quand le terrain couvre le cadre. Mesurer aussi arrivée, panoramique et format très large.

Une exécution exploratoire de `banc.gd` avec `--rendering-method mobile --rendering-driver metal` donne les résultats suivants, même machine et mêmes scénarios. Vérifier le backend annoncé au démarrage.

```csv
cas,gl_p50_us,metal_p50_us,gl_p95_us,metal_p95_us,gl_video_mio,metal_video_mio
prep,5379,6964,10000,10919,891,1007
city,20756,17960,26035,23272,960,1097
pause1,3557,1429,6963,4178,960,1101
vague15x5,21693,17865,35048,26725,961,1161
```

Les résultats divergent selon la scène. Mesure initiale unique, aucune comparaison de fidélité entre moteurs et aucun export macOS testé. `export_presets.cfg` ne contient qu’un preset Linux pour cette révision. Conserver le backend en attendant T17.

Audio, inspection statique uniquement. `combat_audio.gd` limite déjà les voix à 14 et le débit des tirs à 10/s avec réserve de salve. `audio.gd` charge les morceaux par thème et gère la pause et la coupure de son. Les séquences avec pilote Dummy ne permettent aucune estimation de la charge du périphérique audio réel.

### E12 · État initial des tests avant implémentation

`godot --headless --import` terminé sans erreur. Vérifications via `tests/verifier.sh` sur cette révision. Après le premier arrêt sur échec, les scénarios restants ont été exécutés séparément.

```json
{"ok":["partie","transitions","vie_ville","reprise","ciblage","specialisations_combat","skip_story"],"echecs":{"portail":{"erreurs":76,"repartition":{"longueur_de_route":53,"majorite_socles_dedies":19,"deux_passages_luciole":4},"sha256_lignes_error_triees":"2ec2f93bbeacd98b3543eff30513a87d67d49adea3e6e1c06aed5c418c8de5cc"},"atlas":{"erreurs":53,"repartition":{"centrage":14,"choix_niveau":14,"acces_et_solde":14,"record":11},"sha256_lignes_error_triees":"c3d0228bd0813da58873b92750de8dbe81de3d62558d1ed3a2c2718532258630"}}}
```

`tests/portail.gd#_parcours` signale la longueur minimale de 8000, les socles dédiés et les passages. Aucune erreur rapportée sur la phase animée. `tests/atlas.gd#_jouer` lignes 192 à 200, premier cas signalé lors du passage vers le niveau 17 puis échecs en chaîne. Cause fonctionnelle à isoler, sans déduire qu’il faut déplacer des routes ou modifier la progression. Les erreurs E06 sont indépendantes de ces tests et demandent le rendu graphique.

```sh
mkdir -p build/etat-initial
for test in partie transitions vie_ville reprise ciblage specialisations_combat skip_story portail atlas
do
  if tests/verifier.sh "$test" >"build/etat-initial/$test.log" 2>&1
  then
    echo "$test OK"
  else
    echo "$test en échec"
    grep '^ERROR:' "build/etat-initial/$test.log" | LC_ALL=C sort | shasum -a 256
  fi
done
```

Conserver le détail des sorties initiales et produire les sorties après dans un autre dossier. Comparer les lignes avec `diff -u`. Un total identique d’erreurs ne garantit pas les mêmes causes. Relancer aussi chaque test de tâche absent de cette liste avant son lot pour obtenir son état de référence.

## Reproduction et contrôle final

1. Depuis la racine, vérifier `git status --short` et `git rev-parse HEAD`, importer. Extraire les fichiers du bloc Sondes dans un dossier de travail ignoré neuf. Le script ci-dessous écrit uniquement dans `build/audit-performance` et crée `build/.gdignore` si nécessaire. Sur répétition, réutiliser les scripts extraits, changer le dossier de journaux et conserver le CSV et le JSON de chaque passage. Les noms de sondes sont des scripts de test internes, certains accèdent à des champs privés. Les adapter explicitement si une interface a évolué.
2. Exécuter un processus à la fois. Pour les mesures physiques, garder la fenêtre visible, le même affichage et les mêmes applications ouvertes. Pour l’Atelier, mesurer un processus de test distinct. `regarder.py` utilise `ps` de macOS. L’observation auxiliaire de l’utilisation GPU globale a été retirée de la version embarquée. La sonde de cadence force ses propres plafonds. Après T01, ajouter des passages passifs en Auto, Fluidité et Économie d’énergie, sans écriture de `Engine.max_fps` ou `OS.low_processor_usage_mode` par la sonde. Enregistrer mode préféré, Hz, taille rendue, état, plafond appliqué, FPS réels, p95 et raison des bascules. Exécuter également un passage passif propre à l’Atelier après T02.
3. Exécuter les essais de rendu contrôlé avec une session graphique, sans headless. Examiner le journal même avec code de sortie zéro. La série `armes` puis `details` contient les erreurs attendues de E06 sur la référence. Vérifier que les fichiers se terminent par les derniers marqueurs prévus. La sonde headless `simulation` fonctionne indépendamment du rendu.
4. Rejouer les tests des tâches. Avec un affichage disponible, exécuter `godot --fixed-fps 60 --script res://tests/support/captures_hud.gd -- build/avant` puis le même scénario sous `build/apres` et `diff -qr build/avant build/apres`. Vérifier aussi les transitions et inversions non couvertes, largeurs 1920, 2560 et 5120, densité et zoom, branches de navigation depuis défaite, pause, jeu et ville. Pour une optimisation invisible, viser des pixels identiques sur les scènes figées. Pour un remplacement de primitives, documenter les écarts et valider netteté, recouvrements et mouvement à plusieurs phases.
5. Validation thermique proposée après correctifs, deux sessions d’au moins 15 minutes par mode, en alternant l’ordre et en revenant à un état de départ comparable. Fixer alimentation, affichage, charge externe, profil, séquence d’actions et durée. Inclure préparation, combat ×1 et ×5, ville, menus, pause et perte de focus, puis une vague avec `run_in_background` activé. Journaliser les intervalles réels, la progression, la part des images dépassant le budget du plafond actif, les pics > 33 et > 50 ms en jeu, le CPU du processus et, si disponibles, temps GPU, énergie et pression thermique via les outils macOS. Consigner ce qui manque. Ne conclure à une réduction de chauffe mesurée qu’avec des indicateurs thermiques comparables.

### Extraction

```sh
godot --headless --import
python3 - <<'PY'
from pathlib import Path
import json,re
doc = Path("AUDIT_PERFORMANCES.md").read_text()
jobs = [json.loads(row) for row in doc.split("```jsonl\n",1)[1].split("\n```",1)[0].splitlines()]
pat = r"^###\x20probe ([a-z_]+\.(?:gd|py))\n\n```[a-z]+\n(.*?)^```$"
files = dict(re.findall(pat,doc,re.M|re.S))
assert len(jobs)==20 and len(files)==14, (len(jobs),len(files))
settings = next(t["reglage"] for t in jobs if t["id"]=="T01")
assert settings["defaut"]=="auto" and settings["priorite_choix_manuel"]
assert [(m["id"],m["jeu_max_fps"],m["adaptation_combat"]) for m in settings["modes"]] == [
    ("auto",120,True), ("fluidite",120,False), ("eco",60,False)]
assert (settings["menus_max_fps"],settings["pause_inactive_max_fps"])==(60,15)
d = Path("build/audit-performance")
d.mkdir(parents=True,exist_ok=False)
if not (d.parent/".gdignore").exists():
    (d.parent/".gdignore").touch()
for name,source in files.items():
    (d/name).write_text(source)
(d/"taches.json").write_text(json.dumps(jobs,indent=2,ensure_ascii=False))
print(d,sorted(files))
PY
```

### Exécution

```sh
set -eu
d=build/audit-performance
logs="$d/reference"
mkdir "$logs"
python3 "$d/regarder.py" > "$logs/fenetre.log" 2>&1 || echo "Mesure fenêtre à reprendre"
python3 "$d/regarder.py" atelier > "$logs/atelier.log" 2>&1 || echo "Mesure Atelier à reprendre"
godot --headless --script "res://$d/simulation.gd" > "$logs/simulation.log" 2>&1
for probe in banc campagne calques ab ville points armes details metal
do
  script="$probe"
  set --
  if [ "$probe" = metal ]
  then
    script=banc
    set -- --rendering-method mobile --rendering-driver metal
  fi
  godot --audio-driver Dummy --fixed-fps 60 --disable-vsync --disable-render-loop "$@" \
    --script "res://$d/$script.gd" > "$logs/$probe.log" 2>&1
  if grep -q 'ERROR:' "$logs/$probe.log"
  then
    grep 'ERROR:' "$logs/$probe.log" | sort | uniq -c
  fi
done
python3 "$d/texture_cost.py" > "$logs/textures.txt"
cp "$d/textures.json" "$logs/textures.json"
python3 "$d/lecture.py" "$logs" campagne banc ab armes metal > "$logs/resume.txt"
grep -nE 'ERROR:|WARNING:' "$logs"/*.log || true
```

Sur une cible sans Metal, omettre `metal`. Pour une mesure sans fenêtre, exécuter uniquement `simulation.gd` en mode headless. Pour vérifier le domaine, ajouter `tests/isolation.sh`. Le lancement graphique d’une sonde peut ouvrir une fenêtre. `banc.gd#sauvegarde` utilise un nom de profil temporaire distinct et le supprime après écriture.

### Lecture des sorties

- `FIN` donne taille, plafond imposé, focus, menu, progression, cycles, rendus, cycles/s, p50/p95/p99 d’intervalle en ms, moyenne des appels du processus et mémoire vidéo en Mio. `CPU%` suit chaque fenêtre de mesure. Vérifier 8 séquences pour le jeu, 5 pour l’outil.
- `BENCH` donne modal, état, vague, éliminations, vie, tours, médiane et dernier nombre d’ennemis, pic d’effets, stats simulation/vue/total, médiane appels, vidéo, nœuds, dessins, visibilité carte/ville/transition. `stats` = [p50,p95,p99,max] en µs pour les durées. `lecture.py` régénère `campagne.csv` dans le dossier des journaux, et imprime pour les autres séries nom, sim p50, vue p50, total p50, total p95, appels et vidéo. Les noms répétés dans `banc` sont imprimés dans l’ordre des cartes 1 puis 30.
- Vérifier `BENCH atlas` final dans banc et metal, `BENCH c30` dans campagne, `COUT pleine` dans calques, `BENCH skins-sans-archipel` dans ab, `MASQUES` dans ville, dernier `PLANS` dans points, `BENCH t60-1-0` dans armes, dernier `ISO` dans details, 12 lignes `DOM` dans simulation. Les cas POLY ont une sortie de type Vector2, à traiter comme journal texte. Le registre de tâches en tête est du JSONL strict.

## Sondes

Annexe extractible isolée du jeu. Chemins et collecte des journaux adaptés pour le rejeu depuis le rapport. Vérification effectuée sur les sources extraites, avec contrôle syntaxique de 11 GDScript et 3 Python, régénération du CSV des 30 cartes et rejeu des 12 passages de simulation. Les durées varient, les valeurs de vie, éliminations et or ont été reproduites. La matrice graphique de référence provient des sondes initiales.

### probe banc.gd

```gdscript
extends SceneTree
var v = SubViewport.new()
var j
var s: GameSession
var g: Simulation
var redraw = {}
const DT = 1.0/60
func _initialize():
	run.call_deferred()

func ouvrir(n):
	var t = Time.get_ticks_usec()
	j = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
	var t1 = Time.get_ticks_usec()
	j.preferences = false
	s = j.session
	s.profile.prologue = "complete"
	s.profile.wallet = GoldWallet.new(100000)
	s.city.unlock_all()
	s.skip_story = true
	s.sound = false
	s.run_in_background = true
	v.add_child(j)
	g = s.game
	j.set_process(false)
	j.set_process_input(false)
	for o in [j.carte.effets, j.hud, j.hud.towers, j.hud.city.carte, j.hud.shop,j.carte.portee]:
		o.draw.connect(compter.bind(o.name))
	print("OPEN ",n," ",[(t1-t)/1000.,(Time.get_ticks_usec()-t1)/1000.,v.size,g.towers.size()])

func compter(id):
	redraw[id] = 1+redraw.get(id,0)

func stats(a):
	a.sort()
	return [a[a.size()/2],a[ceili(.95*a.size())-1],a[ceili(.99*a.size())-1],a.back()]

func bench(label,attente=75,n=180):
	var sim = []
	var vue = []
	var total = []
	var calls = []
	var mobs = []
	var fx = []
	for i in range(-attente,n):
		if i == 0: redraw.clear()
		var t = Time.get_ticks_usec()
		if not s.modal: j.hud.notices.advance(DT)
		s.advance(DT)
		var t1 = Time.get_ticks_usec()
		j.actualiser(DT)
		if s.modal == "atlas": j._preparer_voisines()
		var t2 = Time.get_ticks_usec()
		await frame()
		if i < 0: continue
		total.append(Time.get_ticks_usec()-t)
		sim.append(t1-t)
		vue.append(t2-t1)
		calls.append(int(v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)))
		mobs.append(g.mobs.size())
		fx.append(j.carte.effets.actifs.size())
	print("BENCH ",label," ",[s.modal,g.state,g.wave,g.defeated,g.life,g.towers.size()-g.towers.count(null),stats(mobs)[0],mobs.back(),fx.max(), stats(sim),stats(vue),stats(total),stats(calls)[0],roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576),get_node_count(),redraw,j.carte.visible,j.hud.city.visible,j._transition.visible if j._transition else false])

func occlusion(label):
	# A/B de pixels sur une scène temporairement figée uniquement.
	j.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 4: await frame()
	var avant = v.get_texture().get_image().get_data()
	var base = v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	j.carte.hide()
	j._extended_sky.hide()
	for i in 4: await frame()
	var identique = avant == v.get_texture().get_image().get_data()
	var appels = v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var ville = j.hud.city.visible
	if ville and s.modal != "city": j.hud.city.hide()
	for i in 4: await frame()
	print("MASQUE ",label," ",[base,identique,appels,avant == v.get_texture().get_image().get_data(), v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	j.hud.city.visible = ville
	j.carte.show()
	j._extended_sky.show()
	j.process_mode = Node.PROCESS_MODE_INHERIT

func sauvegarde():
	var nom = "user://perf_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	var stockage = Preferences.new(nom)
	var temps = []
	var capture = []
	for i in 31:
		var t = Time.get_ticks_usec()
		var dump = Preferences.RunSnapshot.capture(s)
		var t1 = Time.get_ticks_usec()
		var ok = stockage.save(s,g.level.id)
		if ok != OK or dump.is_empty(): push_error("Écriture")
		if i:
			capture.append(t1-t)
			temps.append(Time.get_ticks_usec()-t1)
	print("SAVE ",[g.mobs.size(),FileAccess.get_file_as_bytes(nom).size(),stats(capture),stats(temps)])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(nom))

func menu(label):
	var t = Time.get_ticks_usec()
	s.menu(label)
	print("ENTER ",label," ",(Time.get_ticks_usec()-t)*.001)
	await bench(label,120)
	if j._transition: await occlusion(label)

func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(1)
	await bench("prep")
	if j._transition: print("PIXELS ",v.get_texture().get_image().get_size())
	await menu("city")
	await menu("tech")
	s.back()
	await bench("retour_ville",35,30)
	await menu("skins")
	s.back()
	await bench("retour_nuees",85,30)
	s.back()
	await bench("retour_carte",85,30)
	g.build(0,"luciole")
	s.launch()
	await bench("vague1",360)
	await menu("pause")
	await menu("achievements")
	s.back()
	await bench("retour_pause",35,30)
	await menu("atlas")
	s.back()
	await bench("apres_atlas",35,30)
	j.free()
	await frame()
	ouvrir(30)
	var pose = []
	for i in g.towers.size():
		var id = g.catalog[i%g.catalog.size()].id
		if g.is_broken(i): g.repair(i)
		elif not g.towers[i]: g.build(i,id)
		for k in 2: g.improve(i)
		var t = Time.get_ticks_usec()
		j.actualiser(DT)
		pose.append([id,Time.get_ticks_usec()-t])
	print("POSE ",pose)
	await bench("prep30",90)
	g.wave = 14
	s.launch()
	await bench("vague15",360,240)
	s.speed = 5
	await bench("vague15x5",0,300)
	sauvegarde()
	await menu("pause")
	await menu("atlas")
	j.free()
	quit()

func frame():
	await process_frame
	RenderingServer.force_draw(false)
```

### probe campagne.gd

```gdscript
extends "res://build/audit-performance/banc.gd"

func inventaire(dossier, liste):
	for id in ResourceLoader.list_directory(dossier):
		var path = dossier.path_join(id)
		if id.ends_with("/"):
			inventaire(path,liste)
		elif ResourceLoader.has_cached(path):
			var res = load(path)
			if res is Texture2D:
				liste.append([path,res.get_width(),res.get_height()])

func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	for n in range(1,31):
		ouvrir(n)
		var c = j.carte.get_node("Chemin")
		print("TERRAIN ",[n,g.board.routes.size(),c.illustration_active,c.relief_actif,c.relief_precalcule!=null,c.lits.size(),c.piste!=null,c.piste_encaissee,j._extended_sky.has_background()])
		await bench("p%d" % n,12,30)
		if n == 1:
			var liste = []
			inventaire("res://assets",liste)
			var f = FileAccess.open("res://build/audit-performance/textures.json",FileAccess.WRITE)
			f.store_string(JSON.stringify(liste))
			f.close()
		if not g.build(0,"luciole"): push_error("Luciole %d" % n)
		s.launch()
		for i in 480: s.advance(DT)
		await bench("c%d" % n,12,30)
		j.free()
		await frame()
		await frame()
	quit()
```

### probe calques.gd

```gdscript
extends "res://build/audit-performance/banc.gd"

func appels():
	for i in 3: await frame()
	return v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)

func cout(nom):
	var appel = await appels()
	var diff = {}
	for cle in ["Decor/Brise","Decor","Acces","Socles","Acteurs","Effets","Portee","HUD","particules","rangs"]:
		var listes = []
		match cle:
			"HUD": listes.append(j.hud)
			"particules": listes = j.carte._portails
			"rangs":
				for o in j.carte._tours:
					if o and o.rang.visible: listes.append(o.rang)
			_:
				if j.carte.has_node(cle): listes.append(j.carte.get_node(cle))
		for o in listes: o.hide()
		diff[cle] = appel - await appels()
		for o in listes: o.show()
	print("COUT ",nom," ",appel," ",diff)

func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	for n in [1,12,23,29,30]:
		ouvrir(n)
		await bench(str(n),60,15)
		j.process_mode = Node.PROCESS_MODE_DISABLED
		await cout("prep"+str(n))
		if n==30:
			j.process_mode = Node.PROCESS_MODE_INHERIT
			for i in g.towers.size():
				g.build(i,g.catalog[i%9].id)
				for k in 2: g.improve(i)
			g.wave = 14
			s.launch()
			s.speed = 5
			await bench("charge",145,150)
			j.process_mode = Node.PROCESS_MODE_DISABLED
			await cout("pleine")
		j.free()
		await frame()
	quit()
```

### probe ab.gd

```gdscript
extends "res://build/audit-performance/banc.gd"

func format_fixe(x,y):
	v.size = Vector2i(x,y)
	v.size_2d_override = Vector2i(1920,1080)
	v.size_2d_override_stretch = true
	await frame()

func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(1)
	for etat in ["actif","pause"]:
		if etat=="pause": s.menu("pause")
		for largeur in [1920,3840,2560,1920]:
			await format_fixe(largeur,largeur*9/16)
			await bench(etat+str(largeur),42,100)
	s.back()
	await bench("retour",42,20)
	s.menu("city")
	await bench("city",160,120)
	j.carte.hide()
	j._extended_sky.hide()
	await bench("city-sans-plateau",16,120)
	s.menu("tech")
	await bench("tech",75,90)
	j.hud.city._map_layer.hide()
	await bench("tech-sans-archipel",20,90)
	j.hud.city._map_layer.show()
	s.back()
	await bench("retour",75,15)
	s.menu("skins")
	await bench("skins",105,90)
	j.hud.city._map_layer.hide()
	await bench("skins-sans-archipel",20,90)
	j.free()
	quit()
```

### probe armes.gd

```gdscript
extends "res://build/audit-performance/banc.gd"
func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(30)
	for param in [[15,false,false],[15,true,false],[15,true,true],[30,true,false],[60,true,false]]:
		j.recommencer()
		g = s.game
		s.wallet.balance = 100000
		var n = param[0]
		var spec = param[1]
		for d in g.catalog:
			if spec:
				if not g.equip_module(d.id,0,"M005"): push_error("Équipement "+d.id)
				if not g.equip_module(d.id,1,"M103"): push_error("Harmonie "+d.id)
		for k in n:
			var i = k*g.towers.size()/n
			if not g.build(i,g.catalog[k%9].id): push_error("Pose %d" % i)
			for p in (4 if spec else 2):
				var choices = g.towers[i].specialization_choices
				if not g.improve(i,choices[k%2] if choices else ""): push_error("Rang %d" % p)
		g.wave = 14
		s.launch()
		s.speed = 5
		if param[2]: s.select_slot(0)
		await bench("t%d-%d-%d" % [n,int(spec),int(param[2])],105,180)
		if spec: s.city.research.equipment.clear()
	j.free()
	quit()
```

### probe details.gd

```gdscript
extends "res://build/audit-performance/banc.gd"
func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(30)
	for param in [[60,true,false]]:
		j.recommencer()
		g = s.game
		s.wallet.balance = 100000
		var n = param[0]
		var spec = param[1]
		for d in g.catalog:
			if spec:
				if not g.equip_module(d.id,0,"M005"): push_error("Équipement "+d.id)
				if not g.equip_module(d.id,1,"M103"): push_error("Harmonie "+d.id)
		for k in n:
			var i = k*g.towers.size()/n
			if not g.build(i,g.catalog[k%9].id): push_error("Pose %d" % i)
			for p in (4 if spec else 2):
				var choices = g.towers[i].specialization_choices
				if not g.improve(i,choices[k%2] if choices else ""): push_error("Rang %d" % p)
		g.wave = 14
		s.launch()
		s.speed = 5
		if param[2]: s.select_slot(0)
		var temps=[]
		for i in 285:
			s.advance(DT)
			var t=Time.get_ticks_usec()
			j.actualiser(DT)
			if i>=105: temps.append(Time.get_ticks_usec()-t)
			for fx in j.carte.effets.actifs:
				if fx.nom!="detonation": continue
				var f=clampf((g.time-fx.debut)/fx.vie,0.,1.)
				var u=1.-f
				var r=fx.rayon*(1.-pow(u,4))
				var erreurs=0
				for k in 15:
					var d=Vector2.from_angle(k*2.4)*Vector2(1,.8)
					var q=fx.p+d*r*(.57+.46*fposmod(k*.618,1))-Vector2(0,40*f)
					var poly=PackedVector2Array()
					for h in 8:
						poly.append(q+Vector2.from_angle(h*PI/4)*(14*u)*(.32 if h%2 else 1.))
					if Geometry2D.triangulate_polygon(poly).is_empty(): erreurs+=1
				if erreurs: print("POLY ",[i,fx.valeur,fx.p,fx.rayon,f,14*u,erreurs])
			await frame()
		print("VUE ",stats(temps))
		j.process_mode=Node.PROCESS_MODE_DISABLED
		var tours=j.carte._tours
		var choix=tours.map(func(o): return o._specialisation)
		for cas in ["tout","sans_aura","sans_etoiles","sans_acteurs","sans_effets","tout"]:
			for k in tours.size():
				var o=tours[k]
				o._specialisation="" if cas=="sans_aura" else choix[k]
				o.rang.visible=cas!="sans_etoiles"
				o._harmonie.visible=cas!="sans_etoiles"
				o.queue_redraw()
			j.carte.acteurs.visible=cas!="sans_acteurs"
			j.carte.effets.visible=cas!="sans_effets"
			for i in 4: await frame()
			print("ISO ",[cas,v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	j.free()
	quit()
```

### probe ville.gd

```gdscript
extends "res://build/audit-performance/banc.gd"
const M = preload("res://ville/archipel/vie/mecanismes.gd")
func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(1)
	s.menu("city")
	await bench("ville",145,90)
	j.carte.hide()
	j._extended_sky.hide()
	var c = j.hud.city.carte
	var base = c._commandes
	var n = 0
	while (not c.ambiance.mecanismes.pret() or c.pinceau.en_cours()) and n<360:
		await frame()
		n+=1
	print("ATTENTE ",n)
	j.process_mode = Node.PROCESS_MODE_DISABLED
	for cat in ["total","pilote","batiment","sol","reste","total"]:
		var commandes = base.duplicate()
		if cat=="reste":
			commandes = base.filter(func(d): return d.has("pilote") or d.has("batiment") or d.sol)
		elif cat=="sol":
			commandes = base.filter(func(d): return not d.sol)
		elif cat!="total":
			commandes = base.filter(func(d): return not d.has(cat))
		c._commandes = commandes
		var temps = []
		for i in 42:
			c.queue_redraw()
			var t = Time.get_ticks_usec()
			await frame()
			if i>1: temps.append(Time.get_ticks_usec()-t)
		print("VILLE ",[cat,base.size()-commandes.size(),v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),stats(temps)])
	c._commandes = base
	var poids = 0
	var pieces = 0
	var t = Time.get_ticks_usec()
	for d in base:
		if not d.has("batiment") or d.id not in M.FINS: continue
		var m = M.Mecanisme.new(d)
		m.preparer()
		for p in m.couches:
			poids += p.image.get_data_size()
			pieces+=1
	print("DECOUPE ",[pieces,poids,(Time.get_ticks_usec()-t)/1000.])
	var liste = []
	var bits = 0
	for d in base:
		if not d.id or c._masques.has(d.cle) or not c.plan.assets.has(d.cle): continue
		t = Time.get_ticks_usec()
		c._opaque(d.cle,Vector2(.5,.5))
		liste.append(Time.get_ticks_usec()-t)
		var taille = c._masques[d.cle].get_size()
		bits+=taille.x*taille.y
	print("MASQUES ",[liste.size(),stats(liste),bits])
	j.free()
	quit()
```

### probe points.gd

```gdscript
extends "res://build/audit-performance/banc.gd"
const M = preload("res://ville/archipel/vie/mecanismes.gd")
func run():
	root.mode = Window.MODE_MINIMIZED
	v.size = Vector2i(1920,1080)
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	await frame()
	ouvrir(1)
	s.menu("city")
	await bench("ville",145,90)
	j.carte.hide()
	j._extended_sky.hide()
	var c = j.hud.city.carte
	var base = c._commandes
	var n = 0
	while (not c.ambiance.mecanismes.pret() or c.pinceau.en_cours()) and n<360:
		await frame()
		n+=1
	print("ATTENTE ",n)
	j.process_mode = Node.PROCESS_MODE_DISABLED
	var points = c._pointilles
	var ciel = c.draw_sky
	print("POINTS ",[points.size(),ciel])
	for cat in ["total","points","ciel","navettes","total"]:
		c._pointilles = PackedVector2Array() if cat == "points" else points
		c.draw_sky = ciel and cat != "ciel"
		c._navettes.visible = cat != "navettes"
		for i in 4:
			c.queue_redraw()
			await frame()
		print("PLANS ",[cat,v.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	j.free()
	quit()
```

### probe simulation.gd

```gdscript
extends SceneTree
class Chrono extends Combat:
	var resolution := 0
	var activations := 0
	var vents := 0
	func resolve(dt: float, now: float, mobs: Array[MobState], towers: Array[TowerState]) -> void:
		var t = Time.get_ticks_usec()
		super.resolve(dt,now,mobs,towers)
		resolution += Time.get_ticks_usec()-t
	func _activate(tower: TowerState, mobs: Array[MobState], dt: float) -> void:
		var t = Time.get_ticks_usec()
		super._activate(tower,mobs,dt)
		activations += Time.get_ticks_usec()-t
	func apply_wind(mobs: Array[MobState], towers: Array[TowerState]) -> void:
		var t = Time.get_ticks_usec()
		super.apply_wind(mobs,towers)
		vents += Time.get_ticks_usec()-t

func _initialize():
	run.call_deferred()

func quantiles(a):
	a.sort()
	return [a[a.size()/2],a[ceili(.95*a.size())-1],a[ceili(.99*a.size())-1],a.back()]

func cas(level,board,n,spec,chrono):
	var s = Luma.new_session()
	s.profile.prologue = "complete"
	s.profile.wallet = GoldWallet.new(100000)
	s.city.unlock_all()
	s.skip_story = true
	s.configure_destinations(30,[30])
	s.start(level,board)
	var g = s.game
	if chrono: g._combat = Chrono.new(board.route,g.events,board.bounds,board.routes)
	if spec:
		for d in g.catalog:
			if not g.equip_module(d.id,0,"M005"): push_error("Équipement "+d.id)
			if not g.equip_module(d.id,1,"M103"): push_error("Harmonie "+d.id)
	for k in n:
		var i = k*g.towers.size()/n
		if not g.build(i,g.catalog[k%9].id): push_error("Pose %d" % i)
		for p in (4 if spec else 2):
			var choices = g.towers[i].specialization_choices
			if not g.improve(i,choices[k%2] if choices else ""): push_error("Rang %d" % p)
	g.wave = 14
	s.launch()
	s.speed = 5
	var ticks = []
	var mobs = []
	var t0 = Time.get_ticks_usec()
	for i in 720:
		if g.state!="wave" or s.modal!="": break
		var t = Time.get_ticks_usec()
		s.advance(GameSession.STEP)
		ticks.append(Time.get_ticks_usec()-t)
		mobs.append(g.mobs.size())
	var dur = Time.get_ticks_usec()-t0
	print("DOM ",[n,spec,chrono,ticks.size(),snappedf(g.time,.01),g.state,g.life,g.defeated,g.gold,quantiles(mobs),quantiles(ticks),dur, [g._combat.resolution,g._combat.activations,g._combat.vents] if chrono else []])

func run():
	var j = load("res://scenes/niveau_30.tscn").instantiate()
	j.preferences = false
	j.session.skip_story = true
	j.session.sound = false
	root.add_child(j)
	j.set_process(false)
	var b = j.carte.layout()
	for spec in [false,true]:
		for n in [15,30,60]:
			cas(j.level,b,n,spec,false)
			cas(j.level,b,n,spec,true)
	j.free()
	quit()
```

### probe repetition.gd

```gdscript
extends SceneTree
var jeu
func _initialize():
	run.call_deferred()

func mesure(nom, plafond):
	Engine.max_fps = plafond
	for i in 45: await process_frame
	var taille = root.get_texture().get_image().get_size()
	var appels = 0.0
	var dt = []
	var a = jeu.session.game.time
	var images = Engine.get_frames_drawn()
	print("DEBUT ",nom)
	var t = Time.get_ticks_usec()
	var prev = t
	while prev - t < 4000000:
		await process_frame
		var fin = Time.get_ticks_usec()
		dt.append((fin-prev)/1000.0)
		appels += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		prev = fin
	var duree = (prev-t)*1e-6
	dt.sort()
	print("FIN ",nom," ",[taille,plafond,root.has_focus(),jeu.session.modal, snappedf(jeu.session.game.time-a,0.01), dt.size(),Engine.get_frames_drawn()-images,snappedf(dt.size()/duree,0.1),dt[dt.size()/2],dt[ceili(dt.size()*.95)-1],dt[ceili(dt.size()*.99)-1],roundi(appels/dt.size()),roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576)])

func run():
	jeu = load("res://scenes/niveau_01.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	print("DISPLAY ",[root.size,root.current_screen, DisplayServer.screen_get_refresh_rate(root.current_screen),DisplayServer.window_get_vsync_mode(),Engine.max_fps])

	for cap in [60,0,60,0]:
		await mesure("prep"+str(cap),cap)
	suspendre()
	await mesure("pause",60)
	OS.low_processor_usage_mode = true
	await mesure("pauseeco",60)
	OS.low_processor_usage_mode = false
	await mesure("pause15",15)
	await mesure("pause60",60)
	for i in 12: await process_frame
	quit()

func suspendre():
	jeu.session.menu("pause")
```

### probe outil.gd

```gdscript
extends SceneTree
var jeu
func _initialize():
	run.call_deferred()

func mesure(nom, plafond):
	Engine.max_fps = plafond
	for i in 45: await process_frame
	var taille = root.get_texture().get_image().get_size()
	var appels = 0.0
	var dt = []
	var a = 0.
	var images = Engine.get_frames_drawn()
	print("DEBUT ",nom)
	var t = Time.get_ticks_usec()
	var prev = t
	while prev - t < 4000000:
		await process_frame
		var fin = Time.get_ticks_usec()
		dt.append((fin-prev)/1000.0)
		appels += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		prev = fin
	var duree = (prev-t)*1e-6
	dt.sort()
	print("FIN ",nom," ",[taille,plafond,root.has_focus(),"atelier", snappedf(0.0 - a,0.01), dt.size(),Engine.get_frames_drawn()-images,snappedf(dt.size()/duree,0.1),dt[dt.size()/2],dt[ceili(dt.size()*.95)-1],dt[ceili(dt.size()*.99)-1],roundi(appels/dt.size()),roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576)])

func run():
	jeu=load("res://atelier_luma/atelier.tscn").instantiate()
	root.add_child(jeu)
	print("DISPLAY ",[root.size,root.current_screen, DisplayServer.screen_get_refresh_rate(root.current_screen),DisplayServer.window_get_vsync_mode(),Engine.max_fps])
	await mesure("atelier0",0)
	await mesure("atelier60",60)
	OS.low_processor_usage_mode=true
	await mesure("atelierEco",60)
	OS.low_processor_usage_mode=false
	await mesure("atelier15",15)
	await mesure("atelier0bis",0)
	for i in 12: await process_frame
	quit()
```

### probe regarder.py

```python
import sys,subprocess,time

def cpu():
    stamp = subprocess.check_output(['ps','-p',str(proc.pid),'-o','time=']).strip()
    parts = stamp.split(b':')
    return sum(float(v)*60**i for i,v in enumerate(reversed(parts)))

atelier = 'atelier' in sys.argv[1:]
script = 'outil' if atelier else 'repetition'
proc = subprocess.Popen(['godot','--audio-driver','Dummy','--script',
                         'res://build/audit-performance/'+script+'.gd'],
                        stdout=subprocess.PIPE,text=True)
samples=0
for s in proc.stdout:
    print(s.rstrip(),flush=True)
    if s.startswith('DEBUT '):
        t=time.monotonic()
        a=cpu()
    if s.startswith('FIN '):
        print('CPU%',round((cpu()-a)*100/(time.monotonic()-t),1),flush=True)
        samples+=1
status=proc.wait()
if status:
    raise SystemExit(status)
if samples != (5 if atelier else 8):
    raise SystemExit('Mesure de cadence incomplète')
```

### probe texture_cost.py

```python
from pathlib import Path
from collections import Counter
import json,re
data=json.loads(Path('build/audit-performance/textures.json').read_text())
tot=Counter()
fich=Counter()
n=Counter()
items=[]
for p,w,h in data:
 f=Path(p.removeprefix('res://')+'.import')
 if not f.exists():print(f);continue
 cfg=f.read_text()
 pack=Path(re.search('path="res://(.*)"',cfg).group(1))
 b=4*w*h
 if 'mipmaps/generate=true' in cfg:b*=4/3
 k=p.split('/')[3] if len(p.split('/'))>4 else 'racine'
 tot[k]+=b/2**20
 fich[k]+=pack.stat().st_size/2**20
 n[k]+=1
 items.append((b/2**20,p,w,h))
print('cached',len(data),'Mio RGBA8 eq',sum(tot.values()),'on disk',sum(fich.values()))
for k,b in tot.most_common():print(k,n[k],round(b,1),round(fich[k],1))
for b,p,w,h in sorted(items,reverse=True)[:23]:print(round(b,1),p,w,h)
for pref in ['assets/boutique/nuees/','assets/atlas/nacre','assets/recherche/','assets/pilotes/','assets/succes/','assets/skins/']:
 print(pref,round(sum(b for b,p,w,h in items if pref in p),2))
```

### probe lecture.py

```python
from pathlib import Path
from statistics import median
import json,re,sys
logs=Path(sys.argv[1])
for key in sys.argv[2:]:
 run=(logs/(key+'.log')).read_text().splitlines()
 terrain={}; socles={}; bench={}
 for l in run:
  if l.startswith("OPEN "):
   _,n,rest=l.split(" ",2);socles[int(n)]=int(rest[:-1].split(', ')[-1])
  if l.startswith("TERRAIN "):
   state=json.loads(l[8:]);terrain[state[0]]=state[1:]
  if not l.startswith("BENCH "):continue
  _,label,r=l.split(" ",2)
  obj=json.loads(r.replace('&"','"'))
  bench[label]=obj
  if key!='campagne':print(label,*[x[0] for x in obj[9:12]],obj[11][1],obj[12],obj[13])
 if key=='campagne':
  print('terrains',len(terrain),sum(v[0] for v in terrain.values()),sum(socles.values()))
  for j in range(1,8):print(j,[n for n in terrain if terrain[n][j]])
  for mode in 'pc':
   for i in [9,10,11,12,13]:
    xx=[(v[i] if isinstance(v[i],int) else v[i][0],int(k[1:])) for k,v in bench.items() if k.startswith(mode)]
    print(mode,i,len(xx),'min',min(xx),'med',median(v for v,k in xx),'max',sorted(xx)[-4:])
  data=[]
  for n in range(1,31):
   r=[n,terrain[n][0],socles[n]]
   for p in 'pc':
    b=bench[f'{p}{n}']
    r.extend([b[12],b[9][0],b[10][0],b[11][0]])
   data.append(','.join(map(str,r)))
  (logs/'campagne.csv').write_text('n,voies,socles,prep_calls,prep_sim_us,prep_vue_us,prep_frame_us,v1_calls,v1_sim_us,v1_vue_us,v1_frame_us\n'+'\n'.join(data)+'\n')
```
