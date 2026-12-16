# LUMA · Dessiner une nouvelle famille d’objets

## 1. Partir d’un dessin approuvé

Le meilleur point de départ pour une nouvelle tour est la tour du niveau 1 qui lui ressemble le plus. Garde son point de vue, ses proportions de base et sa lumière. Ajoute une idée que l’on distingue immédiatement en petit. Pour une tour Fleur, par exemple, trois pétales ouverts autour d’un cœur doré forment un signe lisible, même lorsque la couleur disparaît.

Les planches de **References** sont des dessins de production. Certaines variantes de tours y figurent à titre de recherche. Pour la taille à l’écran et les découpes réellement utilisées, regarde **jeu_niveau_01.png** et les fichiers du projet. Cette vue d’ensemble est une reconstitution des commandes de dessin de Godot. Les PNG du dossier **Exemples** sont des dessins plus grands que leur taille en jeu.

### Si tu utilises un générateur d’images

Joins deux ou trois images ciblées à chaque série. Explique le rôle de chacune, indique ce que tu conserves et précise l’unique nouveauté à explorer. Utilise la planche générale pour cadrer le style et le PNG isolé pour fixer les détails. La fiche annotée est destinée à la lecture humaine. Les planches sans texte se trouvent dans **References**.

| Travail | Références à joindre | Première livraison à valider |
| --- | --- | --- |
| Tour orientable | tours.png, Exemples/luciole_01.png et Exemples/luciole_tete_so.png | Une seule tête vue vers le bas gauche, à poser sur la base existante. |
| Tour fixe | tours.png et Exemples/givre_01.png | Une silhouette complète au premier rang. |
| Créature | creatures.png et Exemples/pom_droite.png | Un profil droit, yeux visibles, pieds dégagés. |
| Plante ou minéral | decor.png et un PNG proche dans Exemples | Une touffe isolée, avec peu de détails fins. |
| Nouvelle île | jeu_niveau_01.png et plateau.png | Une île nue sur fond transparent, plateau et falaise réunis. |
| Bâtiment | batiments.png et Exemples/serre.png | Un bâtiment isolé, seuil clair et point d’appui visible. |
| Icône | interface.png et l’objet validé | Une version réduite avec une silhouette dominante et un seul reflet. |

Pour une carte avec une composition différente, appuie-toi sur le plateau nu. L’image du niveau entier sert à juger l’ambiance et la hiérarchie. Une image complète comme unique référence risque de faire réapparaître le chemin, les tours ou des éléments d’interface.

Demande d’abord un seul dessin isolé. Compare-le dans l’atelier. Corrige l’angle, la taille et la valeur avant les variantes de couleur. Reprends le dessin approuvé comme référence directe pour les autres vues. Garde aussi une référence permanente du niveau 1 pour limiter la dérive au fil des générations. Les vues générées séparément peuvent diverger. Superpose-les dans ton logiciel de dessin pour aligner les articulations et reprendre les reflets.

## 2. Peindre le volume

1. **Silhouette.** Bloque deux ou trois grosses masses. Utilise une ellipse pour le socle, une sphère ou une capsule pour le corps, un accent pour le rôle. Garde le dessus visible et les verticales stables.
2. **Valeurs.** Pose un ton moyen, une ombre colorée sous la forme et une grande zone claire en haut à gauche. Dans LUMA, une coque peut passer d’un bleu pétrole à un turquoise très clair.
3. **Matière.** Peins un large reflet doux sur la céramique. Utilise quelques facettes franches pour le cristal et une arête fine très claire. Donne aux feuilles une nervure large et une pointe charnue. La roche peut garder davantage de grain.
4. **Finition.** Ajoute un petit reflet crème, une jonction sombre à la base et quelques variations de texture. Réserve les traits très foncés aux yeux, aux bouches et aux jonctions. Une bordure noire continue ferait ressortir le sprite d’une autre manière que les voisins.
5. **Découpe.** Garde le modelé sur l’objet. Sépare l’ombre de contact, les halos, les étincelles et les barres de vie. Vérifie la transparence sur un fond prune et sur le chemin lilas.

Pour dessiner à la main, travaille sur un fichier à calques deux à quatre fois plus grand que le rendu visé. Ce facteur est un conseil de travail. Inspecte souvent le résultat réduit. Archive la source à calques, exporte en PNG avec transparence, puis crée une version WebP si elle garde des bords propres. Évite les marges transparentes imprévisibles qui modifient l’échelle de l’objet.

## 3. Reprendre les dimensions du niveau 1

Ces valeurs sont exprimées dans le plan Godot de 1 920 × 1 080 px. Elles désignent des dimensions affichées, indépendantes du nombre de pixels du fichier source.

| Sujet | Taille de référence | Repère d’alignement |
| --- | --- | --- |
| Base de tour | 120, 125, puis 130 px de large | Centre horizontal, 76 % de la hauteur depuis le haut. |
| Tête de Luciole | Environ 89 px de haut au premier rang | Centre horizontal, 89 % de sa hauteur au point d’attache. |
| Givre | 120 px de large au premier rang | Centre horizontal, 82 % de la hauteur. |
| Filou, Pom, Méduse, Carapace | Respectivement 65, 68, 71 et 84 px de large | Centre horizontal, 94 % de la hauteur avant l’animation. |
| Roi Pom | 131 px de large | Le pied garde le même rôle que pour les petites créatures. |
| Socle libre | Environ 116 × 72 px | Le repère Marker2D fixe le point sur le terrain. |
| Chemin | 88 px de largeur nominale | La carte comprime la profondeur par un facteur de 0,8. |

