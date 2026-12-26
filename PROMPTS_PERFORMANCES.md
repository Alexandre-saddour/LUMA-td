# LUMA · Optimisation des performances en 11 lots

## Lancement unique avec 12 sous-agents

Dans une nouvelle conversation ouverte sur ce projet, envoie une seule fois ce bloc.

```plaintext
/goal Optimise LUMA selon PROMPTS_PERFORMANCES.md et AUDIT_PERFORMANCES.md. Tu es le coordinateur du parcours complet. Lance 12 sous-agents distincts, un à la fois, sans attendre mon accord entre les lots. Donne à chacun un contexte neuf sans l’historique du parent (fork_turns="none" si disponible).

Confie à chaque sous-agent de 01 à 11 le lot de même numéro. Crée ou reprends SUIVI_PERFORMANCES.md. Après chaque lot, vérifie les changements, les tests et les mesures avant de passer au suivant. Préserve le travail local, les sauvegardes, le gameplay, le rendu et les VFX. Adapte la cadence à l’écran et aux performances en combat, avec priorité au choix manuel. Accepte davantage d’espace disque pour un gain mesuré en jeu.

Après le lot 11, confie au sous-agent 12 une revue indépendante des 20 tâches. Fais-lui comparer le résultat à la référence T00, examiner les interactions entre lots et rejouer les contrôles critiques sans modifier le jeu.

Corrige les régressions confirmées, rejoue les contrôles concernés et finalise BILAN_PERFORMANCES.md avec les résultats de la revue, une décision justifiée pour chaque tâche de T00 à T19 et les limites des mesures.
```

## Parcours complet

- **Coordination.** Le coordinateur est le seul à lancer les sous-agents et à passer au lot suivant. Attribue les noms `lot_01` à `lot_11`, puis `revue_12`. Chaque sous-agent traite sa seule mission, sans déléguer. Attends son résultat et la fin de ses mesures avant de démarrer le suivant. Libère les agents terminés lorsque le client le permet.
- **Transmission.** Pour chaque lot, indique au sous-agent la racine du projet, le numéro du lot, les tâches, les fichiers de consignes, le protocole commun, les décisions préalables utiles et les chemins des preuves. Demande une synthèse courte avec les tests, les écarts et les points à vérifier. Garde les journaux sur disque. Si une limite technique empêche une délégation ou un contexte neuf, consigne-la dans le suivi et distingue le travail réellement délégué de celui réalisé par le coordinateur.
- **Ordre.** Suis les lots 01 à 11 ci-dessous. Leur ordre prime sur l’ordre des lignes JSONL de l’audit et respecte les dépendances `apres`. Dans chaque bloc, le premier paragraphe sert uniquement au lancement individuel. Lis les paragraphes suivants comme les consignes du lot actif. Les mentions `/goal` internes ne déclenchent aucune nouvelle commande.
- **Continuité.** Garde en tête de `SUIVI_PERFORMANCES.md` le lot actif, la dernière étape vérifiée, le prochain contrôle, le chemin de la référence T00 et les blocages éventuels. Actualise ces informations après chaque tâche et avant les essais longs. À chaque changement de lot, relis ce résumé, les consignes du lot et les preuves utiles. Enchaîne directement après les contrôles du lot précédent.
- **Reprise.** Après une interruption ou une réduction du contexte, confronte le suivi aux fichiers, aux mesures et aux essais encore en cours. Reprends à la première étape non vérifiée. Ne remplace jamais la référence initiale par une version déjà optimisée. Rejoue les contrôles invalidés par des changements intervenus depuis.
- **Blocages.** Tente de résoudre les problèmes rencontrés. En cas de régression introduite, corrige-la ou retire uniquement ton essai et revérifie. Si un prérequis manque réellement, consigne le motif, poursuis les tâches indépendantes et réexamine les points en attente avant T19. Sollicite l’utilisateur uniquement si son intervention est indispensable pour avancer. Signale tout contrôle impossible dans le bilan, sans le compter comme réussi.

## Revue indépendante et clôture du parcours complet

