# Citadelle de l’éclipse

> **Archive des études antérieures.** Les choix de cette fiche concernent les anciens essais. Pour toute nouvelle composition ou refonte, appliquer la [méthode des Perséides](../SKILL.md) et sa [direction artistique](perseides.md).

Profil [citadelle](../../../../content/terrains/citadelle.tres) · [fond d’île](../../../../assets/atlas/citadelle/ile.png). Les terrasses, les failles, les îlots, la Fracture et les Forges explorent différentes compositions du même biome.

Pour une carte dense ou une traversée, ouvrir en premier [La Fracture validée](images/citadelle/fracture-29-validee.png), [son terrain nu](images/citadelle/fracture-29-terrain.png) et [ses ponts](images/citadelle/fracture-29-ponts.png). Pour des terrasses, ouvrir la référence, le terrain isolé, sa reconstruction complète puis le comparatif des deux essais écartés. Pour une reproduction précise, la planche demandée prime sur les autres variantes.

La roche bleu nuit à violette forme de grandes surfaces calmes, avec des pans plus sombres en façade. Les accents chauds viennent du ciel de l’éclipse, des fenêtres ou de la lave. Déterminer quelle source éclaire une arête avant de la souligner. Une fissure, une plante rouge, une chaîne ou un engrenage n’appartient qu’à la composition qui le justifie.

Les exemples ci-dessous documentent les choix de l’auteur du jeu. La Citadelle du labo a été jugée « beaucoup mieux », avec des finitions encore à faire. Les deux versions antérieures de la 26 ont été écartées. Le rendu actuellement chargé par une scène peut donc servir d’état initial sans servir de cible artistique.

## Choisir une étude

