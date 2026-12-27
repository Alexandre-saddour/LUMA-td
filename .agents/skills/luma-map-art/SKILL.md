---
name: luma-map-art
description: "Direction artistique des cartes 2D de LUMA dans Godot. Utiliser pour étudier un biome, créer, refaire ou critiquer visuellement une map, son relief, ses chemins, ses ponts ou ses décors, et transposer une référence sur une carte jouable. Hors équilibrage pur, correction de trajectoire seule, tours, HUD et narration."
---

# LUMA · Composer le terrain

Le terrain doit encore avoir du caractère et de la profondeur une fois la piste, les socles et les accessoires masqués. Composer les volumes pour la carte réelle. Appliquer les principes de profondeur à tous les biomes. Choisir la matière, les formes et la lumière dans les références du biome cible.

## Choisir les références avant de dessiner

Lire la section « Cartes de LUMA » de [AGENTS.md](../../../AGENTS.md). Pour une discussion ou une critique, s’en tenir à l’analyse demandée. Pour une maquette, rester dans un labo indépendant. Pour une retouche de campagne, enregistrer l’état initial **avant toute modification** selon le [guide Godot](references/godot.md).

**Carte de campagne.** Depuis la racine du projet, lancer [biome.gd](scripts/biome.gd) avec les numéros visés, par exemple pour deux cartes de biomes différents.

```sh
godot --headless --path . --script res://.agents/skills/luma-map-art/scripts/biome.gd -- 21 26
```

Le script lit la campagne sans lancer de partie. Pour chaque carte, lire le nom du biome et ouvrir uniquement la `fiche` indiquée. La clé vient de `Chemin.profil` dans `content/terrains/<clé>.tres`. En cas de doute, suivre le registre jusqu’à la scène, vérifier `level.biome`, le profil et le fond `Decor/Ile`. Le numéro, le nom de la carte et le bestiaire ne suffisent pas. Traiter chaque biome séparément, même dans une demande groupée.

**Étude, nouveau biome ou changement de thème explicite.** Partir de la direction demandée et des images fournies. Consulter `references/biome-<clé>.md` si la clé est connue. La [fiche Citadelle](references/biome-citadelle.md) concerne uniquement `citadelle`. Si une image d’un autre biome illustre un détail, préciser ce qu’on en reprend, par exemple l’appui du pont. Redessiner les matériaux et l’éclairage dans le biome cible. Sur une planche mixte, isoler les vues qui correspondent à la demande.

Pour retrouver une planche par sujet, consulter le sommaire de la [Banquise céleste](references/biome-glace.md), de la [Citadelle de l’éclipse](references/biome-citadelle.md) ou des [Jardins du couchant](references/biome-couchant.md). Ouvrir les images utiles au motif choisi. Les mesures de chaque étude se lisent à la définition de son original. Pour changer d’échelle, rapporter par exemple la portée d’une arche à la largeur de la voie au même endroit.

**Sans fiche ou en cas de désaccord.** Ouvrir les références fournies, le fond, les éléments d’atlas du biome et la capture de la carte selon leur disponibilité. Distinguer l’état existant d’une cible approuvée. Ne charger aucune fiche par défaut. Si deux directions restent possibles et que ce choix conditionne le dessin, demander une précision.

Ouvrir réellement les images avec l’outil de visualisation local. Les liens Markdown n’affichent pas leur contenu à l’agent. Relever le point haut, son pied, la zone calme, le passage le plus contraint et les indices de matière propres à ce biome. Signaler les sources manquantes sans inventer d’observation.

## Réserver le terrain au jeu dans tous les biomes

Pour une nouvelle carte ou une refonte du tracé, commencer par les **voies et les socles**, avec les commandes du jeu à leur taille réelle. Examiner un premier tracé sans décor. Tester jusqu’où les virages, les défenses et les croisements peuvent s’étendre sur les côtés et au premier plan. Une longue bande vide mérite un essai de parcours dans cette zone. Vérifier qu’il apporte une décision de placement, une seconde occasion de tir ou une meilleure lecture des voies. Éviter les détours de remplissage.

