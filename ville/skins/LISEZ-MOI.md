# LUMA · Les douze apparences de la ville

Chaque collection propose une banque, un centre technologique, une usine et un laboratoire génétique. Les collections se combinent librement. Tous les modèles sont statiques.

| Collection | Banque | Centre technologique | Usine | Laboratoire génétique |
| --- | --- | --- | --- | --- |
| Lagon | Nacre et corail | Phare et voiles | Atelier portuaire | Aquarium récifal |
| Canopée | Gland et chêne | Parabole en feuille | Scierie à vent | Arbre à cuve suspendue |
| Éclipse | Palais solaire | Observatoire | Usine à toit en dents de scie | Serre lunaire |

## Choisir une apparence

Ouvre **Ma ville → Skins** ou **Skins → Ville** et sélectionne un bâtiment. L’apparence **Classique** est incluse et équipée par défaut. Chaque autre apparence coûte **120 pièces d’or** pour le bâtiment choisi. Une fois achetée, elle peut être équipée gratuitement sur les neuf cartes.

Tu peux équiper une apparence avant la construction. Le terrain reste libre jusqu’à ce que tu cliques dessus pour construire le bâtiment pour **10 pièces d’or**. Les apparences conservent les fonctions de chaque bâtiment.

## Utiliser le kit seul

Dans un projet Godot 4.7, copie le dossier **ville/skins** à la racine en conservant son chemin. Dans chaque collection, les quatre PNG à côté des scènes sont les illustrations complètes sur fond transparent. Les fichiers **.tscn** ouvrent les mêmes modèles avec leurs calques séparés. Le sous-dossier **calques** contient une structure fixe et les éléments découpés de chaque modèle. Le fichier **lecture.gdshader** est commun aux surfaces lumineuses.

## Préparer une animation

Chaque scène contient un **AnimationPlayer** vide. Les positions des sprites correspondent aux pivots. Aucun mouvement ne se lance à l’ouverture.

| Bâtiment | Calques à piloter | Repères et mouvement envisagé |
| --- | --- | --- |
| Banque | Volant | Tourner le volant autour de l’axe du coffre. Utiliser EclatPiece pour le reflet sur la pièce et LueurGauche ou LueurDroite pour les lumières. |
| Centre technologique | Puce, Parabole ou Lentille | Incliner légèrement la parabole de Lagon ou Canopée à son articulation. Pour Éclipse, éclairer la lentille du télescope. Les trois puces sont indépendantes. |
| Usine Lagon | Roue, Palan | Faire tourner les rayons de la roue. Faire osciller la caisse autour du point de suspension. Ajouter de la vapeur à la cheminée au repère Vapeur. |
| Usine Canopée | Pales, Vapeur | Faire tourner les quatre feuilles autour du moyeu. Le calque fixe FondPales restitue le toit et le bois derrière les feuilles. Décaler puis estomper la fumée au-dessus du repère Cheminee. |
| Usine Éclipse | Engrenage, VapeurGauche, VapeurDroite, ColisGauche, ColisDroit | Faire tourner la roue dentée. Décaler les deux panaches au-dessus de leurs cheminées. Faire avancer chaque colis séparément vers le repère SortieConvoyeur. |
| Laboratoires Lagon et Éclipse | CuveADN | Faire monter un reflet le long de la cuve et faire apparaître des bulles aux points BullesGauche et BullesDroite. La double hélice et le verre partagent un même calque. |
| Laboratoire Canopée | GoutteADN, Fioles | Faire osciller la cuve de quelques degrés autour du repère Attache. Animer les bulles dans la goutte. Éclairer les trois fioles au pied de l’arbre indépendamment de la cuve. |

Les matériaux de **Puce**, **Lentille**, **CuveADN**, **GoutteADN** et **Fioles** ont deux paramètres à régler par images clés. **intensite** vaut zéro au repos. Une fois l’intensité augmentée, fais évoluer **hauteur** de 1,2 à −0,2 pour faire remonter la bande lumineuse. Le paramètre **teinte** donne sa couleur. Les matériaux sont propres à chaque instance.

Dans le jeu, la ville utilise encore les PNG complets pour le rendu statique. Pour faire jouer une animation à terme, instancie la scène du bâtiment à la place du dessin de son PNG dans **ville/ville.gd**. Conserve le même rectangle, du fond vers le premier plan. La taille et les coordonnées locales de la scène reprennent celles du PNG complet.

## Position des calques hors Godot

Le fichier **pivots.json** utilise des coordonnées en pixels depuis le coin supérieur gauche du PNG complet. L’axe Y va vers le bas. Pour chaque calque, place son PNG au point **origine**. Le champ **pivot** donne l’axe dans l’espace de l’illustration complète. Soustrais **origine** de **pivot** pour obtenir l’axe dans le PNG découpé. **Pied** indique le point d’appui du bâtiment. Pour une recomposition à l’identique, superpose les pièces à **Structure**. Pour la rotation, les scènes des banques et de l’usine Lagon ajoutent un support derrière les roues. La scierie dispose d’un fond sous **Structure**, positionné selon **fond.origine**.

Pour l’usine Éclipse, **supports** décrit le fond de la roue et les portions de la façade qui réapparaissent au passage des colis. Dans Godot, la scène les place déjà sous **Structure**. Pour les reproduire ailleurs, trace le disque à partir de **centre**, **rayon** et **couleur**. Pour chaque portion de façade, lis le rectangle **source** dans la texture **Structure** dans l’ordre x, y, largeur, hauteur. Dessine ce rectangle à **origine** en appliquant **largeur** et, si elle est indiquée, **hauteur**.
