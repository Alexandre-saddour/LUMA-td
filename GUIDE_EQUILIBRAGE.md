# LUMA · Guide d’équilibrage de la campagne

**Combien dépenser pour tenir la prochaine vague tout en gardant de quoi préparer la suite ?** Le joueur doit pouvoir répondre à cette question de plusieurs façons.

Ce guide conserve les intentions de conception et la méthode d’évaluation. Lire les paramètres dans les ressources et les scripts du jeu. Consigner les mesures, les réglages essayés et les conclusions dans un rapport daté.

## Les objectifs du créateur

| Style de jeu | Ce qu’une campagne réussie doit permettre |
| --- | --- |
| Tactique | Économiser des achats grâce au choix des socles, aux passages multiples, au ciblage et aux synergies. Pouvoir finir avec des revenus modestes. |
| Économie | Financer une défense plus solide grâce aux réparations précoces. La richesse doit compenser des placements imparfaits tout en laissant au joueur des menaces à anticiper. |
| Mixte | Pouvoir finir malgré une revente à perte, un mauvais placement ou un investissement tardif. Plusieurs ordres d’achat doivent rester viables. |

### Progression et économie

- Une défense raisonnable doit généralement laisser une marge confortable pour investir. Un excédent systématique qui permet de tout financer sans arbitrage signale une difficulté trop faible.
- Un joueur qui gère bien ses ressources doit pouvoir **achever les réparations de la ville à la fin de l’avant-dernier biome**. Une gestion moins efficace peut retarder cet objectif.
- Une partie exceptionnelle doit permettre de gagner, de reconstruire la ville et d’acquérir tout le contenu fonctionnel. Vérifier séparément si le solde permet aussi d’acheter les apparences.
- Une erreur ponctuelle doit être rattrapable. Gaspiller durablement ses revenus en négligeant la ville doit finir par bloquer la progression. Vérifier aussi qu’ignorer à la fois les améliorations permanentes et les modules mène à une impasse.

### Difficulté et diversité

- Viser **au moins quatre modèles différents utiles sur l’ensemble de la campagne**, modèle de départ compris. Plusieurs exemplaires du même modèle comptent pour un seul. Vérifier l’apport du quatrième en essayant de s’en passer.
- Ne jamais conditionner la vulnérabilité d’un ennemi ou d’un boss au nombre de modèles achetés, posés ou utilisés. Une carte peut se gagner avec peu de modèles.
- Préserver plusieurs réponses à chaque menace. Vérifier que les solutions sont accessibles et finançables au moment où le joueur en a besoin.
- Varier les vagues d’une carte à l’autre. Laisser le temps de comprendre chaque nouveauté, puis mêler les espèces déjà rencontrées à celles des biomes suivants. Observer où les groupes se rejoignent et combien de temps ils restent exposés aux tirs.
- Sur [la clairière](content/levels/clairiere.tres), chercher en particulier si deux tours suffisent pour gagner toute la carte avec les moyens d’une campagne normale. Reproduire une victoire isolée depuis le début de la campagne avant de durcir la carte.

## Où vérifier les règles du jeu

