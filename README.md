# LUMA · Le jardin d’éveil

Tower defense 2D en GDScript, testé avec Godot 4.7.2. Défends la serre pendant huit vagues en combinant les tirs de Luciole, le ralentissement de Givre et les explosions de Comète.

## Lancer le jeu

Depuis la racine du dépôt, importe les ressources une première fois après le clonage.

```sh
godot --headless --path . --import
```

Pour jouer, lance la commande suivante puis clique sur **Lancer** ou appuie sur **Espace**.

```sh
godot --path .
```

Pour ouvrir le projet dans l’éditeur, utilise `godot --path . --editor` puis **F5**.

## Atelier graphique

Consulte les [planches, exemples et palettes](atelier_luma/COMMENCER_ICI.md) ou compare un PNG ou un WebP aux dessins du jardin avec la scène dédiée.

```sh
godot --path . res://atelier_luma/atelier.tscn
```

## Développer

- [Commandes, tests et export](LISEZ-MOI.md)
- [Architecture et ajout de niveaux, tours, créatures et thèmes](ARCHITECTURE.md)
