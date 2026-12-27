# LUMA · Cinq optimisations complémentaires

**Suivi au 26 décembre 2026** · Les cinq pistes ont été testées. Consulter les [résultats sur le jeu et les décisions T20 à T24](SUIVI_PERFORMANCES.md#t20-à-t24). Le plan ci-dessous reprend les [essais exploratoires](VERIFICATION_PERFORMANCES.md) qui ont motivé ce travail.

## Pistes initiales

| Tâche | Situation | Résultat observé sur Apple M1 Pro | Décision proposée |
|---|---|---|---|
| T20 | Combat ×5 | Temps CPU de simulation réduit de 9,5 à 11,8 % | Implémenter en premier |
| T21 | Combat ×1 sur écran rapide | Temps CPU par image réduit de 9,9 à 28,3 % sur banc à pas imposé | Expérimenter, avec réserve sur la fluidité |
| T22 | Pause après navigation au clavier | 17,7 % d’un cœur après Tab contre 5,7 % sans sélection | Corriger le maintien à 60 images/s |
| T23 | Confirmation d’achat ou de voyage | Jusqu’à 90 % d’appels de dessin en moins sur une vue figée | Masquer les couches entièrement couvertes |
| T24 | Fenêtre minimisée, progression active | Charge CPU réduite de 56,1 à 61,6 % sur essais courts | Tester un plafond temporaire de 30 mises à jour/s |

Ces gains concernent des charges différentes. Ne pas les additionner. La température du Mac reste à mesurer.

## Consignes pour l’agent

- Lire [AGENTS.md](AGENTS.md) et [ARCHITECTURE.md](ARCHITECTURE.md). Partir de l’état courant, conserver les modifications locales et utiliser des profils de test isolés.
- Préserver les VFX, les animations, la résolution, la VSync, le pas de simulation de 1/60 s, les vitesses de jeu et les sauvegardes. Une hausse de l’espace installé est acceptable si le gain en jeu est mesuré.
- Conserver Auto par défaut, selon l’écran et les performances réelles en combat au premier plan. Respecter les choix manuels persistants Fluidité et Économie ainsi que les plafonds externes inférieurs.
- Mesurer chaque tâche séparément. Alterner au moins trois paires avant/après à charge comparable. Pour le combat, reprendre la carte 30, vague 15, graine 417, 60 tours de rang III puis V, à ×1 et ×5. Distinguer les essais sans rendu, le banc à pas imposé et la fenêtre native.
- Après import Godot, lancer les tests indiqués. Compléter les tests sans affichage par des mesures graphiques. Si une variante échoue, l’isoler ou retirer ses seuls changements, consigner le motif et continuer les autres tâches.

## T20 · Mémoriser la composante stable de la portée

**Entrées** · [Combat._activate](scripts/domain/combat.gd#L351) · [TowerState.radius](scripts/domain/tower_state.gd#L128) · [Simulation._refresh_constellations](scripts/domain/simulation.gd#L106)

1. Calculer la portée stable par tour au lancement et à la reprise. La recalculer après construction, réparation, amélioration, changement de bonus de ville, de collection ou de constellation. Garder cette valeur dérivée hors des sauvegardes.
2. Préserver la largeur dynamique de `FIRE_RING`, la portée infinie de `SKY_EYE`, les tests de distance aux limites, l’ordre des cibles et le suivi des sorties de zone.
3. Rejouer les parcours à 15, 30 et 60 tours, rangs III et V, en continu et avec reprise. Le prototype a conservé les 32 400 pas et 12 états initiaux. Vérifier aussi les mutations en pleine vague, absentes du prototype.

**Accepter si** les cibles, tirs, dégâts, tirages aléatoires et sauvegardes concordent, et si le gain de simulation se reproduit sans dégrader les temps de trame en fenêtre.

`tests/verifier.sh ciblage constellations modules_combat synergies reprise checkpoint` puis `tests/isolation.sh`

## T21 · Réutiliser les dessins inchangés entre deux pas de simulation

**Entrées** · [GameSession.advance](scripts/application/game_session.gd#L289) · [MapView.actualiser](scripts/presentation/map/map_view.gd#L266) · [Effets.actualiser](scripts/presentation/map/effets.gd#L247)

Dans les séances T19 hors premier plan, environ 40 % des intervalles à ×1 en Auto et Fluidité ne contenaient aucun pas de simulation. À ×5, cette proportion restait sous 0,1 %.

1. Tester séparément la réutilisation des dessins des tours, des créatures et des effets. Conserver le rendu à la fréquence choisie et les mises à jour indépendantes de la simulation, dont le montage, la caméra, les portails et l’interface.
2. Invalider les dessins concernés au changement de partie, de cible, de sélection, de modèle, d’état ou d’effet, y compris à temps de simulation identique.
3. Comparer les images en mouvement et les temps de trame en fenêtre au premier plan à 60 et 120 Hz. Inclure zoom, vente, reprise, changement de carte et premier tir.

**Réserve décisive.** Sur le banc à 1/120 s par appel, le p95 du temps par image au rang III est passé de 12,94 à 13,98 ms, soit une dégradation de 8,1 %. Au rang V, il est passé de 23,33 à 21,54 ms. Les comparaisons de pixels présentent de légers écarts également visibles entre témoins. Retenir uniquement les variantes qui préservent la fidélité visuelle et la régularité des images en fenêtre réelle. En cas de doute, laisser la variante désactivée.

`tests/verifier.sh pose_tours lots_effets effets_modules labo_attaques zoom pause reprise transitions`

## T22 · Permettre le repos de la pause après Tab

**Entrées** · [Navigation clavier](scripts/presentation/hud/menu_controls.gd#L51) · [DisplayCadence.frame](scripts/presentation/display_cadence.gd#L121) · [Niveau._input](scripts/niveau.gd#L536)

Ouvrir la pause avec P, appuyer sur Tab une fois et attendre au moins 1,9 s. Le bouton Paramètres reste dans `hud.hover` et repousse le délai de repos à chaque image. Distinguer la sélection persistante d’une entrée récente, d’un survol actif ou d’une animation. Conserver l’indication visuelle du bouton sélectionné.

**Accepter si** la pause stable descend à 15 images/s après 1,25 s d’inactivité, revient à 60 dès l’interaction et traite la première commande. Vérifier Tab, flèches, Entrée, souris, tactile, bandeaux et défilement. Aucun pas de jeu en pause ni rattrapage à la reprise à ×1 ou ×5.

`tests/verifier.sh cadence pause reprise`

## T23 · Masquer le combat et la ville sous les confirmations opaques

**Entrées** · [HUD.covers_battle](scripts/presentation/hud/hud.gd#L169) · [MenuNavigation.backdrop](scripts/presentation/menu_navigation.gd#L16) · [Niveau._occulter](scripts/niveau.gd#L548)

- Pour `purchase`, masquer les couches inférieures si la boutique est visible et entièrement opaque. Tester l’achat de `luciole_A` depuis la liste puis depuis l’aperçu. Les appels Canvas passent respectivement de 1 091 à 197 et de 975 à 98 sur les vues figées.
- Pour `switch`, exiger `MenuNavigation.backdrop(_session.flow) == "atlas"` et un atlas visible couvrant toute la vue. Les appels passent de 1 216 à 439 depuis la carte 30 vers la 1 et de 409 à 397 dans l’autre sens.
- Préserver les dialogues, transitions, autres parents de `switch` et fonds transparents. Mesurer séparément le chargement de destination.

**Accepter si** les images figées restent identiques, bords inclus, en 1 920 × 1 080, 1 920 × 1 200 et 3 840 × 1 080. Vérifier en mouvement les achats, annulations, voyages, inversions et retours, sans flash ni perte de zoom ou de sélection. La pause transparente doit conserver son arrière-plan.

`tests/verifier.sh transitions ville zoom_ville boutique galerie skins_ville atlas ecrans_larges pause`

## T24 · Limiter les mises à jour quand la fenêtre est minimisée

**Entrées** · [DisplayCadence.frame](scripts/presentation/display_cadence.gd#L103) · [Niveau._process](scripts/niveau.gd#L578)

Appliquer un plafond temporaire de 30 mises à jour/s uniquement si la fenêtre est minimisée et si `run_in_background` est actif. Respecter tout plafond inférieur et restaurer immédiatement la cadence normale au retour. Une fenêtre visible sur un second écran garde sa cadence même sans focus. Ne pas écrire ce plafond temporaire dans les préférences.

Le prototype sur écran 120 Hz a ramené le CPU de 31,5 à 12,1 % d’un cœur à ×1 et de 63,3 à 27,8 % à ×5. Les périodes mesurées duraient 3,6 s et ne couvraient aucune sauvegarde périodique.

**Accepter si** une séance prolongée conserve la progression, les sauvegardes et la fin de vague. Tester la minimisation, la restauration réelle, la première commande, le son et les trois modes, avec progression en arrière-plan activée puis désactivée.

`tests/verifier.sh cadence pause audio reprise checkpoint`

## Bilan attendu

Pour chaque tâche, fournir le verdict **retenue**, **écartée** ou **à confirmer**, les fichiers modifiés, le protocole, les mesures avant/après, les tests et les réserves. Indiquer séparément le CPU, les images/s, les p95 et p99 des temps de trame, la mémoire et le coût disque si pertinent. Identifier les éventuels échecs déjà présents sur le témoin courant.

Terminer par un essai du mode Auto au premier plan sur écran supérieur à 60 Hz. Vérifier la baisse sous surcharge, la tentative de remontée après au moins 60 s de jeu actif lors d’une vague suivante, puis la priorité du choix manuel et sa persistance après relance. Signaler toute perte de focus qui empêche de conclure.