Pour le tracé et les portées, le facteur vertical de 0,8 s’applique au plan de jeu. Le dessin du socle possède sa propre perspective. Ne compresse pas une deuxième fois tous tes sprites.

### Découpes utiles

- **Tour orientable.** Réutilise une base fixe. Une fois la première vue validée, décline la tête en huit orientations. Dans le code, suis cet ordre en tournant dans le sens horaire à partir de la droite (E, SE, S, SO, O, NO, N, NE). La planche **pieces_luciole.png** les range autour du socle selon leur direction. Une simple rotation du dessin ferait tourner les reflets et l’ellipse de la tête.
- **Tour fixe.** [Givre classique](References/givre_classique.jpg) utilise la quatrième vignette de la deuxième ligne de la [planche du Centre technologique](../../assets/recherche/Tours.png). Sa largeur augmente de 5 px par rang, en gardant le même point d’ancrage.
- **Lance-acide.** Le [skin de base](../../content/styles/acide.tres) cadre le [PNG transparent](../../assets/acide.png) pour le catalogue, la fiche de la tour et les aperçus de Chimie. Ajuste la région de l’`AtlasTexture` pour modifier ces trois vues ensemble.
- **Créature.** Prévois droite, gauche et surprise pour suivre le modèle des créatures ordinaires. Place les pieds au même niveau et garde une taille de visage comparable. Si tu retournes un dessin en miroir, replace les reflets du côté éclairé.
- **Décor.** Prépare une version basse, une silhouette haute et une retombée de falaise. Réutilise des groupes de deux ou trois éléments de tailles différentes.
- **Interface.** Garde Nunito, les fonds prune et les textes crème. Conserve les prix, les chiffres et les libellés dans Godot pour les actualiser sans redessiner les boutons.

## 4. Concevoir une nouvelle carte

### Exemple de direction pour un futur niveau · La lune des marées

Conserve le portail corail, la serre turquoise, les socles et l’interface. Remplace la végétation par des algues arrondies et des anémones pêche. Assombris les falaises vers un bleu océan et rapproche la surface d’une lavande froide. Une grande nacre sur la rive supérieure suffit comme point de repère. Le chemin doit rester plus clair que le terrain et les silhouettes des créatures doivent rester visibles sur les deux.

Commence par une petite famille de trois dessins, par exemple une touffe d’algues, une nacre et une liane. Teste-les sur l’île existante. Quand le nouveau lieu est reconnaissable à partir de ces trois éléments, passe à la silhouette complète de l’île.

### Assemblage dans Godot

1. Crée une scène héritée de [carte.tscn](../../scenes/carte.tscn) ou duplique [jardin.tscn](../../scenes/jardin.tscn) pour conserver la mise en place actuelle. Si tu réutilises une ressource Curve2D externe, crée une copie propre à ce niveau avant de modifier ses points.
2. Pose le ciel et les planètes, le terrain nu, puis le relief bas. Garde les tours, les socles et les créatures séparés du fond.
3. Règle **Chemin** et les repères de **Socles** avant d’habiller les bords. Vérifie que le portail et la serre suivent les extrémités, que les socles restent hors de la piste et qu’aucun dessin haut ne recouvre les zones de construction.
4. Ajoute des plantes hautes sur la rive arrière, des galets autour des virages et des retombées sur les falaises. Laisse des surfaces calmes autour des tours. Conserve le premier plan et les éléments d’interface séparés.
5. Pour essayer cette carte, crée une scène héritée de [niveau.tscn](../../scenes/niveau.tscn). Ajoute ta carte, assigne-la à **Carte** et sélectionne [jardin.tres](../../content/levels/jardin.tres) dans **Level**. Lance la nouvelle scène avec **F6**. **F5** continue de lancer le niveau 1.

Ce montage partage les vagues et le record du jardin. Pour un niveau indépendant, duplique la définition et donne-lui un identifiant unique. Pour une nouvelle tour, associe sa définition et son apparence comme indiqué dans le [guide d’architecture](../../ARCHITECTURE.md).

## 5. Contrôler et corriger

| Ce qui se voit à taille réelle | Première correction à essayer |
| --- | --- |
| La tour semble pencher | Reprendre l’ellipse et aligner la jonction sur la base de Luciole. |
| Le dessin évoque un plastique miroir | Agrandir le reflet principal, atténuer les petits points spéculaires et garder un léger grain. |
| La créature se perd sur la route | Comparer en gris. Assombrir sa partie basse ou éclaircir son visage avant de saturer la couleur. |
| Le décor attire plus que les tours | Regrouper les détails sur les bords et réduire le contraste du sol. |
| L’amélioration est imperceptible | Ajouter une masse qui modifie la silhouette, comme deux pétales latéraux. |
| La tête saute entre deux orientations | Recaler le point d’attache, y compris les marges transparentes de l’export. |
| Un halo blanc apparaît sur un bord | Inspecter la transparence sur fond foncé et nettoyer la frange dans la source. |

Le nuancier contient cinq groupes de quatre teintes représentatives des pixels opaques des sprites Godot. Les douze autres couleurs viennent des réglages du chemin, des panneaux et des signaux du jeu. Les teintes de peinture sont des repères moyens. Pour reprendre exactement une teinte locale, utilise la pipette sur le PNG d’origine.

La validation finale se fait à taille de jeu, avec des voisins du niveau 1. Si la forme et le rôle restent clairs en niveaux de gris et que le point d’appui est stable, tu peux produire la série.
