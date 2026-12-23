# Nuit des lucioles

Ouvrir **Labo des lucioles.command** depuis le Finder ou lancer [labo.tscn](labo.tscn) avec **F6** dans Godot. Les six scènes sont des études visuelles indépendantes de la campagne. Chacune peut aussi s’ouvrir seule.

| Étude | Illustration de l’auteur | Socles | Détail à observer |
| --- | --- | ---: | --- |
| [Le miroir du saule](saule.tscn) | [Saule](modeles/saule.png) | 8 | Reflets sous le feuillage, lueurs sur l’étang et chute de gauche |
| [Les cascades jumelles](cascades.tscn) | [Cascades](modeles/cascades.png) | 11 | Les filets d’eau rejoignent les vasques entre trois niveaux |
| [La passe des racines](racines.tscn) | [Racines](modeles/racines.png) | 11 | Le vide sous les brins tressés laisse passer l’essaim |
| [Le marais aux étoiles](marais.tscn) | [Marais](modeles/marais.png) | 10 | La lune se reflète dans l’eau qui entoure les deux boucles |
| [Le cirque des spores](spores.tscn) | [Spores](modeles/spores.png) | 11 | Les points de lumière montent entre les champignons et les paliers |
| [La fleur de minuit](minuit.tscn) | [Minuit](modeles/minuit.png) | 11 | La fleur s’ouvre sur une racine à gauche, un petit bassin occupe le centre |

## Comparer

- **←** et **→** parcourent les six études et conservent le zoom, les calques, la pause et la position du séparateur.
- **1** montre la scène. **2** place le modèle à gauche et le rendu Godot à droite d’une séparation que l’on peut déplacer. **3** montre l’original. Maintenir **Espace** pour y jeter un coup d’œil.
- **T** isole le terrain. Désactiver **Piste** pour suivre une rive ou **Socles** pour examiner les appuis. **P** suspend ou reprend les mouvements.
- Zoomer à la molette ou par pincement. Glisser pour déplacer la vue. **0** recentre, **Tab** masque la barre et **R** réinitialise la vue, les calques et le temps.

## Reprendre un élément

La [scène de carte](carte.gd) assemble les calques dessinés par code, la planète et les vrais `BuildSlot` du profil `bois`, le portail et la serre du jeu. Seule la [visionneuse](labo.gd) charge les illustrations du dossier `modeles`. Le format est de 1 672 × 941 pixels, sauf pour les spores à 1 671 × 941.

Le [plan](dessin/plan.json) emploie le même repère de 1 200 × 675 pour chaque étude. Les socles, la planète et les accès peuvent changer de place directement. Un portail porte sa largeur et son sens. Les lucioles ont une position et une échelle signée qui indique leur orientation. [Le vol](vol.gd) coordonne le battement des ailes, la lueur et le mouvement de chaque insecte. Les spores ont leurs propres points de départ.

- Replacer les silhouettes par leurs points d’appui dans les fichiers de chaque scène. [La canopée](dessin/canopée.cjs) fournit les arbres et les champignons. [Les rameaux](dessin/rameaux.cjs) suivent une courbe à laquelle s’attachent feuilles et clochettes. [La lisière](dessin/lisiere.cjs) place les arbres du fond des Spores et de Minuit dans le ciel précalculé. [Le sous-bois](dessin/sous_bois.cjs) fournit les touffes, fleurs, lianes et clochettes. [Le ciel et les parois](dessin/nuit.cjs) définissent la lumière et les facettes.
- Une chute relie une lèvre à un bassin. Après modification de [la nappe](dessin/eaux.cjs), aligner `chutes` dans le plan avec son axe, son départ vertical, son pied et sa largeur. [L’eau](eau.gd) ajoute filets, écume, ondulations et reflets. Vérifier les contacts à fort zoom.
- La piste du labo est une illustration séparée. Son axe utilise des commandes SVG absolues `M`, `C` et `Q`. Recaler les chevrons après changement de courbe. Pour une carte jouable, partir de ses propres `Curve2D` et de ses emplacements. Recadrer les décors sans réduire la surface disponible pour les voies. Ces études ne définissent ni vagues ni équilibrage.

## Recalculer les textures et contrôler le rendu

Les calques précalculés sont fournis. Après une modification de dessin, depuis la racine du dépôt avec Node.js et `@napi-rs/canvas` 0.1.100, lancer les deux premières commandes. Les deux suivantes contrôlent la visionneuse avec un affichage graphique puis créent un comparateur fixe par scène dans `build/labo-lucioles/<étude>/Comparer.html`.

```sh
node atelier_luma/labo_lucioles/dessin/preparer.cjs
godot --headless --path . --import
godot --path . --script res://atelier_luma/labo_lucioles/verifier.gd
node atelier_luma/labo_lucioles/dessin/apercu.cjs
```

Les captures incluent la scène complète, le sol, une vue sans socles, un décalage d’essai de la piste et deux gros plans. Pour le saule, les spores et Minuit, `Cimes.png` cadre aussi le feuillage de la partie haute. Les [contrôles](verifier.gd) comparent les pixels à deux instants sur les zones animées et sur les éléments fixes. Juger aussi l’intégration des sujets à l’œil.
