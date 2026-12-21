# Atelier visuel de LUMA

Compare une illustration à la taille où elle apparaîtra dans le Jardin d’éveil. Cet outil fonctionne dans la version Godot du niveau 1, avec ses scènes et ses images.

## Lancer l’atelier

1. Dans Godot 4.7.2, ouvre [atelier.tscn](atelier.tscn) et appuie sur **F6**. **F5** lance le jeu.
2. Choisis l’un des quinze dessins du menu **Exemples**. La famille se sélectionne automatiquement. Les touches **1 à 4** changent de famille en gardant ton image.
3. Pour tester un autre fichier, clique sur **Ouvrir une image**. Sélectionne un PNG ou un WebP transparent, même en dehors du projet. Utilise une seule vue découpée au plus près du sujet.

Retrouve les planches et les palettes dans [l’index des références](COMMENCER_ICI.md).

L’atelier lit le fichier localement. Fermer l’atelier efface l’essai. Les sources et la carte du niveau 1 restent intactes.

## Faire la comparaison

Le triangle menthe indique le sujet testé. Le jardin reste fixe. Les tailles correspondent aux pixels de la scène de référence de 1 920 × 1 080, quelle que soit la taille de ta fenêtre.

| Famille | Référence | Taille de départ |
| --- | --- | --- |
| 1 · Tour complète | Givre des petits pilotes avec socle | 108 px de large |
| 2 · Tête sur base | Canon de Luciole vu du sud-ouest | 33 px de haut |
| 3 · Créature | Pom sur le chemin, entre Pom et Filou | 68 px de large |
| 4 · Décor | Duo de cristaux corail sur la rive | 78 px de large |

- Maintiens **Espace** pour revoir la référence au même emplacement et à sa taille d’origine. Relâche pour revenir à ton image.
- Ajuste la taille et le décalage vertical. Une valeur positive descend le dessin. **Recentrer** rétablit les réglages de départ de la famille.
- Active **Niveaux de gris**. La silhouette doit rester reconnaissable sur le chemin ou le sol, sans la couleur.
- **Retirer** revient à l’exemple. Pour voir une version modifiée, ouvre de nouveau le fichier.

## Vérification avant intégration

Regarde d’abord si les pieds ou le socle touchent bien le sol. Compare ensuite la taille des formes, les reflets en haut à gauche et le contraste des ombres. Si le sujet reste confus après réduction, agrandis son détail distinctif ou simplifie sa silhouette.

Les valeurs choisies sont des repères de dessin, à reporter dans les sources si nécessaire. Pour une tour orientable, vérifie chaque vue séparément. L’atelier compare des images fixes et ne crée ni textures supplémentaires, ni animations, ni logique de jeu.