Pour retrouver les décisions sur les cartes, consulter [les essais écartés](#deux-tentatives-insuffisantes), [le virage de la serre](#le-virage-de-la-serre) ou [la Fracture validée](#la-fracture--carte-29-validée). Pour adapter un dessin existant, voir [le changement de tracé](#passer-à-un-autre-tracé) et [la construction des labos](#construction-des-labos).

| Pour travailler… | Ouvrir |
| --- | --- |
| Le biseau d’une silhouette en contre-jour, la brume entre les lacets et les fleurs suspendues | [Les Griffes de l’ombre](#les-griffes-de-lombre) |
| Une poutre devant un ciel clair, ses attaches et le pas des maillons | [Le Pont des chaînes](#le-pont-des-chaînes) |
| Le métal liquide dans un creuset incliné, les rides d’impact et la tranche d’une roue | [La Forge suspendue](#la-forge-suspendue) |
| Une herse rétroéclairée, les merlons en courbe et les déversoirs | [La Dernière Porte](#la-dernière-porte) |
| Une voûte de prismes, les hauteurs de chute et les bassins en escalier | [Les Orgues de braise](#les-orgues-de-braise) |
| Les reflets sur le verre, le filet de sable et un muret qui finit en pointe | [Le Sablier des cendres](#le-sablier-des-cendres) |
| Une marche sous une diagonale, les arcades en pente et le câble d’un dirigeable | [Le Port des ombres](#le-port-des-ombres) |

## Ce qui a convaincu

![Référence originale des terrasses](../../../../atelier_luma/labo_citadelle/reference.png)

Observer trois gestes distincts sur ce même sol.

- **À gauche**, une masse compacte porte deux socles. Le dessus se perd dans le fond du virage. Les pans extérieurs s’ouvrent vers l’avant et deux petites plantes marquent leur pied. Dans ce [détail original](images/terrasse-detail.png), comparer la hauteur de la façade à la largeur d’un socle. Le rapport donne l’échelle de ce promontoire précis.
- **Au centre**, le château domine un premier palier. Le bassin est en retrait, au-dessus d’une banquette basse. La lumière chaude provient à la fois du ciel derrière le château et de la lave. L’ombre du palier supérieur s’arrête sur celui du dessous. Cet étagement donne une distance lisible entre les rangées de tours.
- **À droite**, l’arête descend en biais. Sa hauteur et sa direction changent jusqu’à la serre. Le plateau se prolonge au-delà du groupe de deux tours. La composition reste asymétrique malgré les deux boucles semblables.
- **Au premier plan**, des facettes larges et peu contrastées relient les volumes. Le regard peut traverser l’île sans buter sur une série de petits objets.

![Terrain dessiné par code, isolé dans le labo](images/labo-terrain.png)

![Même terrain avec le chemin, les accès et les 13 socles du jeu](images/labo-complet.png)

Comparer ces deux captures Godot avec la cible. La géométrie des parois est convaincante avant le retour de la piste. Le grain des surfaces, certaines arêtes et les lueurs du portail diffèrent encore. Pour un travail de finition, nommer précisément la zone et le phénomène à corriger. Préserver les masses réussies.

## Deux tentatives insuffisantes

![Virage réel de la 26, dalles à gauche et crêtes à droite](images/virage-26.png)

**Les deux côtés de ce comparatif ont été écartés.** À gauche, une dalle fermée par groupe de tours, une marge tout autour et une ombre uniforme donnent l’impression d’objets rapportés. À droite, la paroi rejoint enfin le virage, mais le grand dessus reste sommaire et les bords de voie dominent encore la composition. Réexaminer la [carte entière](images/cretes-26.png) avant de juger un gros plan réussi.

![Même essai de crêtes après masquage des éléments indépendants](images/empreintes-26.png)

Les pastilles noires subsistent dans la roche. Ce sont des ombres de socles précalculées. Les bandes bleues correspondent au fond de l’île visible à travers le calque ajouré. Ne pas les interpréter comme des cours d’eau. Quand un élément peut bouger ou disparaître, lui rattacher son ombre. Garder les ombres propres aux falaises avec la roche. Si la découpe suit un tracé modifiable, conserver la source du relief avant découpe et régénérer le masque.

## Quatre autres compositions fournies

Ouvrir les variantes utiles pour imaginer des silhouettes. Leurs noms désignent des motifs, sans attribution obligatoire à un niveau de la campagne.

| Planche | Observation à transposer |
| --- | --- |
| [Faille et pont](images/pont.png) | Le vide se prolonge sous la route. Les rives, les culées, l’arche et la lumière du fond situent la traversée. |
| [Cornes](images/cornes.png) | Les grandes courbes latérales orientent le regard. Le rythme s’amenuise en approchant du premier plan. |
| [Forges](images/forges.png) | Le mécanisme est en profondeur, partiellement caché par la corniche. Pour une rotation, séparer roue complète, pivot, lumière et masque avant. |
| [Îlots enchaînés](images/ilots.png) | La silhouette extérieure et le ciel entre les îlots portent l’idée. Vérifier comment la plateforme soutient chaque tour visible. |

Sur la [planche comparant deux biomes](images/deux-biomes.jpg), seule la colonne de gauche concerne la Citadelle. Les trois variantes montrent un chemin en creux, des terrasses et une traversée. La colonne de droite illustre les Jardins du couchant et sert uniquement à la comparaison.

## Le virage de la serre

Ouvrir au même cadrage la [référence](images/virage-serre-cible.png), le [premier rendu](images/virage-serre-avant.png) et [l’essai corrigé](images/virage-serre-essai.png). L’auteur juge le relief du premier rendu trop faible. Le troisième montre une piste de correction, en attente de son avis.

- **Profil.** Sur le bord extérieur du coude, suivre l’avancée arrondie, l’encoche sombre et le second renflement plus bas. Le pied s’écarte de l’arête puis la rejoint. Dessiner leurs courbes séparément. Éviter la suite de trapèzes de même hauteur.
- **Lumière.** Comparer le dessus, le flanc et le sol voisin, loin des traits lumineux. Si le dessus se confond avec la plaine, ouvrir la zone qui reçoit la lumière. Assombrir le retour au fond de l’encoche et resserrer l’ombre au pied. Sur les saillies, interrompre les reflets entre les pans.
- **Contrôle.** Cacher la piste. La marche et son ombre doivent rester visibles, le reflet de la chaussée doit disparaître. Revenir à la vue d’ensemble pour juger si ce petit dénivelé laisse la priorité au pont et à la faille.

## Traverser une faille

Comparer la [cible de l’auteur](images/pont.png) avec [cette coupe du deuxième labo](images/passage-labo.png). La coupe documente une expérience de construction en attente de retour artistique.

- **En haut**, suivre le fil de lave entre les deux rives jusque derrière la roche du premier plan. La profondeur vient du flanc qui descend dans l’ombre et de la lumière réfléchie à sa base. Quand les socles disparaissent, les deux avancées se prolongent dans les ailes. Éviter qu’un contour fermé ou une ombre subsiste sous chaque tour.
- **Au milieu**, le vide reste visible dans l’ouverture de la voûte. La lave verticale descend derrière le rocher du guetteur. Les bras latéraux disparaissent derrière ce même rocher. Les relier par un trait rouge visible à travers l’arche détruirait cette distance.
- **En bas**, le virage remonte, le tablier s’écarte du premier plan, les piles s’allongent et les parapets suivent les nouveaux débouchés. Sur une rivière, vérifier de la même façon les berges et la continuité du courant de part et d’autre du tablier.

Dans cette étude le terrain nu est commun aux deux tracés. Ce contrôle permet de déceler une ombre oubliée ou un bout de chemin peint dans la roche. Si la route entaille réellement la berge, garder la berge complète comme source et recalculer la découpe avec le tracé.

## Les îlots enchaînés

Examiner la [planche fournie](images/ilots.png), puis les [piles de la première version](images/ilots-arche.png) et [du tracé déplacé](images/ilots-arche-variante.png) à 3× dans le troisième labo. Ces essais documentent la construction et restent à juger artistiquement.

- Lire la silhouette en petit. Le ciel doit se prolonger entre les grandes îles, sous les arches et entre les pointes des rochers. Quand on masque la piste, inspecter aussi les nuages derrière les arches. Une limite de calque peut passer inaperçue sous le tablier.
- En déplaçant la chaussée, garder le pied de chaque pile sur le rocher. Recalculer sa longueur. Dans cette étude les ponts remontent de 17 pixels, les piles s’allongent d’autant. L’encoche au bas du mur et le retour du talus montrent le contact.
- Distinguer une tour sur la rive d’une tour sur un pic mobile. Dans le deuxième cas, déplacer le pic, le socle et son ombre ensemble. Masquer les socles pour voir si chaque pic a un sommet complet. Masquer ensuite les pics pour vérifier la continuité du ciel.
- Les chaînes relient les grandes masses. Dessiner leurs attaches sur des faces assez larges, alterner les orientations des maillons et laisser de l’air entre le point bas de la courbe et le sommet des petits débris.

## La Fracture · carte 29 validée

Le 22 décembre 2026, l’auteur a validé **la version à tracé étendu** du [labo de la 29](../../../../atelier_luma/labo_29/LISEZ-MOI.md). Son retour porte expressément sur l’impression de profondeur, la netteté des fractures, la lecture des ponts et le vide visible sous les ouvrages. La validation concerne la composition complète du labo, avec ses quatre voies et ses 60 socles.

![La Fracture, version validée avec les voies étendues](images/citadelle/fracture-29-validee.png)

1. Sur le [terrain nu](images/citadelle/fracture-29-terrain.png), suivre chaque fracture de l’arrière du plateau jusqu’aux chaînes. Les deux lèvres présentent des décrochements distincts. Leurs faces sombres descendent vers le vide. Le relief reste lisible quand les routes disparaissent.
2. Sur le [gros plan des ponts](images/citadelle/fracture-29-ponts.png), suivre du regard le vide de part et d’autre du tablier et sous l’arche. Les appuis se fondent dans les rives. Le parapet passe devant la piste, la pile descend derrière la roche. Éviter qu’un aplat sombre ou une culée trop large bouche l’ouverture.
3. Revenir à la vue complète. Les grands lacets du bas espacent les voies tout en exploitant le premier plan. Les zones calmes se trouvent entre les parcours. Les chaînes, le château, la symétrie et le nombre de ponts sont propres à cette carte.

**Historique.** La [première étude des îles suspendues](../../../../atelier_luma/labo_29/avant.png) consacrait trop de place aux pointes. Le [cadrage demandé](images/citadelle/fracture-29-cadrage.png) a permis de rapprocher les masses. Les [rectangles verts](images/citadelle/fracture-29-emprise.png) montrent les marges encore libres sur le [tracé initial](../../../../atelier_luma/labo_29/fracture.png). Le [tracé validé](../../../../atelier_luma/labo_29/dessin/parcours.gd) les exploite à cadrage constant.

- Faire lire la rupture grâce aux deux bandes de ciel bleu nuit qui coupent le basalte et passent sous les quatre ponts. Les ressauts des rives accrochent la lumière de l’éclipse. Des chaînes relient les parois au premier plan dans cette composition.
- Garder le château et les accès latéraux dans le cadre. Couper juste sous les chaînes. La vue peut suggérer la profondeur sans révéler le dessous des masses. Prolonger les surfaces continues jusqu’au premier plan pour laisser passer les derniers lacets. Le virage de droite peut rentrer plus tôt pour dégager le zoom.
- Dans cette étude, [le profil des rives](../../../../atelier_luma/labo_29/dessin/rives.cjs) pilote à la fois la découpe des plateaux et la portée des [ponts](../../../../atelier_luma/labo_29/dessin/ouvrages.cjs). Inspecter les bords des virages voisins sur toute la largeur de la piste. La silhouette complète des îlots suspendus reste une autre composition possible pour le biome.

## Passer à un autre tracé

Exemples libres de combinaison, à adapter à la géométrie de la carte.

- Un seul grand engrenage tourne derrière une corniche latérale. L’autre aile reste calme, sans roue en miroir.
- Une seule faille traverse le plateau. Si la route la franchit deux fois, les deux traversées génèrent chacune leur pont. Si la faille s’arrête avant la route, elle peut rester sans pont.
- Une terrasse descend vers une petite roue visible dans un renfoncement. La roche peut aussi porter tout le relief, sans engrenage, faille ni chaîne.

Le labo des terrasses dispose de 13 socles et d’une seule piste. Le labo des failles en a 15 et deux versions d’une même piste. La 26 réelle en compte 45 sur trois voies. Superposer les deux images pour reproduire tous les sommets créerait des conflits. Chercher plutôt où la carte réelle permet de montrer un flanc entier et où elle impose une pente basse.

Exemple de décision sur une carte dense à deux ailes. Comparer un grand dénivelé près de la sortie à un promontoire sur une seule aile. Si trois voies serrées coupent la première silhouette en rubans, exploiter la seconde. Relier les hauteurs plus basses par un talus continu dans l’autre aile. Laisser plusieurs socles au niveau du sol. Examiner cette décision sur la vue d’ensemble avec les signes + visibles.

À chaque comparaison, chercher un indice physique. Une paroi dont le pied finit dans le vide demande un retour latéral ou une ombre de contact. Un chemin qui flotte demande de revoir le sens de l’ombre. Une colline qui devient invisible sans plante demande une silhouette plus claire. Une scène qui ne respire plus demande d’abord d’enlever des accents.

## Construction des labos

Pour une retouche de campagne, consulter également le [module de terrain de la Citadelle](../../../../atelier_luma/terrains/biomes/citadelle.gd). Le nom des labos décrit une composition. Aucun de leurs tracés n’est imposé aux cartes du biome.

### Labo des terrasses

Le [labo de la Citadelle](../../../../atelier_luma/labo_citadelle/LISEZ-MOI.md) est une étude au format 1 672 × 941.

- [citadelle.gd](../../../../atelier_luma/labo_citadelle/citadelle.gd) assemble l’île, les calques, les accès et les `BuildSlot`. Le masque de comparaison est dans la visionneuse.
- [sol.cjs](../../../../atelier_luma/labo_citadelle/dessin/sol.cjs) dessine l’intérieur de la couronne existante. Repérer le point où le terrain passe derrière chaque colonne et vérifier ces raccords aux deux extrémités de l’île.
- Dans [terrasses.cjs](../../../../atelier_luma/labo_citadelle/dessin/terrasses.cjs), chaque entrée de [`massif`](../../../../atelier_luma/commun/roche.cjs) fournit `[x_sommet, y_sommet, x_pied, y_pied, indice_de_teinte, intensité_du_biseau]`. Deux entrées successives forment un pan. Le dernier point ferme la paroi. Le contour arrière referme le dessus. Décaler horizontalement certains pieds, casser le profil et varier l’épaisseur sans croiser les faces. Peindre les paliers dans leur ordre d’occultation.
- [pinceaux.cjs](../../../../atelier_luma/commun/pinceaux.cjs) fournit masques, dégradés, ombres et patine. La patine s’applique après le choix des grands plans. [calculer.cjs](../../../../atelier_luma/labo_citadelle/dessin/calculer.cjs) conserve les cadres des calques en coordonnées du dessin, avec des textures au double de la définition. Réserver une marge pour le flou des ombres.
- La [piste du labo](../../../../atelier_luma/labo_citadelle/dessin/piste.cjs) est une illustration fixe. La variante de campagne doit pouvoir suivre les courbes du niveau. Ne pas transférer cette piste ni les 13 positions du labo sur une autre géométrie.

Pour examiner le labo existant, les captures de référence sont archivées dans le skill. Pour vérifier une évolution de ce labo, lancer `godot --path . --script res://atelier_luma/labo_citadelle/verifier.gd` et ouvrir les nouveaux PNG de `build/labo-citadelle/`. Cette commande remplace les captures de travail. Ne mettre à jour les exemples de qualité du skill qu’après validation de la nouvelle direction.

### Labo des failles

Dans [Failles et ponts](../../../../atelier_luma/labo_failles/LISEZ-MOI.md), comparer les deux réglages avec **V** et isoler la roche avec **T**. Pour examiner la construction, suivre [plan.json](../../../../atelier_luma/labo_failles/dessin/plan.json), [le précalcul](../../../../atelier_luma/labo_failles/dessin/calculer.cjs), [le pont](../../../../atelier_luma/commun/pont.cjs) et [l’assemblage Godot](../../../../atelier_luma/labo_failles/failles.gd).

Pour une [marche basse](biome-citadelle.md#le-virage-de-la-serre), regarder `sousLaSerre()` dans [corniches.cjs](../../../../atelier_luma/labo_failles/dessin/corniches.cjs). Le [pinceau commun](../../../../atelier_luma/commun/corniche.cjs) utilise deux profils pour calculer les faces et le contact au sol. Recomposer ces profils pour le nouveau terrain. Le script de vérification du labo produit `Virage.png` et `Virage-terrain.png` à 5×.

Le pont de cette étude accepte un tronçon horizontal au-dessus d’une faille verticale. La piste fournit la hauteur du tablier et les virages, la gorge fournit son axe et la cote du fond. Les piles rejoignent le fond et le premier plan reste fixe. Pour la campagne, transposer ce partage des rôles au calcul des traversées de `Chemin`. Les coordonnées du labo et ses contours de piste restent locaux.

### Labo des Forges

Le [modèle de l’auteur](images/forges.png) et [l’étude Godot](../../../../atelier_luma/labo_forges/LISEZ-MOI.md) du 22 décembre 2026 sont distincts. La fidélité visuelle, le rythme et la lisibilité des roues de cette étude restent à juger par l’auteur.

- Dans les Forges, une galerie traverse le premier plan sous les virages. Une avancée de roche au-dessus et un second bord devant les roues cachent les axes. Détacher une chaîne sombre sur le feu aide à lire la distance entre les deux bords. Dans le virage central, la couronne passe autour d’un foyer fixe. Les deux ouvertures latérales laissent dépasser quelques dents derrière les socles.
- Garder le fond du puits sombre juste sous la roche. Concentrer le jaune au fond, le rouge sous les surplombs et une lumière violette sur l’acier. Le cuivre prend une lumière plus chaude. Éviter d’éclairer toute la cavité en orange uniforme. Comparer à l’arrêt avec **P**, puis sans le métal avec **G**. Inspecter le dessus des dents, la tranche et les contours au zoom.
- Réutiliser [les profils de disques](../../../../atelier_luma/commun/engrenage.cjs) et [leur rotation](../../../../atelier_luma/commun/rouages.gd). Décrire pivot, compression verticale, épaisseur et vitesse dans [les mécanismes](../../../../atelier_luma/labo_forges/dessin/mecanismes.json). Le [shader](../../../../atelier_luma/commun/engrenage.gdshader) tourne le métal dans son plan. Le [masque et la lumière](../../../../atelier_luma/labo_forges/dessin/puits.cjs) restent liés à la paroi. Contrôler plusieurs instants avec [verifier.gd](../../../../atelier_luma/labo_forges/verifier.gd).
- Sur un autre tracé, partir des routes et de la place disponible sous une rive. Une ouverture étroite peut suffire. Le format 1 671 × 941, la piste fixe, les 15 socles et les six mécanismes appartiennent à cette étude. Ne réserver aucune bande décorative au détriment du jeu.

### Labo des îlots

Le [troisième labo](../../../../atelier_luma/labo_ilots/LISEZ-MOI.md) comporte trois grandes masses et huit rochers qui se déplacent autour des [viaducs](../../../../atelier_luma/commun/viaduc.cjs). Les [chaînes](../../../../atelier_luma/commun/chaine.cjs) et les [pics de basalte](../../../../atelier_luma/commun/basalte_suspendu.cjs) sont réutilisables. Pour modifier la composition, partir du [plan](../../../../atelier_luma/labo_ilots/dessin/plan.json). Examiner la [liaison des socles aux rochers](../../../../atelier_luma/labo_ilots/ilots.gd) et les [gros plans](biome-citadelle.md#les-îlots-enchaînés). La taille de la planche est de 1 670 × 941. La visionneuse adapte son cadre au fichier fourni.

Après une modification d’un pinceau partagé, recalculer les labos qui l’utilisent avec les commandes de leurs guides. Lancer leurs scripts `verifier.gd` et comparer les captures. Le deuxième labo fournit `build/labo-failles/Passage.png` et contrôle le terrain nu, les socles et leurs ombres. Le troisième vérifie les grandes îles indépendamment des pics mobiles.

## Planches fournies à l’étude

Cette série complète les références précédentes. Les numéros des fichiers d’origine appartiennent à la série, sans correspondance présumée avec les cartes de campagne. Examiner les études **07 à 13** du [labo Avant-après](../../../../atelier_luma/labo_etudes/LISEZ-MOI.md), avec leurs [traversées](../../../../atelier_luma/labo_etudes/citadelle/dessin/traversees.cjs) et leurs [foyers](../../../../atelier_luma/labo_etudes/citadelle/dessin/foyers.cjs). Ces rendus restent à évaluer. Distinguer les procédés proposés à partir des originaux du code en place et des retours sur les anciens labos.

**Lire les sept planches ensemble.** Le ciel corail éclaire des silhouettes prune. Une brume rose rapproche la valeur des parois lointaines de celle des nuages. Au premier plan, la roche, les murs et les plantes retrouvent leurs bords francs. Laisser le bas d’une silhouette se perdre dans la brume ou le faire passer devant le banc de nuages permet de différencier deux reliefs de même teinte. Pour faire reculer le château, comparer la taille de ses fenêtres à celles de la Dernière Porte et regarder ce qui en masque le pied.

**Transposer la lumière.** À l’échelle de l’île, suivre la position du disque pour éclairer le bord des masses qui le découpent. À l’échelle d’une cavité, chercher une source locale sous le rebord. Une arête chaude peut s’arrêter à un angle. Pour faire lire un écoulement, montrer un changement de direction au seuil, une descente et un point de disparition ou d’impact. Le ruban rose à filets clairs de cette série est souvent presque uni. À taille de jeu, préserver les marques de direction même dans les passages où le fond est aussi clair que la piste.

Tous les relevés de cette série utilisent les originaux de 1 672 × 941 px, depuis le coin supérieur gauche.

### Les Griffes de l’ombre

[Ouvrir la planche](images/citadelle/griffes.png). Dans [Cornes](images/cornes.png), les pointes encadrent le château central par paires. Ici, le château recule sur un piton à droite. Au-dessus du portail, la plus grande griffe reste dans le ciel. Les deux suivantes mordent de plus en plus loin sur le disque noir. Un arc d’or reste visible entre elles. Deux petites griffes renversent le mouvement en bas à droite, sous la serre.

**Tailler la griffe en contre-jour.** Tracer le dos et le creux avec deux `Curve2D` issues de pieds distincts. Aplatir le dos à l’approche de la pointe commune. Prélever à même fraction de longueur un point `a` sur le creux et un point `b` sur le dos. Faire varier `t` dans `a.lerp(b, t)` pour régler l’épaisseur du biseau rose. À la ligne 180, il prend environ 33 px sur les 185 de la grande griffe. Avec `draw_polygon()`, le diviser en facettes obliques, du carmin au corail, puis le fermer en triangle à la pointe. Garder une lame d’ombre presque noire sous le dos mauve. Masquer les pieds derrière des ressauts de roche et des éventails rouges de hauteurs différentes.

**Creuser entre les passages.** Derrière les deux socles du lacet bas, le flanc du fond disparaît dans une encoche en V. Peindre ce flanc en entier, puis remonter le bord arrière du sol des deux socles devant son pied. Plus loin, la diagonale repose sur une crête continue. À 799 px du bord gauche, quelques pixels de violet séparent encore l’ombre du socle du filet pêche. Pour déplacer une encoche, reprendre le calcul de [`_distances()`](../../../../atelier_luma/terrains/reliefs.gd). Le canal rouge donne la distance au carré à l’axe avant projection, à comparer au carré de la demi-largeur locale. Dans le canal vert, la valeur 1 marque le contour de l’ellipse d’un socle. Garder une marge de roche pour les ombres au-delà des deux limites.

**Faire monter la brume.** Sous la diagonale, à l’abscisse 899, le pan passe de l’indigo `#34246E` au framboise `#D33777` en 150 px environ avant le premier nuage. Teinter le bas des pans en rapprochant progressivement leurs valeurs. Devant eux, superposer des bancs à bords nets. Pour chaque bosse, décaler les arcs intérieurs vers le bas et la droite afin de laisser un croissant saumon en haut à gauche. Faire remonter le banc derrière le flanc droit. En miniature, cette découpe doit encore indiquer quelle rive avance.

**Distinguer une arête chaude d’une coulée.** Sous le lacet bas, élargir le reflet orange à la jonction de deux pans puis l’effiler le long de leur arête commune. Au château, suivre la lave de la porte au bord du plateau. Sur le palier intermédiaire, décaler la seconde chute vers la gauche d’environ 20 px et resserrer la nappe de 25 à 14 px. Partager les points des lèvres entre lave horizontale et rideaux verticaux. Le nuage masque la fin du second rideau.

**Suspendre les fleurs.** En bas à gauche, les tiges reprennent la courbe des griffes avec un ventre prune et un dos rouge épineux. Utiliser la base locale de `sample_baked_with_rotation()` pour orienter les épines de part et d’autre de la tige. À l’attache des clochettes, repartir à la verticale de l’image. Dessiner deux lobes orange derrière un troisième, jaune et plus bas. Même en recourbant la tige, garder les fleurs sur le fond sombre entre les feuilles et le virage.

### Le Pont des chaînes

[Ouvrir la planche](images/citadelle/chaines.png). Dans les [Îlots enchaînés](images/ilots.png), les chaînes relient les parois loin sous les arches. Ici, deux boucles pendent à la même poutre. Entre elles, une trouée prolonge la lumière de l’éclipse jusqu’aux nuages du bas. Le château déporté à gauche et la planète à droite dégagent cet axe.

**Détacher la chaussée du ciel.** À 780 px du bord gauche, la piste pêche `#FD8A81` et le ciel corail `#F77E66` sont proches. Les séparer par un biseau rose de 6 px puis une face prune de 30 px, plus épaisse que les 20 px de piste visibles entre les filets clairs. Reporter le bord avant issu de [`pont.pose`](../../../../scripts/presentation/map/terrain/pont.gd) vers le bas de l’image pour construire ces bandes. Arrêter les joints des dalles au biseau. Sur la poutre continue, poser les têtes de rivets orange dans un creux sombre avec un éclat jaune en haut à gauche.

**Suspendre les maillons.** Pour approcher la boucle gauche au précalcul, [`maillons([[507,414],[708,414],471],22)`](../../../../atelier_luma/commun/chaine.cjs) donne onze positions à pas presque constant. La fonction `chaine()` ajouterait les rosaces des parois. Ici, cacher les deux extrémités derrière la poutre. Sur un autre tracé, prendre les deux attaches sur la face projetée, de gauche à droite. Remplacer `471` par l’ordonnée souhaitée à mi-portée, plus basse à l’écran que les deux attaches. La descente se mesure à la verticale de l’image, même sur un pont oblique.

Dans Godot, orienter chaque pièce avec `draw_set_transform()` selon l’angle calculé. Tracer d’abord les ovales creux en prune puis les barrettes de profil qui mordent dans leurs ouvertures. Un trait cuivre suffit sur le dessus. Au point bas, vérifier les deux échelles de vide. Il reste environ 40 px de ciel sous la poutre et 9 px dans l’anneau à l’abscisse 592. Sur une portée courte, retirer une paire de maillons pour préserver ces jours.

**Asseoir les entrées.** De chaque côté, le potelet avant se décale d’environ 20 px vers la rive par rapport au potelet arrière. Relier leurs pieds par une ombre oblique limitée à la piste. Éclairer en fuchsia les faces tournées vers le milieu du pont. Dessiner la base élargie devant le bout de la poutre, puis la laisser en partie derrière la roche. À gauche, prolonger cette avancée sous les deux socles du lacet. À droite, étager plusieurs pans étroits sous le débouché.

**Échelonner les îlots dans la brume.** Sous le pont, les aiguilles lointaines perdent leur contraste au pied. Devant elles, les deux rochers flottants gardent un dessus découpé et un filet de lave net. Sur celui de gauche, faire passer une bosse de nuage devant la pointe. À droite, agrandir le rocher d’environ un tiers et montrer sa pointe entière avec deux éclats détachés. Comparer les silhouettes sans la lave pour juger la distance entre les plans.

#### Le Pont des chaînes dans le labo de la Citadelle

**Redessin par code, à évaluer.** Comparer [le modèle](images/citadelle/chaines.png), [la scène Godot](images/citadelle/chaines-labo.png) et [le terrain seul](images/citadelle/chaines-terrain.png) dans le [labo de la Citadelle](../../../../atelier_luma/labo_citadelle/LISEZ-MOI.md#le-pont-des-chaînes). Le vol et les variations de lumière des quatre fleurs sont des interprétations de l’image fixe.

**Choisir le maillon du milieu avant les extrémités.** Avec la même flèche et les mêmes onze positions, le premier essai donnait un grand ovale isolé au point bas. Sur la planche, une barrette courte relie deux jours. Dans [le dessin du pont](../../../../atelier_luma/labo_citadelle/dessin/chaines/pont.cjs), peindre les anneaux aux indices pairs puis les barrettes aux indices impairs. Le sixième maillon est donc vu sur le chant. Si la longueur change, recalculer la parité à partir de l’indice central. Rentrer les deux anneaux terminaux vers la travée pour que la poutre n’en cache que le haut. Conserver ces pièces et leurs appuis sous le même pivot.

**Contrôler le ciel à deux échelles.** Figer la [scène](../../../../atelier_luma/labo_citadelle/chaines.gd) et retirer le pont. Dans [le contrôle Godot](../../../../atelier_luma/labo_citadelle/verifier.gd), la bande de ciel entre les boucles et quatre rectangles de 4 × 3 px à l’intérieur des anneaux gardent les mêmes pixels. Deux témoins sur les barrettes centrales changent. Choisir les témoins sur la capture à sa définition native. Un rectangle qui touche le bord adouci d’une attache réagit même si l’ouverture est intacte.

**Disposer les ombres dans l’ordre du relief.** Dans l’aperçu, les deux lacets couvraient le pied des [touffes](../../../../atelier_luma/labo_citadelle/dessin/chaines/jardin.cjs). Ajouter ce calque après la voie dans Godot laissait deux taches violettes sur la piste. Placer les plantes et leurs ombres devant la roche, puis poser la [piste](../../../../atelier_luma/labo_citadelle/dessin/chaines/piste.cjs). Si une feuille doit déborder, séparer sa pointe. Vérifier en masquant le décor que la couleur du milieu du virage reste stable. Sur une fleur suspendue, une autre touffe peut aussi projeter son ombre sur le bulbe. Dessiner alors le crochet et le bulbe après cette touffe, garder le halo centré sur le pétale le plus bas.

**Intercaler les plans de brume.** Dans [le gouffre](../../../../atelier_luma/labo_citadelle/dessin/chaines/ciel.cjs), la crête d’un nuage recouvrait toutes les aiguilles sous la chaîne gauche. Placer le groupe de pics entre deux bancs. Le premier éclaire les sommets par contraste, le second masque leur pied. Sur [les rives](../../../../atelier_luma/labo_citadelle/dessin/chaines/relief.cjs), faire passer la brume devant les grands pans puis refermer son bord inférieur derrière la marche suivante. Vérifier cette découpe en vue terrain sans le couvert des plantes.

### La Forge suspendue

[Ouvrir la planche](images/citadelle/forge.png). Dans les [Forges](images/forges.png), les roues apparaissent dans le sol entre les boucles. Ici, la forge se lit au-dessus du virage droit. L’éclipse et le château lui font contrepoids à gauche. Entre les deux, les longues lignes roses de la piste restent dégagées.

**Basculer le creuset.** Une ellipse de demi-axes 109 et 45 px tournée de −30° autour de (1397, 126) approche l’ouverture. Dans un `Node2D` incliné, reprendre l’arc avant à plusieurs hauteurs pour la lèvre, le cerclage et son ombre sur le ventre arrondi. Placer les rivets sur l’arc en réduisant leur écart horizontal vers la droite, ici de 60 à 50 px environ. Faire courir un reflet jaune sur le cuivre près du bec et le perdre dans le prune vers l’attache. Pour les chaînes tendues, répartir les maillons par `lerp()` entre les attaches projetées et des points hors cadre. Le bord gauche cache la chaîne arrière. À droite, le dernier maillon passe dans un anneau plaqué contre la cuve.

**Garder le liquide de niveau.** Projeter le contour intérieur dans le repère du décor. Avec `Geometry2D.intersect_polygons()`, en garder la partie comprise dans un rectangle sous la ligne 166. Bomber légèrement la surface. Dessiner ensuite le rebord avant puis la nappe qui le recouvre à gauche. Sous le bec, séparer une courte pointe qui reste accrochée au métal et un jet presque vertical de 26 px de large à mi-hauteur. En variant l’inclinaison, déplacer le départ avec le bec et redresser le jet dès la sortie.

**Enfoncer le bain dans la pierre.** À 1 255 px du bord gauche, environ 16 px de paroi rouge séparent le rebord arrière du bain. Relier deux ellipses aplaties par des joints radiaux pour dessiner les dalles. Descendre leurs faces intérieures à l’arrière, leurs faces extérieures à l’avant. Centrer les rides sur l’impact vers (1318, 318), légèrement à droite du centre de la margelle. Peindre des arcs jaune pâle sur l’orange, passer le jet devant leurs moitiés arrière et rabattre un croissant crème `#FCF9A6` sur son pied. Masquer les grandes rides sous la margelle avant. À droite, une coulée surgit derrière les rochers et passe devant la petite roue. Si on la relie au bain, garder la jonction hors de vue.

**Ouvrir les marches en alternance.** Faire mourir la première paroi avant les deux socles du coude droit. Amorcer la suivante au-delà de ceux du coude gauche. Entre les deux, le socle isolé tient sur une avancée de la marche du milieu. À l’aplomb de son centre, à l’abscisse 875, il reste une dizaine de pixels de sol entre son ombre et la cassure, puis 55 px de flanc sombre. Déplacer ensemble les sommets et les pieds voisins de [`massif()`](../../../../atelier_luma/commun/roche.cjs) pour élargir cette avancée. Piste masquée, les deux pentes doivent encore relier les trois niveaux.

**Recadrer une roue au premier plan.** En bas à gauche, le moyeu reste hors cadre et une plante mord sur l’ouverture. À l’abscisse 202, une tranche corail de 14 px surmonte 90 px de métal prune. Pour ce contre-jour, dessiner le dos décalé vers le haut et la droite puis relier les sommets homologues des dents par des quadrilatères. Le [shader des Forges](../../../../atelier_luma/commun/engrenage.gdshader) décale la tranche verticalement et l’assombrit. Pour adapter une roue animée, orienter ce décalage dans le décor avant la rotation inverse et éclaircir les tranches tournées vers le ciel. Vérifier que le reflet reste en haut au passage de chaque dent.

### La Dernière Porte

[Ouvrir la planche](images/citadelle/porte.png). Sur les [terrasses](../../../../atelier_luma/labo_citadelle/reference.png), le château couronne le centre de l’île. Ici, la forteresse occupe tout le cadre. La herse ferme la grande porte sous l’éclipse à gauche. La piste part du petit portail en spirale, plus près du spectateur. Les deux virages bas se répondent, mais seule la façade gauche déverse de la lave.

**Faire reculer l’enceinte.** Derrière les socles du haut, quatre pans de mur descendent par décrochements vers la serre. Garder les mâts verticaux et les fanions au croissant tournés dans le même sens. Leur largeur passe d’environ 45 à 22 px du premier au dernier de ces pans. Réduire aussi les créneaux. Fondre le pied des murs dans la brume framboise. Devant, le parapet proche retrouve un dessus rose bien visible et coupe le bas des fenêtres.

**Éclairer à travers la herse.** Sous les yeux en demi-disques inclinés, dessiner le fond de la baie du grenat au jaune vif vers le seuil. Découper les barreaux et la traverse dans le contour intérieur avec `Geometry2D.intersect_polygons()`. La traverse laisse une rangée de petits jours sous la voûte. Espacer les barreaux d’environ 19 px et amincir leurs pieds. Garder les six fentes lumineuses séparées jusqu’en bas. Poser les voussoirs violets devant la grille, souligner leur bord intérieur en rouge. Sur le parvis, à l’abscisse 475, les dalles passent de l’orange `#FDA144` au violet `#933C9B` en 40 px. Conserver les joints dans la lumière pour que le reflet se lise comme une surface pavée.

**Échancrer le plateau sous le virage haut.** À l’abscisse 840, laisser environ 50 px de pavés entre le filet intérieur de la piste et la cassure. L’entaille s’élargit à 128 px vers la ligne 529 puis se resserre à 90 px vers la ligne 553. Reprendre ses sommets pour descendre les pans sombres dans `draw_polygon()`. Prolonger quelques joints du dallage jusqu’aux angles des pans. La plante rouge masque leur pied entre les deux retours de rempart. Sans elle, la paroi doit encore fermer le fond du creux.

**Courber le parapet.** Dans le plan du sol, échantillonner une `Curve2D` au bord du plateau. Pour chaque merlon, prendre deux points sur la courbe et les décaler vers l’intérieur, perpendiculairement à la tangente locale, pour obtenir les deux autres coins. Projeter ce dessus puis descendre les faces à la verticale de l’image. À l’abscisse 500, la coiffe corail mesure 20 px de profondeur et surmonte 65 px de façade prune. Il ne reste qu’une dizaine de pixels de sol entre elle et la piste. Si les roses se touchent, abaisser le merlon ou avancer le parapet.

**Loger un brasero sur une tourelle.** Interrompre les merlons à l’arrière pour détacher la flamme sur une paroi sombre. Sur le dallage, poser un halo orange aplati puis une ombre violette nette sous le pied évasé. La flamme jaune et son cœur crème passent derrière le bord avant de la coupe. En animation, déplacer la pointe et détacher une étincelle en gardant la base dans l’ellipse.

**Faire sortir la lave du mur.** Pour adapter les [voussoirs du pont](../../../../atelier_luma/commun/pont.cjs), incliner les deux arcs selon la pente locale du parapet en ajoutant `pente * x` à l’ordonnée de chaque point local. Les jambages restent verticaux. Garder de l’ombre sous la voûte. Faire avancer la nappe vers la gauche avant de la rabattre en rideau. Partager la ligne du pli entre le dessus et la chute, y poser un ruban jaune pâle puis l’étirer en pointes inégales. Un nuage éclairé cache le bas du premier jet. Le second sort du cadre.

#### La Dernière Porte dans le labo de la Citadelle

Comparer [le modèle](images/citadelle/porte.png), [la reconstruction Godot](images/citadelle/porte-labo.png) et [le terrain isolé](images/citadelle/porte-terrain.png) dans le [labo](../../../../atelier_luma/labo_citadelle/LISEZ-MOI.md#la-dernière-porte). Ce nouvel essai reste à juger. Les neuf socles, la paire de brasiers et la répartition des chutes sont propres à cette planche. Les animations sont proposées pour le labo.

**Raccorder l’assise quand le virage revient vers le spectateur.** La [pierre du Port](../../../../atelier_luma/labo_citadelle/dessin/port/creneaux.cjs) fournit les faces et le biseau. Même avec des dessus bien orientés, dessiner tous les blocs au premier plan a masqué la dalle basse entre eux. Dans [les remparts](../../../../atelier_luma/labo_citadelle/dessin/porte/remparts.cjs), repérer d’abord le côté où l’on voit la joue du bloc voisin. Repasser le dessus du muret et son chant sur le bas de cette joue. Près de l’entaille, la dalle arrive sur le bloc de droite entre les abscisses 716 et 741. Elle repart sur le bloc de gauche entre 943 et 978. Masquer les plantes et vérifier que le bord rose se poursuit jusqu’au contact des deux pierres, avec une ombre courte au raccord.

**Préserver les jours et les reflets.** Au premier passage, la corniche des [tours rondes](../../../../atelier_luma/labo_citadelle/dessin/porte/chateau.cjs) rognait les sommets des fenêtres. Faire varier la hauteur du bandeau d’appui indépendamment du diamètre de la tour. Contrôler les fenêtres du centre et des deux extrémités, où la courbure rapproche les bandeaux. Pour le [pavage en retrait](../../../../atelier_luma/labo_citadelle/dessin/porte/terrasses.cjs), tracer les médiatrices entre centres décalés, puis comprimer les cellules en hauteur. Le rapport de 0,407 utilisé ici traduit la perspective de cette planche. La première reconstruction appliquait aussi cette trame aux marches exposées. Elle répartissait les reflets trop régulièrement et les joints se terminaient en plein bloc.

**Retrouver le marbré du sol.** Sur le [pavage repris à la main](../../../../atelier_luma/labo_citadelle/dessin/porte/marbre.cjs), distinguer trois échelles. Une lumière commune traverse plusieurs pavés. Chaque pierre présente une légère variation de teinte et quelques-unes seulement portent un éclat triangulaire dont la limite traverse leur dessus. Dans Godot, projeter les sommets communs, interpoler les couleurs avec `draw_polygon()` et découper les facettes dans leur pierre avec `Geometry2D.intersect_polygons()`. Atténuer le joint entre deux demi-teintes. Sous la herse, orienter les joints comme sur les autres pavés et conserver la succession jaune, corail, framboise, violet jusque dans les creux. Vérifier en miniature que les dalles les plus claires forment encore des groupes, notamment entre les deux socles de chaque virage.

**Relier le dessus au flanc.** Définir les angles éclairés, leur pied et le léger arrondi entre deux angles. Échantillonner une seule fois cette courbe pour le dessus, le bord haut des faces et le masque du biseau. Le joint qui atteint un angle continue sur le flanc, en suivant le dévers de la pierre. Faire varier l’épaisseur du reflet en déplaçant son bord intérieur. Le laisser mourir dans le décroché, puis repartir sur la dalle suivante. Dans cette image, sous le socle de droite de la montée centrale, le dessus vers (1062, 545) est lilas `#9551C0`, le flanc vers (1058, 583) indigo `#422A7F` et le petit retour vers (1098, 561) violet sombre `#311F6E`. Ces tons et ces positions servent à contrôler ce modèle.

**Contrôler le raccord avec le décor.** Sous la [plante du gradin](../../../../atelier_luma/labo_citadelle/dessin/porte/jardin.cjs), une ombre elliptique trop large éteignait la dalle rose. Séparer le contact court sous les feuilles de l’ombre portée sur le palier inférieur et garder les deux avec la plante. Comparer à taille native en vue terrain, puis avec la plante. Le reflet doit rester interrompu au même angle et la base du mur doit laisser voir la première dalle claire en contrebas.

**Ancrer une flamme et régler le recouvrement d’une chute.** Placer le pivot de la [coupe](../../../../atelier_luma/labo_citadelle/dessin/porte/feux.cjs) au centre de son ouverture. Le [shader](../../../../atelier_luma/labo_citadelle/flamme.gdshader) lit la hauteur à partir de ce pivot. Les cinq premières unités restent fixes puis l’amplitude augmente progressivement jusqu’à la pointe. Le [contrôle](../../../../atelier_luma/labo_citadelle/verifier.gd) compare deux instants sur la flamme, puis sur le rebord et le pied qui doivent rester identiques. Pour la lave, le premier banc de nuages remontait jusqu’au coude du jet gauche. En vue terrain, suivre les deux rives du jet après le pli. Abaisser la crête locale jusqu’à voir une longueur de rideau suffisante pour lire sa direction. Garder le nuage sur son propre calque devant le mur quand on masque le décor.

**Retourner un accès.** Dans la [serre de la porte](../../../../atelier_luma/labo_citadelle/dessin/porte/serre.cjs), orienter le seuil vers le filet de la piste, puis placer le dôme à partir de ce seuil. Un miroir de toute la serre du Pont des chaînes déplaçait aussi la parabole et le fanion. Séparer ces pièces permet de conserver leur orientation et de découper l’ombre au bord du chemin.

### Les Orgues de braise

[Ouvrir la planche](images/citadelle/orgues.png). Sous la longue ligne droite de la [Forge suspendue](images/citadelle/forge.png), une marche basse laisse passer le lacet suivant. Ici, toute la hauteur entre les deux branches de l’épingle sert à creuser une cuvette. Les orgues s’étagent à gauche derrière la serre. À droite, la brume remonte devant la paroi du fond et disparaît derrière le talus des socles. Garder cette trouée pour voir jusqu’où descend la roche.

**Suspendre les prismes.** La voûte violette découpe d’abord une grande ouverture sur l’éclipse. Devant elle, décaler les prismes en profondeur. À gauche, deux fûts minces dépassent sous un seul bloc large. Pour passer du sol au plafond, retourner verticalement le polygone aplati du sommet. Son angle avant pointe maintenant vers le haut. Prolonger les deux pans adjacents jusqu’au bord du cadre avec `draw_polygon()`. Teinter le dessous de carmin et éclairer le biseau tourné vers l’ouverture. Sur le bloc à droite de la planète, à la ligne 81, le pan gauche est déjà fuchsia `#CA3789` quand le droit reste prune `#54165C`. Inverser cet éclairage de l’autre côté de la voûte.

**Régler le rythme des chutes.** De gauche à droite, les plis lumineux descendent aux lignes 393, 474 et 524, les impacts à 596, 608 et 627 environ. Les rideaux mesurent 32, 22 puis 16 px de large. Ici, chacun tombe d’environ six fois sa largeur. Entre les deux derniers, une colonne sèche remonte au-dessus des deux sources et rompt la pente régulière.

Sur le bord droit de chaque sommet, ouvrir une petite encoche et faire déborder la lave en arrondi. Placer l’impact à la verticale du pli dans le repère du décor. Avec `lerp()`, interpoler les bords du jet entre ces deux hauteurs pour ajouter une rangée de sommets à mi-course. Y resserrer le filet jaune qui sépare les deux bandes orange. L’élargir aux extrémités et faire remonter des pointes claires depuis le pied.

**Fondre les bassins dans la même nappe.** Peindre d’abord la lave basse et les rides du dernier jet. Devant elles, monter le palier du milieu, puis le plus haut à gauche. La tranche rouge mesure encore 32 px à l’abscisse 588, 22 px à 725, puis s’efface sous le dernier impact. Partir de deux points voisins du rebord pour descendre un mince trop-plein jusqu’au filet jaune qui contourne le pied. Sans les jets, on doit encore lire l’escalier. Si la coulée latérale vient de ce bassin, garder le raccord caché derrière le rocher qui domine la serre.

**Réunir les fûts dans le virage.** À l’intérieur du coude droit, décaler les pans vers le creux pour dégager les deux socles étagés. À l’aplomb du second, à l’abscisse 1 394, environ 23 px de dessus violet séparent l’ombre de la cassure. Pour le retour, réunir les sommets sous les deux socles côte à côte. Dans [`massif()`](../../../../atelier_luma/commun/roche.cjs), conserver les angles de chaque fût sur la crête et fermer l’ensemble avec un seul contour arrière. Laisser les joints s’éteindre dans les facettes du sol avant la piste.

### Le Sablier des cendres

[Ouvrir la planche](images/citadelle/sablier.png). Dans les [Orgues de braise](images/citadelle/orgues.png), la cuvette s’éclaire à hauteur de piste. Ici, le fond violet du creux détache la serre au cœur de la spirale. Le jaune se concentre en hauteur, dans le sablier à gauche et autour de l’éclipse à droite. Entre les deux, le sommet du plateau s’abaisse jusqu’à laisser passer une langue de brume rose.

**Souffler le verre.** Pour approcher le bord gauche du verre, placer trois points de `Curve2D` en (357, 92), (416, 168) et (347, 256). Donner au premier une poignée sortante de 48 px vers le bas. Au col, régler les deux poignées verticales à 15 px de part et d’autre du point. Remonter la dernière poignée de 57 px. Réfléchir le profil autour de la verticale d’abscisse 429 puis rentrer le point supérieur droit de 3 px. Prolonger les deux ventres sous les bagues d’or.

Sur un voile violet translucide, poser un mince contour pêche puis deux reflets larges qui épousent la courbure. Pour chaque point du profil, prendre entre 60 et 80 % de sa distance à l’axe et relier les paires successives par `draw_polygon()`. À la ligne 92, le reflet gauche reste bleu `#585BBB`, le droit atteint le lilas `#C4B8E6`. Les interrompre au col pour laisser la lumière du sable traverser le verre.

**Joindre les deux réserves.** Creuser légèrement le milieu de la surface haute vers la ligne 130. Rapprocher ses bords le long du verre puis les prolonger en un filet de 6 px jusqu’au sommet du tas vers (431, 231). De là, ouvrir les facettes jaunes en éventail jusqu’à la bague basse. Garder les grains détachés dans le halo orange de part et d’autre du filet. Pour animer l’écoulement, déplacer ce sommet et l’extrémité du filet avec le même point. Les reflets restent solidaires du verre.

**Enchâsser le sablier.** Faire passer le grand arc étoilé derrière la coiffe et les deux ruines. Laisser du ciel entre les montants cintrés et le verre. Au pied, le montant droit passe derrière le tambour violet. Le gauche le recouvre et repose sur une dalle surélevée qui interrompt le premier gradin. Prolonger les marches dans l’ombre à gauche, face au coude de la piste.

**Refermer le muret en pointe.** Depuis la plante rouge, amener le parapet arrière vers la serre. Au premier plan, suivre le bord intérieur du virage avec une seconde rangée de créneaux de plus en plus bas. Réunir les deux dessus sur une même dalle dorée. À l’abscisse 782, il reste 8 px de sol entre le pied du mur et le filet clair de la voie. Si les deux roses se rejoignent, raccourcir l’avancée en ramenant cette dalle vers la plante.

**Tailler l’étoile en relief.** Sur la clé de l’arche du premier plan, un cercle de cuivre passe derrière les quatre branches. Pour approcher leur envergure de 120 × 115 px, placer les pointes horizontales à 60 px du centre et les verticales à 58 px. Intercaler entre deux pointes un angle rentrant à 14 px de l’axe vertical et 11 px de l’axe horizontal. Dans `draw_polygon()`, relier au centre chaque paire de sommets voisins pour pouvoir teinter séparément les huit triangles. Éclairer les facettes du haut à gauche en jaune crème, celles du bas en cuivre brun. Sur le grand arc du fond, réduire l’étoile au tiers et aligner deux pointes sur la tangente locale.

### Le Port des ombres

[Ouvrir la planche](images/citadelle/port.png). Dans les [Îlots enchaînés](images/ilots.png), les socles se détachent sous les arches. Ici, ils se regroupent dans les coudes et sur les quais. Entre la diagonale et la ligne droite du bas, quatre ouvertures laissent remonter le rose des nuages. Le dirigeable à droite équilibre le château et l’éclipse à gauche. Un seul fil le rattache au virage.

**Effacer une marche en biais.** Entre les deux branches de l’épingle du haut, garder les socles côte à côte sur un même replat. Sous le premier socle à l’abscisse 674, le dessus finit à la ligne 487. Il reste 13 px de paroi avant le filet jaune. Sous le second, à 778, la diagonale cache la cassure et passe à 6 px de l’ombre. Prolonger la marche derrière le tablier pour pouvoir déplacer ce raccord sans laisser de trou.

**Étager les arcades.** Pour adapter la [voûte des îlots](../../../../atelier_luma/commun/viaduc.cjs), partager une pile et son chapiteau d’or entre deux travées. Sur une traversée générée, échantillonner la `Curve2D` de part et d’autre de [`pont.abscisse`](../../../../scripts/presentation/map/terrain/pont.gd). Décaler les points d’une demi-largeur de piste suivant la normale tournée vers l’avant, dans le plan du sol, puis les reprojeter. Sur la planche, à 696, 828, 962 et 1 100 px du bord gauche, descendre de 42 à 44 px depuis le milieu du filet clair pour trouver les sommets intérieurs des arches, aux lignes 573, 546, 518 et 505. Relier chacun aux deux chapiteaux voisins par deux quarts d’ellipse de hauteurs différentes. Garder les piles verticales. Sur une pente plus forte, vérifier que les 20 px de voussoirs passent encore sous les dalles du tablier.

**Creuser les ouvertures.** Reprendre l’arc intérieur plus étroit et plus bas dans l’ombre. Relier les deux profils par bandes avec `draw_polygon()`. Sous la troisième arche à l’abscisse 962, passer du prune `#201349` à la framboise `#6D1D64` avant le bord net du nuage. Faire déborder une bosse devant le pied de la pile centrale. Rabattre le quai bas devant l’ensemble. À l’abscisse 800, une douzaine de pixels de sol violet séparent encore le nuage de la piste. Sur la façade proche, élargir les arches et faire saillir une clé dorée entre les merlons.

**Gonfler le dirigeable.** Derrière le ballon, ouvrir trois nervures sombres en éventail et creuser deux festons rouges entre leurs pointes. Pour l’enveloppe, faire converger les bandes de toile vers (1205, 130) et (1514, 134). Décaler les crêtes des bandes entre les deux sangles. À l’abscisse 1 380, passer du rose `#FC2161` au carmin `#B10358` puis au prune `#5C0649`. Ramener un filet d’or sur le nez et sous le ventre. Cintrer les sangles vers la gauche, les élargir à 22 px sous les boucles carrées et les faire passer derrière le plat-bord de la nacelle.

**Amarrer la nacelle.** Pour approcher le câble, reprendre une seule des courbes de [`_cable()`](../../../../scripts/presentation/hud/factory_arms.gd). De l’attache `a` (1398, 260) au fût `b` (1524, 331), choisir `c = Vector2(lerpf(a.x, b.x, 0.42), b.y)`. Échantillonner `a.lerp(c, t).lerp(c.lerp(b, t), t)` de 0 à 1. Dessiner le fil prune puis un trait d’or plus fin décalé de 2 px vers le haut. Cacher le bout sous la coiffe de la borne. Si la nacelle oscille, recalculer `a` et `c` dans le repère du décor. Le câble doit toujours arriver à l’horizontale sous la coiffe. Sur la grosse borne de gauche, la chaîne s’accroche plus bas, à la place d’un rivet.

#### Le Port des ombres dans le labo de la Citadelle

Comparer [la planche de l’auteur](images/citadelle/port.png), [la reconstruction Godot](images/citadelle/port-labo.png) et [le terrain isolé](images/citadelle/port-terrain.png) dans le [labo](../../../../atelier_luma/labo_citadelle/LISEZ-MOI.md). La reconstruction est un essai à juger. Les neuf socles, la disposition des quatre travées et les mouvements sont propres à cette maquette.

**Raccorder un tablier en pente.** Dans le premier essai, la diagonale cachait un dessus violet uni terminé par une coupe droite dans le virage. Masquer la piste pour voir où les dalles doivent rejoindre la rive. Dans [le profil](../../../../atelier_luma/labo_citadelle/dessin/port/piste.cjs), conserver pour chaque point le bord avant, sa pente et la largeur projetée. Interpoler le bord avec les tangentes de ses deux extrémités, puis en déduire le bord arrière. Réutiliser les deux séries de points pour le [pavage du viaduc](../../../../atelier_luma/labo_citadelle/dessin/port/viaduc.cjs). Fondre le liseré arrière dans le pavage aux deux extrémités. Sur la face avant, laisser les joints traverser les 10 px de tranche avant de les arrêter sur l’ombre continue sous les dalles.

**Faire passer la route derrière la pierre.** Dans [les remparts](../../../../atelier_luma/labo_citadelle/dessin/port/remparts.cjs), les merlons proches des deux accès au tablier mordent sur le filet rose. Les dessiner au-dessus de la piste avec un enfant du quai dont le `z_index` dépasse celui de la piste. Leur visibilité suit ainsi le relief. Sous les voûtes du premier plan, l’ombre portée du parapet coupait les trois clés dorées. Dessiner cette ombre avant les clés, puis ramener les merlons devant la façade. Contrôler à la fois la saillie des clés et le recouvrement du pied des piles en vue terrain.

**Faire tourner les créneaux avec le quai.** Le premier rendu du Port a été signalé comme peu fidèle dans le coude de la chaîne. Les merlons avaient tous le même dessus incliné et semblaient posés devant le mur. Dans [le dessin corrigé](../../../../atelier_luma/labo_citadelle/dessin/port/creneaux.cjs), repérer les quatre coins de chaque dessus et les pieds des trois arêtes visibles. En descendant le virage, suivre le coin le plus proche. Sur le bloc à l’abscisse 190, il partage le dessus en 20 et 32 px de largeur apparente. Au bloc suivant, les largeurs passent à 24 et 22 px, puis à 28 et 15 px. L’arête au premier plan change ainsi de côté par rapport au centre du bloc. À chaque intervalle, prolonger la dalle basse jusque dans la face du merlon voisin, à mi-hauteur. Le pied du mur se lit alors comme une courbe continue.

Sur la silhouette extérieure, faire descendre le reflet pêche du dessus sur le pan gauche, l’interrompre sous la console puis le reprendre au ressaut suivant. Réserver le jaune le plus large au coin qui se détache sur les nuages. À l’arrière, aplatir les dessus à mesure que le parapet devient frontal. Reprendre [les mêmes sommets](../../../../atelier_luma/labo_citadelle/dessin/port/remparts.cjs) pour terminer le sol derrière le parapet. Masquer le décor pour vérifier qu’aucune bande de sol ne dépasse dans le ciel et que la chaîne ne cachait pas une cassure au pied du mur. Cette correction reste à faire juger.

**Garder un trait fin en mouvement.** Placer le pivot du [dirigeable](../../../../atelier_luma/labo_citadelle/dessin/port/aerostat.cjs) sur le piton. L’hélice hérite du roulis, le fil et la borne restent dans le repère du décor. Dans le rendu Godot à la taille de la planche, les deux `Line2D` seuls donnaient des marches près de la borne. Dans [`_fil()`](../../../../atelier_luma/labo_citadelle/port.gd), étirer une texture de dégradé perpendiculairement au fil. Garder la zone centrale opaque de 30 à 70 % et faire tomber l’alpha aux deux bords. Ici les largeurs de 6,3 et 3,65 px incluent le fondu. Le [contrôle](../../../../atelier_luma/labo_citadelle/verifier.gd) suit les deux extrémités et la tangente d’arrivée pendant douze secondes. Examiner aussi le coude à taille réelle, car un câble bien arrimé peut encore scintiller.