| Question | Sources à consulter |
| --- | --- |
| Avec quels moyens le joueur commence-t-il ? Que conserve-t-il après une défaite ? | [Profil](scripts/application/player_profile.gd), [session](scripts/application/game_session.gd), [point de reprise](scripts/application/level_checkpoint.gd) |
| Quels achats sont disponibles, à quel prix et avec quels prérequis ? | [Archipel](ville/archipel/archipel.tres), [ville et Usine](scripts/domain/city_state.gd), [catalogue](scripts/domain/definitions/research_catalog.gd), [recherche](scripts/domain/research.gd) |
| Combien une pose, une amélioration ou une revente coûte-t-elle réellement ? | [Transactions](scripts/domain/tower_shop.gd), [état de la tour](scripts/domain/tower_state.gd) |
| Quels dégâts et effets s’appliquent en combat ? | [Tours](content/towers), [attaques](scripts/domain/attacks), [impacts](scripts/domain/module_impact.gd), [effets des modules](scripts/domain/module_effects.gd), [combat](scripts/domain/combat.gd) |
| Quels ennemis apparaissent, dans quel ordre et avec quelles récompenses ? | [Niveaux](content/levels), [biomes](content/biomes), [espèces](content/species), [composition des vagues](scripts/domain/definitions/biome_roster.gd), [départs](scripts/domain/wave_run.gd), [simulation](scripts/domain/simulation.gd) |
| Comment mesurer les parcours et la couverture des socles ? | [Scènes des cartes](ARCHITECTURE.md#une-carte), [cartographie](tests/cartographie.gd) |

## Comment évaluer une modification

### Comparer les campagnes

1. Relever une référence avant le changement. Conserver la version du jeu, les paramètres de l’essai et les journaux. Réutiliser les mêmes profils après modification. Si leurs décisions ont changé, le signaler dans la comparaison.
2. Partir d’une nouvelle partie avec le portefeuille et les déblocages réels. Effectuer les achats par la session. Exclure les revenus de cartes gagnées puis rejouées.
3. Couvrir plusieurs niveaux de maîtrise. Varier les erreurs de placement, les oublis, les reventes et les priorités d’achat. Présenter les parcours optimisés à part. Les résultats des pilotes automatisés décrivent les stratégies testées et ne permettent pas d’estimer un taux de réussite humain.
4. En cas d’écart, retrouver la première vague où les décisions ou les résultats divergent. Comparer les achats accessibles, l’or disponible à cet instant, les tours qui ont tiré, les dégâts utiles, les fuites et les cœurs restants.
5. Pour chaque blocage, essayer une autre décision abordable avec le même état de départ. Distinguer une difficulté de combat, une erreur du pilote et un manque de ressources hérité des cartes précédentes.

### Suivre l’or

Séparer les dépenses de **défense locale** des **investissements permanents**, même quand les achats ont lieu entre deux vagues. Relever les recettes effectivement perçues, dont la part de la ville. Tenir compte des remises, des reventes, des vols et des restitutions sans compter deux fois une opération.

Calculer la marge de la carte après défense et avant investissements permanents. Rapprocher le solde obtenu du portefeuille enregistré. Présenter séparément les tentatives perdues et vérifier ce que la reprise a réellement annulé. Contrôler la trésorerie avant chaque vague, car une récompense future ne finance pas une dépense immédiate.

Pour la ville, distinguer la date de la dernière réparation de la première occasion où le joueur pouvait tout payer. À la fin de l’avant-dernier biome, tester les réparations restantes sur une copie de la partie. Pour l’objectif « tout acheter », contrôler les acquisitions réelles et la possibilité de finir la campagne après ces dépenses.

### Isoler les causes

- **Placement.** Déplacer une seule tour à budget et équipement constants. Comparer la couverture, les tirs, les dégâts utiles et les fuites. Avant de modifier les PV ou les revenus, vérifier si un virage ou un socle explique l’écart.
- **Tours.** Comparer chaque modèle à un socle vide avec les mêmes appuis. Examiner le coût de déblocage, le coût local, les effets de contrôle et l’aide apportée aux autres tours. Répéter avec différents investissements permanents.
- **Modules.** Rejouer la même défense avec et sans le module. Compter les occasions de déclenchement et les activations effectives, y compris les répétitions sur une même cible. Mesurer les effets économiques en or réellement économisé.
- **Vagues.** Comparer le nombre de départs, les pics de densité, les PV, les renforts et les menaces simultanées. Vérifier l’enchaînement avec les vagues voisines et la marge disponible pour la carte suivante.
- **Classement.** Comparer le gain brut, le rendement et le rang. Un rang relatif peut baisser à performance identique. Vérifier les synergies et les situations où l’effet peut réellement se déclencher avant de conclure qu’un réglage est nécessaire.

## Vérification et restitution

Choisir les [tests ciblés](ARCHITECTURE.md#points-dentrée-et-tests-ciblés) selon les éléments modifiés. Pour reproduire une évaluation, consulter la [procédure de simulation](tests/simuler.sh), les [décisions des profils](tests/support/joueur.gd), les [journaux de campagne](tests/support/campagnes.gd) et le [calcul des classements](tests/support/rapport_equilibrage.py). Les seuils de contrôle se lisent dans les tests qui les appliquent.

Dans le rapport HTML, présenter les résultats par profil, biome, carte et vague. Séparer l’économie, les dégâts et la progression. Classer toutes les tours et tous les modules en indiquant le matériel testé, les conditions de comparaison et les limites des essais. Distinguer les résultats de campagne des essais isolés avec des moyens supplémentaires.

Les [rapports et bilans archivés](ARCHITECTURE.md) décrivent les versions mesurées. Pour chaque nouvelle passe, dater les résultats et préciser quels changements restent à évaluer.