1. **Lot 11.** Le sous-agent 11 exécute T19 et produit la première version de `BILAN_PERFORMANCES.md`. Le coordinateur poursuit avec la revue même si tous les tests sont verts.
2. **Sous-agent 12.** Travaille sans modifier le jeu, ses tests ni les preuves d’origine. Pars du contrat de l’audit, de l’état initial T00 et des changements effectifs, y compris les fichiers initialement modifiés ou non suivis. Examine les preuves brutes avant de confronter tes conclusions au bilan du lot 11. Vérifie la couverture de T00 à T19 et les interactions entre lots. Rejoue sur profils isolés les contrôles critiques de cadence, de fidélité visuelle, de déterminisme et de sauvegarde. Vérifie les gains à qualité et cadence égales. Distingue les échecs hérités, les régressions et les résultats invérifiables. Rapporte au coordinateur chaque anomalie avec sa gravité, sa preuve, les fichiers concernés et la procédure de reproduction.
3. **Coordinateur.** Consigne la revue dans le suivi. Corrige les régressions confirmées ou écarte uniquement les essais responsables, puis rejoue les contrôles et les mesures affectés. Pour les corrections, interviens directement ou sollicite un agent existant. Finalise le bilan après ces vérifications. Si la revue indépendante est impossible, signale explicitement cette limite et laisse sa validation en attente.

## Protocole commun

1. **Périmètre.** Travaille sur un seul lot à la fois. Lis `AGENTS.md`, les sections utiles d’`ARCHITECTURE.md`, le suivi s’il existe et le contrat du rapport. Respecte les dépendances `apres` et les critères de chaque tâche. Vérifie leur état réel avant de commencer.
2. **Contexte.** Sélectionne les entrées JSONL de tes tâches et les preuves E associées dans `AUDIT_PERFORMANCES.md`. Lis la politique de cadence T01 et les passages pertinents du protocole de reproduction. Réutilise les sondes déjà extraites si elles correspondent au rapport. Extrais les autres par script. Garde les journaux volumineux sur disque et ne charge que les extraits utiles dans la conversation.
3. **Protection.** Vérifie la révision Git, l’état de travail et les changements locaux. Préserve les fichiers et modifications des autres intervenants. Ne réinitialise pas le dépôt et ne ferme aucune instance utilisateur. Emploie uniquement des profils de test isolés. Conserve les mesures de référence dans un emplacement distinct des essais suivants.
4. **Qualité.** Préserve le rendu et la richesse des VFX dans tous les modes, ainsi que l’équilibrage, le pas de simulation, les entrées, la géométrie, le son, l’histoire, les déblocages et les sauvegardes. Suis `AGENTS.md` pour les contrôles visuels. Accepte un coût disque supplémentaire si le jeu en bénéficie. Mesure aussi la RAM, la mémoire vidéo et les temps de chargement.
5. **Méthode.** Mesure avant intervention. Pour les lots d’implémentation, modifie et vérifie une seule chose à la fois. Compare les mêmes scénarios à cadence et qualité égales sur au moins trois paires alternées. Examine les régressions p95 reproductibles au-delà de 5 %. Contrôle le rendu avec une vraie sortie graphique. Garde les limites chiffrées comme cibles à vérifier. Une baisse des appels de dessin seule ne prouve aucun gain thermique.
6. **Tests.** Après `godot --headless --import`, exécute avec `tests/verifier.sh` chaque scénario du champ `tests` des tâches concernées. Lance-les séparément pour poursuivre après un échec. Conserve les journaux et recherche les erreurs Godot même si le code de sortie est nul. Compare les échecs au détail de la référence locale, y compris `portail` et `atlas`. Ajoute les tests de régression nécessaires sans affaiblir les contrôles existants.
7. **Fin du lot.** Mets à jour `SUIVI_PERFORMANCES.md` avec un bilan court par tâche selon le format du rapport, les fichiers touchés, les commandes, les mesures avant/après, les tests, les écarts, l’emplacement des preuves et les dépendances du lot suivant. Distingue les gains mesurés, les hypothèses, les correctifs fonctionnels et les éléments non vérifiés. Écarte uniquement tes propres essais infructueux. Documente tout blocage concret après avoir épuisé les vérifications possibles. Si tu es sous-agent, rends ta synthèse au coordinateur et termine ta mission. Le coordinateur contrôle les preuves, puis enchaîne avec le lot suivant ou la revue 12. En lancement individuel, conclus par le résumé du lot demandé.

