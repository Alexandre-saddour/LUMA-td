# Direction validée · La pluie des Perséides

Le modèle est la **carte 1 bis jouable**. Pour la voir assemblée, suivre la [commande de capture](../SKILL.md#voir-le-résultat-de-référence). L’original du pack 1D et la vue native au repos de cette scène ont donné les mêmes 1 573 352 pixels RVB. Cette mesure concerne le cadre de 1 672 × 941, sans interface et sans animation.

## Construire la perspective

Ouvrir la vue native et la réduire ensuite à la taille d’une vignette. Trois distances doivent se lire immédiatement.

- **Au loin**, un ciel profond, une ligne de crête haute dans le cadre et des silhouettes plus petites. Sur les Perséides, le grand lac arrière commence à environ un sixième de la hauteur depuis le haut. La lune, les traînées fines et la petite [expédition](../../../../assets/atlas/nacre/perseides/expedition.png) donnent l’échelle. Le ciel et l’horizon restent lisibles sous le bandeau des vagues.
- **Au milieu**, le plateau occupe toute la largeur. On voit la surface des chemins, le dessus elliptique des supports et la face des bâtiments. La vue plonge assez pour distinguer chaque virage, tout en laissant de la hauteur aux parois. Le ruban central remonte entre les deux lacs. Une lèvre proche masque une partie du plan derrière elle.
- **Au premier plan**, les formes s’élargissent et sortent du cadre. Les [roches sombres à gauche](../../../../assets/atlas/nacre/perseides/roches.png), les deux bassins et les grandes facettes donnent de la profondeur sous la route. Dessiner ce qui continue sous le bandeau d’achat. Éviter la silhouette fermée d’une île qui flotte au milieu de l’écran.

Pour retrouver l’angle, comparer ensemble la hauteur d’horizon, l’aplatissement des ellipses, la hauteur visible des faces et la taille relative des objets proches et lointains. Dans cette scène 2D, ces indices sont dessinés. La projection des distances de combat et le zoom ont d’autres fonctions.

## Faire lire la matière et la lumière

Partir de grandes plages de couleur. Dégrader doucement la lumière à l’intérieur des surfaces et couper franchement les changements de plan. Sur la roche, faire varier la largeur et l’orientation des facettes. Une arête chaude reçoit la lumière, une tranche violette descend vers le bassin, puis une bande bleue ou cyan reprend la couleur de l’eau. La face arrière du cratère est visible, la rive proche en occulte le fond.

Dans un lac, dessiner séparément la limite de l’eau, le reflet sur la roche et les éclats de surface. Les plages de lumière sont horizontales, effilées et de tailles inégales. Leur couleur varie avec la profondeur. Garder les arêtes rocheuses immobiles quand l’eau bouge. Pour un autre matériau, chercher le même lien entre la source lumineuse et les surfaces voisines.

Quelques échantillons du modèle donnent l’amplitude des contrastes. Les coordonnées sont comptées depuis le coin supérieur gauche du PNG natif. Adapter la palette au thème demandé.

| Zone | Point en pixels | RVB |
| --- | --- | --- |
| Ciel nocturne | 525, 14 | `#0C104F` |
| Sol rose lavande | 1595, 400 | `#E3A8ED` |
| Arête éclairée | 1009, 633 | `#FEE3CE` |
| Flanc sous la même arête | 809, 643 | `#6A6AD9` |
| Lac profond | 712, 229 | `#0140BB` |
| Bassin turquoise | 1099, 499 | `#2CC7D0` |
| Ruban de la piste | 790, 573 | `#FEC0C4` |
| Croix de construction | 452, 290 | `#FDD11A` |

## Rendre le parcours évident

Suivre la [piste](../../../../assets/atlas/nacre/perseides/piste.png) d’une porte à l’autre à petite taille. Son aplat pêche et ses deux filets clairs forment une seule ligne continue. La largeur apparente change avec l’orientation du virage. Les reflets et corniches peuvent être lumineux, mais doivent garder une forme distincte de celle de la route. Sur la 1 bis, la spirale chaude du [portail](../../../../assets/atlas/nacre/perseides/portail.png) et la coupole turquoise de la [serre](../../../../assets/atlas/nacre/perseides/serre.png) donnent deux repères très différents.

Les [supports](../../../../assets/atlas/nacre/perseides/socles.png) ont une tranche sombre, une lèvre claire, une [croix](../../../../assets/atlas/nacre/perseides/croix.png) contrastée et une ombre portée sur le sol. Le joueur doit pouvoir anticiper où la tour reposera. Placer les socles en fonction des occasions de tir, notamment à l’intérieur des courbes et entre les voies. Tester l’aperçu de portée puis une tour haute. Garder la tête des créatures et les barres de vie visibles à l’approche d’un virage.

## Animer un changement de parcours

Garder les commandes stables et guider le regard des voies qui s’effacent vers la nouvelle entrée. Si un tremblement annonce un impact, le maintenir jusqu’à cet impact. L’onde prend alors le relais depuis sa source. Son passage déforme le décor et les tours, puis l’image retrouve sa place.

Sur la [5 bis](../../../../scenes/couronne.tscn), le léger tremblement commence avec le retrait des deux voies et continue pendant tout le vol des comètes. Il cesse à l’explosion de la grande porte. Pour revoir ce raccord validé, ouvrir « Cartes bis » puis « 5 bis · Voir la transformation ».

## Transposer à une autre carte

Commencer par une intention de jeu et une forme de paysage. Par exemple, deux voies peuvent contourner une gorge puis se rejoindre devant la serre. Déduire de ce choix les positions de tir communes et exclusives, le fond visible entre les voies et les parois masquées par le premier plan. Choisir ensuite les matériaux et un signe de vie à l’échelle du paysage. Un autre monde peut remplacer les bassins par des vallées enneigées ou des jardins étagés.

Comparer les vues de jeu à taille égale. Si les plans s’aplatissent, revoir les occultations et les hauteurs. Si les routes se confondent avec les rives, corriger la silhouette ou le contraste des rives. Si les tours paraissent détachées, revoir d’abord le point de contact et l’ombre. Vérifier de nouveau avec les acteurs, les tirs et l’interface.
