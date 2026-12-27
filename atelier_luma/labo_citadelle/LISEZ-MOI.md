# Labo de la Citadelle de l’éclipse

Double-cliquer sur `Labo de la citadelle.command` à la racine du jeu, ou ouvrir [labo.tscn](labo.tscn) puis appuyer sur F6 dans Godot 4.7. Le labo s’ouvre sur **La Dernière Porte** en mode comparaison. Utiliser **←** ou **→** pour circuler entre cette carte, **Le Port des ombres**, **Le Pont des chaînes** et **Les Terrasses**. Le cadrage, le séparateur et les calques visibles restent en place. Les quatre maquettes fonctionnent sans modèle, campagne, sauvegarde ni vagues.

## Comparer

- **1**, **2** et **3** affichent la reconstruction, le comparateur et la référence. Déplacer la ligne verticale en mode comparaison. L’image fournie est à gauche.
- Maintenir **Espace** pour examiner la référence au même cadrage. La molette, le pincement ou le double clic permettent de zoomer. Glisser pour se déplacer.
- **T** isole le terrain et rétablit ensuite les calques visibles. Les boutons commandent séparément les terrasses, la piste, les socles, les détails et les accès.
- **0** recentre la vue. **Tab** masque la barre. **R** rétablit l’affichage initial. **Échap** quitte la vue agrandie puis le labo.

## La Dernière Porte

La [scène autonome](porte.tscn) assemble les [onze calques](calques/porte) avec le portail du Pont des chaînes, les neuf `BuildSlot` et la planète de l’atlas. Le [plan](dessin/porte/plan.json) fixe les accès, les socles, les deux brasiers et les déversoirs. Le [précalcul](dessin/porte/calculer.cjs) travaille à deux fois la définition du [modèle](modeles/porte.png). La grande herse appartient au fond. Le trajet commence au portail en spirale.

- **T** laisse apparaître le [château](dessin/porte/chateau.cjs), les [terrasses pavées](dessin/porte/terrasses.cjs), les [remparts](dessin/porte/remparts.cjs) et les [chutes de lave](dessin/porte/feux.cjs). Le [marbre des paliers](dessin/porte/marbre.cjs) se voit particulièrement bien devant la herse et entre les socles des deux virages. Suivre la coupe sous le sommet de la piste, entre les deux retours de mur. À droite, zoomer sous la plante rouge pour vérifier les joints entre les dalles et les faces verticales. Le nuage du premier plan passe devant la chute de gauche.
- **Décor** commande les plantes, les brasiers, le vol et les lueurs. **P** suspend ou relance les mouvements, interprétés à partir de la planche fixe. Appuyer sur **R**, **P** puis **2** pour comparer à l’instant initial. **Accès** masque la [serre](dessin/porte/serre.cjs) et la spirale.

## Le Port des ombres

La [scène autonome](port.tscn) assemble les [calques](calques/port) précalculés à deux fois la définition du [modèle](modeles/port.png). Le [plan](dessin/port/plan.json) donne les positions des neuf socles, des accès, des piles et des éléments d’amarrage. **P** suspend ou relance l’animation. Pour retrouver les positions initiales dans le comparateur, appuyer sur **R**, puis **P**, puis **2**.

- **T** laisse les [remparts](dessin/port/remparts.cjs), le [viaduc](dessin/port/viaduc.cjs), le quai et la chute de lave devant le [ciel](dessin/port/horizon.cjs). Masquer uniquement **Piste** pour inspecter les raccords du tablier. Ses dalles et les deux bords de la [diagonale](dessin/port/piste.cjs) suivent le même profil.
- **Décor** commande le [dirigeable](dessin/port/aerostat.cjs), les [bornes et la chaîne](dessin/port/amarres.cjs), les [plantes](dessin/port/jardin.cjs), les lumières et les chauves-souris. Le [câble](port.gd) suit la nacelle. Le mouvement est une interprétation de la planche fixe.
- Le port et le pont partagent les [accès](dessin/chaines/acces.cjs), le dessin du [socle](dessin/chaines/piste.cjs), la planète de l’atlas et le [code des motifs communs](maquette.gd). Le [précalcul du port](dessin/port/calculer.cjs) dessine les douze autres calques sans lire le modèle.

## Le Pont des chaînes