## Consignes des 11 lots

Pour lancer un seul lot séparément, copie son bloc entier dans le même projet. Les blocs 04, 05, 07 et 11 incluent `/goal`. En parcours complet, seul le bloc de lancement unique est à envoyer.

### 01 · Établir la référence · T00

```text
Réalise le lot 01 de LUMA (T00). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md.

Établis la référence de performances de LUMA sur la version locale actuelle, sans modifier le jeu. Crée SUIVI_PERFORMANCES.md s’il manque. Inscris la révision Git, les fichiers déjà modifiés et une empreinte de leur contenu. Conserve une référence reproductible de l’état réellement testé, y compris les changements locaux du jeu, sans toucher à la sauvegarde du joueur.

Extrais les sondes du rapport dans le dossier ignoré prévu et vérifie leur fonctionnement. Utilise des profils temporaires. Reproduis E01, E02 et E12, avec les cartes 1 et 30, préparation, vagues, menus, pause et perte de focus. Mesure les images réellement dessinées et le CPU du processus. Isole la charge éventuelle de l’Atelier sans fermer les fenêtres du joueur. Archive les captures, commandes et journaux. Vérifie les échecs historiques de portail et atlas sur cette version.

Laisse dans le suivi les chemins et commandes exacts pour rejouer la référence. Sépare les valeurs mesurées aujourd’hui des anciennes mesures. Vérifie que la référence T00 est reproductible avant toute optimisation.
```

### 02 · Cadence automatique et réglages du joueur · T01

```text
Réalise le lot 02 de LUMA (T01). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Implémente T01 dans le vrai menu Pause → Paramètres → Cadence d’affichage. Applique toute la matrice T01 du rapport. En Automatique par défaut, choisis la cadence selon l’écran jusqu’à 120 FPS, puis ajuste-la uniquement à partir de performances représentatives en combat. Évite les oscillations, ignore les pics isolés et prévois une remontée contrôlée.

Les choix manuels Fluidité (120 FPS maximum) et Économie d’énergie (60 FPS maximum) restent prioritaires et persistent après relance, changement de carte et nouvelle partie. Plafonne les menus actifs à 60 et la pause inactive à 15, avec réveil dès la première interaction. Conserve VSync, qualité des VFX, résolution, pas de simulation et comportement en arrière-plan.

Teste clavier, souris, tactile, profils anciens et écrans 60/90/120/144 Hz ou inconnus. Utilise aussi une sonde passive en boucle réelle, sans imposer elle-même Engine.max_fps. Distingue limite choisie, fréquence obtenue et temps simulé.
```

### 03 · Atelier, écrans opaques et pause · T02, T03, T07

```text
Réalise le lot 03 de LUMA (T02, T03, T07). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Traite dans l’ordre T02, T03 puis T07 avec une mesure distincte pour chaque étape. Réduis le travail de l’Atelier statique au repos dans une instance de test isolée. Vérifie le réveil, les curseurs, la comparaison et le retour de focus.

Dans le jeu, suspends les plans entièrement recouverts après les transitions. Commence par Recherche et Skins, puis vérifie séparément Ville, Atlas et Succès. Préserve l’état de la ville, le zoom, le chantier et les captures de transition. Garde le plateau visible sous la pause. Évite ses mises à jour inutiles sans bloquer les entrées, animations nécessaires, bandeaux et dialogues.

Compare les pixels figés en 16:9 et sur écran large. Teste les inversions et les changements à temps simulé constant. Vérifie les appels de dessin dans les menus et le nombre de dessins de Effets sur 180 images de pause stable. Le changement de cadence seul ne suffit pas à valider ce lot.
```

### 04 · Corriger et optimiser les VFX · T04, T05, T06

```text
/goal Réalise le lot 04 de LUMA (T04, T05, T06). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Corrige d’abord la triangulation des étoiles de fin d’explosion dans T04. Reproduis E06 avec armes et details. Vérifie carpet et magnet aux petits rayons indiqués, sous zoom et en coordonnées éloignées. Obtiens trois passages graphiques sans erreur de triangulation et sans masquer les journaux. Refais la référence du rang V avant de mesurer les optimisations suivantes.

Traite ensuite T05 puis T06. Réduis les appels des particules des portails, de Brise et des auras de spécialisation avec des lots, géométries réutilisables ou textures préparées hors jeu. Préserve intégralement les particules, halos, motifs, intensités, trajectoires, durées et superpositions.

Compare les cartes 1, 12, 23, 29 et 30, puis les ouvertures des 30 cartes. Vérifie les effets en mouvement aux mêmes instants simulés, à ×1 et ×5, en pause et au zoom. Distingue le gain du correctif de celui des optimisations. Justifie chaque décision pour T04, T05 et T06.
```

