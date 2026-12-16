# LUMA · Trois socles de ville

Chaque PNG de 1 672 × 941 pixels montre la ville avec ses quatre terrains libres. Les bâtiments sont dessinés par-dessus. La fontaine, les petits habitants et l’environnement font partie du décor.

| Socle | Matière | Fontaine | Reflets préparés |
| --- | --- | --- | --- |
| Lagon | Nacre, corail et roche calcaire | Perle dans un coquillage | Perle, bassin et trois cascades |
| Canopée | Troncs et racines entrelacées | Lotus et goutte de nectar | Fleur, nectar, deux lanternes et un champignon |
| Éclipse | Marbre et anneaux de laiton | Croissant de lune et étoile | Étoile, bassin, prisme et deux gemmes |

## Dans le projet complet

Ouvre **Ma ville → Skins → Socle** ou **Skins → Ville → Socle**. Le style **Classique** est inclus. Lagon, Canopée et Éclipse coûtent chacun 120 pièces d’or. Chaque achat équipe le décor sur les neuf cartes.

Le socle détermine les emplacements et les escaliers. Les quatre bâtiments conservent leurs apparences et leurs fonctions. Tu peux changer le décor quand les terrains sont encore libres.

## Dans un autre projet Godot

Copie le dossier **ville/skins/socles** à la racine du projet en gardant ce chemin. Ouvre la scène **.tscn** correspondant au décor. Elle contient les éléments suivants.

- **Decor** affiche le PNG intégral.
- **Terrains** contient quatre points d’appui au milieu du bord inférieur de chaque illustration de bâtiment.
- **Reperes** contient cinq emplacements pour ajouter plus tard des particules.
- **Reflets** contient cinq zones de lumière indépendantes, transparentes au repos.
- **AnimationPlayer** est vide. Aucune animation du socle ne démarre.

Pour essayer un reflet, sélectionne un enfant de **Reflets** et ouvre ses paramètres de matériau. Monte **intensite** progressivement jusqu’à 0,35. Fais varier **position_reflet** de −0,2 à 1,2 pour faire glisser la lumière vers le bas. **teinte** donne la couleur. Remets **intensite** à zéro pour retrouver l’image de départ.

Dans le jeu, la ville utilise le PNG entier. Pour jouer une animation ultérieurement, il faudra instancier la scène du socle en fond, sous les bâtiments, en conservant la même échelle.

## Placement des bâtiments

Le fichier **positions.json** décrit chaque socle. Les coordonnées sont en pixels depuis le coin supérieur gauche. L’axe vertical descend.

- **batiment** et **escalier** donnent le coin supérieur gauche, la largeur et la hauteur, dans l’ordre x, y, largeur, hauteur.
- **parcelle** donne le centre et les deux rayons de l’ellipse, dans l’ordre x, y, rayon horizontal, rayon vertical.
- **reflets** et **reperes** donnent les points préparés pour l’animation.

Dessine le centre technologique et l’usine au fond, puis la banque et le laboratoire génétique au premier plan. Dans le projet complet, **ville/ville.gd** lit ces coordonnées pour le dessin et la sélection.