La [scène autonome](chaines.tscn) est dessinée à partir du [plan](dessin/chaines/plan.json). **P** suspend ou relance le vol des chauves-souris et la lumière des quatre fleurs. Pour retrouver les positions du [modèle](modeles/chaines.png), appuyer sur **R** puis **P**. Le mouvement est une interprétation de la planche fixe.

- En vue **1**, masquer **Piste** pour dégager le ciel sous les [deux boucles](dessin/chaines/pont.cjs). Les deux bords des [lacets](dessin/chaines/piste.cjs) et les quatre potelets sont dessinés pour cette traversée. La poutre, ses rivets, ses appuis et les chaînes ont un seul pivot dans [la scène](chaines.gd).
- **T** laisse voir le [gouffre et ses terrasses](dessin/chaines/relief.cjs). Chaque arête des [pans de basalte](dessin/chaines/basalte.cjs) rejoint la surface qui la porte. Les îlots dans la brume sont dessinés dans le [ciel](dessin/chaines/ciel.cjs). Le [château](dessin/chaines/chateau.cjs) et la planète de l’atlas restent à l’horizon.
- **Décor** commande [les feuillages, les bannières et les fleurs](dessin/chaines/jardin.cjs) ainsi que les chauves-souris. **Accès** masque la [serre et le portail](dessin/chaines/acces.cjs). **Socles** enlève les neuf `BuildSlot` et leurs ombres. Le [précalcul](dessin/chaines/calculer.cjs) contrôle la marge de chaque calque et la position des socles par rapport aux deux virages.

## Les Terrasses

[La maquette](citadelle.gd) assemble les illustrations du jeu et les calques transparents de [calques](calques). Ses 13 emplacements utilisent le composant `BuildSlot` et le dessin `assets/atlas/citadelle/socle.svg`. Le repère de composition est de 1 672 × 941 pixels. [La visionneuse](labo.gd) est seule à charger le modèle en jeu. La maquette et les dessins sont indépendants du fichier `reference.png`.

Les contours et les hauteurs ont été dessinés sur mesure d’après l’image. [Le sol](dessin/sol.cjs) délimite la zone de roche à l’intérieur de l’île. [Les terrasses](dessin/terrasses.cjs) donnent les sommets et les pieds des parois. [La piste](dessin/piste.cjs) et [les accents](dessin/details.cjs) sont sur leurs propres calques. Ces formes fixes permettent de juger les volumes de la référence. Pour en faire une carte jouable, il faudrait définir les courbes de déplacement et rattacher le relief à la géométrie de jeu.

Les [pinceaux](../commun/pinceaux.cjs), le [basalte](../commun/roche.cjs), le [rendu de la piste](../commun/piste.cjs) et la [visionneuse](../commun/visionneuse.gd) sont partagés avec le [labo des failles](../labo_failles/LISEZ-MOI.md). Les silhouettes et les placements restent propres à chaque étude.

## Refaire les captures

Lancer depuis la racine du projet avec un affichage graphique. La seconde commande rassemble les captures dans un fichier HTML autonome.

```sh
godot --path . --script res://atelier_luma/labo_citadelle/verifier.gd
node atelier_luma/labo_citadelle/dessin/apercu.cjs
```

Ouvrir `build/labo-citadelle/Porte.html` pour la porte, `build/labo-citadelle/Port.html` pour le port, `build/labo-citadelle/Chaines.html` pour le pont et `build/labo-citadelle/Citadelle.html` pour les terrasses. Le dossier `porte/` comprend `Brasiers.png` pour examiner le feu à un autre instant et `Sans-decor.png` pour contrôler la piste seule sur la pierre. Le dossier `port/` comprend `Vol.png` et `Sans-viaduc.png` pour vérifier l’amarrage et le vide entre les deux niveaux. Les captures du pont sont dans le sous-dossier `chaines/`, dont `Sans-pont.png` pour observer le débouché des lacets sans le tablier. Les PNG précalculés sont fournis. Pour les redessiner après une modification des sources, utiliser Node.js avec `@napi-rs/canvas` 0.1.100 accessible dans le chemin de recherche de Node, puis actualiser l’import.

```sh
node atelier_luma/labo_citadelle/dessin/chaines/calculer.cjs
node atelier_luma/labo_citadelle/dessin/port/calculer.cjs
node atelier_luma/labo_citadelle/dessin/porte/calculer.cjs
node atelier_luma/labo_citadelle/dessin/calculer.cjs
godot --headless --path . --import
```