### 05 · Ville et ressources précalculées · T08, T14

```text
/goal Réalise le lot 05 de LUMA (T08, T14). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Optimise d’abord le rendu de la ville dans T08, puis le travail de préparation des ressources dans T14. Reproduis E09 sur la version locale. Mesure séparément les habitants, les pointillés, les bâtiments et les sols. Regroupe les dessins compatibles en préservant l’ordre de peinture, les animations, les navettes et le premier plan des chantiers.

Prépare hors jeu les pièces et masques qui coûtent réellement du temps. Évalue ensuite les variantes de textures et mipmaps. Accepte un pack plus volumineux quand le gain est démontré. Fournis un générateur reproductible, le contrôle des données périmées, un repli et une vérification d’inclusion à l’export. Préserve les sources et modifications locales de la ville.

Compare les masques de clic, les tenues, les chantiers, les cinq îles et plusieurs zooms. Mesure les premiers affichages et dix allers-retours, en ville initiale et débloquée. Distingue temps du fil principal, calcul en arrière-plan, RAM, mémoire vidéo et poids installé.
```

### 06 · Interface, acteurs et effets de combat · T09, T11

```text
Réalise le lot 06 de LUMA (T09, T11). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Traite T09 puis T11. Mesure séparément l’interface et les indications de portée avec et sans sélection de tour. Évite les reconstructions complètes lors d’un simple compte à rebours. Regroupe les arcs pointillés et réutilise les guides fixes. Préserve les portées infinies, les passages, le survol, les jauges et les commandes.

Profile ensuite les boucles d’affichage des tours, créatures, occultations, modules, projectiles et effets superposés. Optimise les blocs dont le coût est mesuré. Vérifie la disparition du dernier effet et les effets encore actifs après la vente d’une tour.

Compare t15-1-0 et t15-1-1, puis vague15x5 et t60-1-0. Mesure le p95 du temps de mise à jour visuelle à charge égale. Teste dix redémarrages, les ventes, le gel, la reprise et les changements de skin. Vérifie l’absence de croissance mémoire continue et de dessins résiduels.
```

### 07 · Simulation, ciblage et déterminisme · T10

```text
/goal Réalise le lot 07 de LUMA (T10). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Pour ce lot, limite les optimisations à T10. Avant toute modification du domaine, enregistre une trace de référence par pas de simulation pour les six scénarios E07 et une reprise intermédiaire. Capture notamment les identifiants, cibles, événements ordonnés, tirs, dégâts, états aléatoires, vies, or et instantanés de partie.

Chronomètre séparément recherche de cibles, tirs et effets dans Combat._activate. Essaie les optimisations simples avant un éventuel index spatial. Conserve les distances de référence aux limites, priorités et égalités, l’ordre des tours et ennemis, les modules M035 et M091, les jumeaux, le vent, les fantômes et les portées infinies. Ne change ni la fréquence de simulation ni les règles de jeu.

Rejoue les six cas, compare chaque trace et lance aussi tests/isolation.sh. Vise une réduction de 20 % du p95 sur 60 tours de rang III à ×5 sans pénaliser les petites vagues. Écarte toute variante qui modifie un résultat. Conserve la meilleure variante validée ou documente le rejet si aucune n’est sûre et bénéfique.
```

### 08 · Première pose et ouverture de l’atlas · T12, T13

