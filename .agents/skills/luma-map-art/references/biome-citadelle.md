# Citadelle de l’éclipse

Profil [citadelle](../../../../content/terrains/citadelle.tres) · [fond d’île](../../../../assets/atlas/citadelle/ile.png). Les terrasses, les failles, les îlots, la Fracture et les Forges explorent différentes compositions du même biome.

Pour une carte dense ou une traversée, ouvrir en premier [La Fracture validée](images/citadelle/fracture-29-validee.png), [son terrain nu](images/citadelle/fracture-29-terrain.png) et [ses ponts](images/citadelle/fracture-29-ponts.png). Pour des terrasses, ouvrir la référence, le terrain isolé, sa reconstruction complète puis le comparatif des deux essais écartés. Pour une reproduction précise, la planche demandée prime sur les autres variantes.

La roche bleu nuit à violette forme de grandes surfaces calmes, avec des pans plus sombres en façade. Les accents chauds viennent du ciel de l’éclipse, des fenêtres ou de la lave. Déterminer quelle source éclaire une arête avant de la souligner. Une fissure, une plante rouge, une chaîne ou un engrenage n’appartient qu’à la composition qui le justifie.

Les exemples ci-dessous documentent les choix de l’auteur du jeu. La Citadelle du labo a été jugée « beaucoup mieux », avec des finitions encore à faire. Les deux versions antérieures de la 26 ont été écartées. Le rendu actuellement chargé par une scène peut donc servir d’état initial sans servir de cible artistique.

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