- Le décor s’adapte à cette surface. Au besoin, prolonger le sol jusqu’au bord de l’image, couper le bas des falaises, ouvrir une pente ou déplacer un accessoire. Un pont peut rendre une faille lisible avec très peu de vide. Laisser de l’air entre les actions sans réserver une bordure décorative tout autour du jeu.
- Contrôler [l’emprise des voies](references/godot.md#mesurer-la-place-des-routes) avant le relief, puis dans le rendu jouable. Un portail, un socle isolé ou un zoom de caméra ne suffisent pas à utiliser une marge pour le parcours. Signaler les grands espaces conservés et leur intérêt pour le jeu ou la lisibilité. Les dimensions de la 29 illustrent un cas particulier.
- Lors d’une simple retouche visuelle, conserver la géométrie existante. Si le tracé laisse de la place, dégager cette surface pour une prochaine révision et distinguer tout essai de parcours de la version de campagne.

## Composer librement avec les motifs du biome

Pour une création libre, puiser dans les références et les labos du biome comme dans une bibliothèque de motifs. **Chaque motif peut apparaître zéro, une ou plusieurs fois.** Choisir sa quantité indépendamment des autres. Un motif peut suffire à donner son caractère à la carte, et le relief seul peut aussi porter la composition.

Combiner des éléments de plusieurs études en conservant la matière, la palette et la lumière du biome. Adapter la taille, l’orientation et la position de chaque élément aux voies, aux socles et aux zones de repos. Une répétition ou une symétrie observée dans un labo reste un choix local. Vérifier les liens physiques entre les éléments retenus, par exemple l’appui d’un pont sur ses deux rives.

Les consignes explicites de l’auteur priment. Pour une reproduction fidèle, reprendre les quantités et la disposition du modèle demandé.

**Comparer deux compositions.** Chercher dans le même biome deux images où une forme de piste voisine laisse un vide semblable. Cacher mentalement les accessoires et suivre ce qui traverse ce vide, par exemple la lumière sous un pont ou le flanc qui s’amincit entre deux lacets. Relever où le regard passe encore et où le premier plan coupe la vue. Pour guider un nouveau dessin, indiquer quel bord peut bouger, quel raccord doit rester solidaire et ce qui doit continuer à se lire en miniature. Le [guide Godot](references/godot.md#relier-un-motif-à-la-géométrie-du-jeu) précise les appuis fournis par la scène.

## Composer à la main, calculer les détails

1. **Trouver une idée propre à l’île.** Examiner le tracé et les groupes de socles ensemble. Pour une refonte, envisager plusieurs répartitions des hauteurs. Choisir celle dont la silhouette reste lisible de loin et qui laisse de grands espaces de repos. Préciser quelle zone restera volontairement calme.
2. **Dessiner le sol nu.** Définir les grandes surfaces, puis le sommet et le pied de chaque paroi dans la vue en trois quarts. Faire mourir certaines arêtes dans la plaine, varier la hauteur et l’inclinaison des faces. Raccorder les masses par des paliers, des pentes ou un creux commun. Éviter la répétition d’un obstacle fermé sous chaque emplacement.
3. **Donner une lumière commune.** Distinguer plan supérieur, flanc et ombre de contact au pied. Réserver les arêtes lumineuses aux orientations et sources qui les justifient. Sur une marche basse, dessiner séparément l’arête et le pied. Vérifier à fort zoom que le dessus se détache du flanc et que l’ombre suit les creux du pied. Tester la lecture du terrain dès ce stade.
4. **Réintégrer la piste et les vrais socles.** Suivre les deux bords de chaque voie jusqu’à la base, en alternant sol nu et piste visible. À niveau constant, faire mourir les parois avant l’accotement. Si la route change de niveau, montrer la pente et ses deux raccords. Dans une tranchée, faire porter une ombre à la rive arrière sur le bord de piste. Garder les flèches et les silhouettes lisibles. Attacher ombres et détails mobiles à leur propriétaire. Préserver la liberté de déplacer ultérieurement un socle ou une courbe.
5. **Pour une traversée**, dessiner le vide ou le cours d’eau continu et les deux rives avant l’ouvrage. Séparer ce qui se voit sous la chaussée, ce qui la borde et le terrain qui passe devant les piles. À taille de jeu, vérifier qu’on peut suivre du regard la faille ou l’eau de part et d’autre du pont et sous le tablier. Si la profondeur disparaît, revoir l’ouverture et le chevauchement des plans avant d’élargir la faille. Pour tester la modularité, déplacer la traversée dans une copie de travail et inspecter les raccords, les appuis et les éventuelles empreintes. Sur des îlots suspendus, contrôler aussi le déplacement des supports liés aux socles.
6. **Ajouter les accents utiles.** Une plante au pied d’une falaise donne l’échelle. Une fissure indique une rupture. Enlever les détails qui répètent une information ou remplissent seulement un vide. Dessiner par code et précalculer les couches statiques quand c’est adapté au travail demandé. Garder les éléments animés séparés.

## Vérifier par l’image

Ouvrir les rendus réellement produits. Examiner le terrain isolé, le plateau complet, un raccord difficile au zoom du jeu et, pour une carte jouable, la préparation puis le combat. Comparer à cadrage constant et en petit format. Avec une référence de géométrie différente, comparer la hiérarchie des plans, la lumière et le rythme des vides. Au même cadrage, [localiser les écarts](references/godot.md#localiser-les-écarts) avant de retoucher une forme ou une couleur.

Si le sol redevient plat, si les parois flottent ou si toutes les boucles se ressemblent, reprendre les grandes formes avant de peaufiner. Vérifier de nouveau les zones corrigées. Les contrôles de géométrie ne mesurent pas la qualité du dessin.

Livrer les vues utiles, nommer les choix et les écarts restants, indiquer ce qui est dessiné par code, réutilisé, testé en labo ou déployé. Garder les autres cartes intactes hors demande explicite.

## Enrichir le skill après une étude

- Distinguer ce que montre l’original, la méthode envisagée et ce qu’un rendu a permis de vérifier. Lorsqu’un redessin révèle un défaut reproductible, compléter le passage concerné avec le symptôme, sa cause, la correction et le moyen de la contrôler. Relier la fiche au code et au rendu correspondant. Une même planche peut avoir plusieurs maquettes.
- Pour une série d’études visuelles avec reproduction, donner accès au labo avant/après dès la livraison. Ouvrir la comparaison sur l’original à gauche et la scène Godot à droite, avec cadrage commun et séparation mobile. Pour les 21 planches de la Banquise, de la Citadelle et des Jardins, voir le [labo Avant-après](../../../atelier_luma/labo_etudes/LISEZ-MOI.md). Vérifier que chaque scène se lance aussi sans sa référence.
- Créer ou compléter la seule fiche `references/biome-<clé>.md` concernée. Conserver les visuels nouveaux dans `references/images/<clé>/` ou lier les originaux stables du dépôt. Consigner les silhouettes, les matières, la palette, les sources de lumière, les motifs et les limites de réemploi observés. Distinguer l’identité du biome des choix propres à une carte.
- Séparer les références de l’auteur, les essais de labo, les retours confirmés et les tentatives écartées. Indiquer ce qui reste à juger. Réserver ce guide commun aux principes utiles indépendamment du matériau.
- Relancer `biome.gd -- tous` avec la commande ci-dessus en remplaçant les numéros par `tous`. Vérifier que la nouvelle fiche apparaît uniquement pour son profil et qu’une autre carte conserve ses propres références.