```text
Réalise le lot 08 de LUMA (T12, T13). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Traite T12 puis T13. Pour les neuf modèles de tours, mesure à froid et à chaud la première pose normale avec son montage, le premier dessin et le cas POSE du rapport. Identifie la part du chargement, de l’instanciation et des transferts. Prépare les ressources utiles avec un cache borné, sans déplacer le blocage vers le survol ou le démarrage.

Pour l’atlas, isole l’état initial du passage 16→17 avant toute refonte. Sépare données de navigation et miniatures. Évalue des aperçus statiques précalculés avec les éléments personnalisés à jour. Préserve accès, records, bestiaire, skins, sélection, défilement et transitions.

Vérifie les 30 pages, le premier défilement et les réouvertures. Mesure l’entrée synchrone, le délai jusqu’à trois cartes nettes et la mémoire retenue après fermeture. Vérifie l’inclusion des nouvelles ressources à l’export et le comportement si elles manquent.
```

### 09 · Mémoire et sauvegardes · T15, T16

```text
Réalise le lot 09 de LUMA (T15, T16). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Traite T15 puis T16. Reproduis E10 et identifie les références gardant les grandes textures en mémoire avant ouverture des menus. Prépare les miniatures et diffère les ressources HD exclusives aux écrans concernés. Préserve les textures partagées avec le combat. Compare mémoire vidéo, RAM résidente, occupation disque, démarrage et premières ouvertures sur dix cycles.

Pour T16, mesure d’abord la corrélation entre les pics de trame et les écritures. Modifie le stockage uniquement si le coût le justifie. Préserve les sauvegardes immédiates nécessaires, le format compatible, la capture cohérente, l’écriture temporaire puis le renommage, et l’ordre des générations. Aucune ancienne écriture ne doit rétablir une partie effacée.

Teste uniquement sur des profils temporaires, avec erreurs d’écriture, sortie immédiate, nouvelle partie, checkpoint et reprise en vague. Si la refonte du stockage n’apporte pas de bénéfice prouvé, conserve le chemin existant et documente la décision.
```

### 10 · GPU, moteur de rendu et audio · T17, T18

```text
Réalise le lot 10 de LUMA (T17, T18). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Traite T17 puis T18 comme des expériences conditionnelles. Compare GL Compatibility et Mobile/Metal séparément sur ce Mac, à cadence, scène, cadrage et qualité identiques, à froid puis à chaud. Isole les coûts des filtres, copies d’écran, nuages, transitions et transparences. Teste les différentes tailles de fenêtre uniquement au banc. Conserve le moteur par défaut tant que la compatibilité, la fidélité et le bénéfice global ne sont pas établis.

Rejoue une même séquence avec sortie audio réelle, son coupé, musique seule puis mixage complet, notamment à ×5 et hors focus. Conserve alertes, spatialisation, priorités et règles narratives.

Distingue temps GPU, temps CPU et durée murale. Si un outil, un export ou une sortie audio manque, note précisément les conclusions qui restent impossibles. N’intègre que les modifications dont le gain est reproductible. Un rejet documenté est une issue valide.
```

### 11 · Validation globale et bilan · T19

```text
/goal Réalise le lot 11 de LUMA (T19). Applique le protocole commun de PROMPTS_PERFORMANCES.md et les fiches correspondantes d’AUDIT_PERFORMANCES.md. Lis SUIVI_PERFORMANCES.md au départ et mets-le à jour avant de terminer.

Exécute T19 pour établir le bilan de tous les lots. Relis SUIVI_PERFORMANCES.md et compare la version finale à la référence locale du lot 01 sur des scénarios équivalents, d’abord à cadence égale puis dans les trois modes réels. Rejoue les 30 cartes en ouverture, la carte 30 chargée à ×1 et ×5, les menus, la ville, les transitions, la pause, les pertes de focus et les sauvegardes. Vérifie les tests concernés, le domaine isolé et les ressources distribuées.

Vérifie la fidélité visuelle, le déterminisme, la persistance du choix manuel et le comportement adaptatif. Applique le protocole thermique du rapport, deux sessions d’au moins 15 minutes par mode si les conditions le permettent. Sépare le jeu de l’Atelier. Distingue consommation CPU, énergie, pression thermique et température réellement mesurée.

Isole les régressions introduites. Corrige seulement celles dont la cause est établie dans les lots et rejoue les contrôles affectés. Produis BILAN_PERFORMANCES.md avec les mesures avant/après, limites, tests, écarts hérités, gains, coûts disque et mémoire et risques restants. Termine quand chaque tâche a un verdict documenté ou un blocage précis. Ne lance aucune refonte supplémentaire.
```
