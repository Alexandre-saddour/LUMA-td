# LUMA · Atelier graphique

Pour préparer une illustration dans le style du Jardin d’éveil, choisis une planche pour la lumière et les matières, puis un dessin isolé pour la silhouette. Compare le résultat sur le terrain avant de produire d’autres poses.

[![Fiche de style annotée du Jardin d’éveil](Guide/LUMA_Fiche_de_style.png)](Guide/LUMA_Fiche_de_style.png)

## Comparer une image dans le jeu

Depuis le dossier qui contient `project.godot`, lance la scène de l’atelier.

```sh
godot --path . res://atelier_luma/atelier.tscn
```

Dans Godot, ouvre [atelier.tscn](atelier.tscn) et appuie sur **F6**. **F5** lance toujours le jeu.

1. Dans **Exemples**, choisis **Tête de Comète**. L’atelier place la tête orange sur le socle turquoise de Luciole.
2. Maintiens **Espace** pour afficher Luciole au même emplacement. Compare le raccord du cou, la hauteur du sommet et les reflets en haut à gauche. Relâche pour revenir à Comète.
3. Active **Niveaux de gris** pour vérifier la silhouette. Essaie ensuite ton dessin avec **Ouvrir une image**. Les réglages restent temporaires.

Consulte le [mode d’emploi](LISEZ-MOI.md) pour les dimensions de chaque famille et la [méthode de création](Guide/Methode.md) pour préparer les variantes. Duplique la [fiche de création](Guide/Fiche_de_creation.md) pour consigner les références, les dimensions et les décalages retenus.

## Planches et dessins individuels

Les planches sont dans [References](Guide/References). Les quinze PNG détourés sont dans [Exemples](Guide/Exemples). Clique sur un nom pour ouvrir le fichier original.

| Famille | Planche de référence | Dessins isolés |
| --- | --- | --- |
| Ambiance et composition | [Jardin d’éveil](Guide/References/jeu_niveau_01.png) | Vue du niveau de référence |
| Ambiance et composition | [Le sillon d’opale](Guide/References/jeu_niveau_02.jpg) | [Archives de la nacre](Guide/Nacre.md) |
| Ambiance et composition | [Le bois des lanternes](Guide/References/Cartes/bois.webp) | [Décor, tours et Mycélios](Guide/Bois.md) |
| Terrain | [Plateau nu](Guide/References/plateau.png) · [Bordures](Guide/References/bordures.png) | Utilise le plateau nu pour changer le parcours. |
| Tours complètes | [Tours](Guide/References/tours.png) · [Catalogue du Centre](Guide/References/catalogue_tours.jpg) | [Luciole](Guide/Exemples/luciole_01.png) · [Comète](Guide/Exemples/comete_01.png) · [Givre classique](Guide/References/givre_classique.jpg) · [Ancien Givre](Guide/Exemples/givre_01.png) |
| Tours orientables | [Huit orientations de Luciole](Guide/References/pieces_luciole.png) | [Base](Guide/Exemples/base_luciole.png) · [Tête de Luciole](Guide/Exemples/luciole_tete_so.png) · [Tête de Comète](Guide/Exemples/comete_tete_so.png) |
| Créatures | [Créatures](Guide/References/creatures.png) | [Pom](Guide/Exemples/pom_droite.png) · [Filou](Guide/Exemples/filou_droite.png) · [Méduse](Guide/Exemples/meduse_droite.png) · [Carapace](Guide/Exemples/carapace_droite.png) |
| Décor | [Végétation et minéraux](Guide/References/decor.png) | [Pousse](Guide/Exemples/pousse.png) · [Bourgeons](Guide/Exemples/bourgeons.png) · [Corail haut](Guide/Exemples/corail_haut.png) · [Cristal mauve](Guide/Exemples/cristal_mauve.png) |
| Bâtiments | [Bâtiments](Guide/References/batiments.png) | [Serre](Guide/Exemples/serre.png) |
| Interface | [Icônes et commandes](Guide/References/interface.png) | Associe la planche au dessin de l’objet validé. |
| Interface | [Cartes et bestiaire](Guide/References/Bestiaire/carte_05.webp) | [Détail d’une vague](Guide/References/Bestiaire/sautille.webp) |
| Boutique | [Skins du pilote](Guide/References/boutique_pilote.jpg) | [Lunaire](../assets/skins/pilote_lunaire.webp) · [Amanite](../assets/skins/pilote_amanite.webp) |
| Boutique | [Skins de la serre](Guide/References/boutique_serre.jpg) | [Classique](../assets/skins/serres/classique.png) · [Lagon](../assets/skins/serres/lagon.png) · [Canopée](../assets/skins/serres/canopee.png) · [Éclipse](../assets/skins/serres/eclipse.png) |

## Personnaliser le pilote et la serre

Les tenues Lunaire et Amanite du [pilote](../assets/pilote.webp) conservent le format de son portrait (242 × 280 px). Les quatre [serres](../assets/skins/serres) ont un cadre transparent de 1 312 × 1 104 px. Le centre du seuil se situe en (456, 920) depuis le coin supérieur gauche. Conserve les marges transparentes pour que chaque porte reste alignée, y compris en miroir.

Pour contrôler une variante, vérifie le contour du casque à côté du texte et la position de la porte sur l’extrémité du chemin. Les niveaux partagent les mêmes fichiers.

## Couleurs et intégration

Le nuancier contient 32 teintes. Importe [LUMA.gpl](Guide/Palettes/LUMA.gpl) dans un logiciel de dessin compatible ou consulte les codes hexadécimaux dans [LUMA.csv](Guide/Palettes/LUMA.csv). Les teintes des sprites sont indicatives. Les couleurs de la piste et de l’interface reprennent celles du projet.

Le dossier `Guide` est visible dans le Finder et ignoré par l’importeur Godot. L’atelier lit ses PNG directement sur le disque. Une fois le dessin validé, dépose sa version de jeu dans [assets](../assets) et relie-la à une [apparence](../content/styles) ou au décor de la carte. Le [guide d’architecture](../ARCHITECTURE.md) décrit les étapes pour chaque famille.
