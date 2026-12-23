# Désert solaire

Depuis le Finder, ouvrir **Labo du désert.command** à la racine du projet. Dans Godot, lancer [labo.tscn](labo.tscn) avec **F6**. Les flèches **←** et **→** parcourent les six scènes dans l’ordre du dossier source, en commençant par l’illustration sans numéro.

| Étude | Modèle de l’auteur | Socles | Points à regarder |
| --- | --- | ---: | --- |
| [L’arche solaire](arche.tscn) | [Solar Desert Archway](modeles/arche.png) | 9 | Ouverture sur le soleil, palmiers et reflets au creux de la falaise, chute de sable à droite |
| [Les dunes jumelles](dunes.tscn) | [02](modeles/dunes.png) | 11 | Sable emporté au-dessus des crêtes, cascade à gauche et oasis en contrebas à droite |
| [Le lac des mirages](mirages.tscn) | [03](modeles/mirages.png) | 10 | Deux anses de part et d’autre du cap, miroitement doré à droite |
| [Les aiguilles d’or](aiguilles.tscn) | [04](modeles/aiguilles.png) | 12 | Crêtes en contre-jour, petites pierres suspendues sous la voûte, chute sur le flanc droit |
| [La vallée en fleurs](vallee.tscn) | [05](modeles/vallee.png) | 10 | Creux autour de la serre, mouvement des deux corolles et petit point d’eau |
| [Les salines suspendues](salines.tscn) | [06](modeles/salines.png) | 10 | Trois bassins, deux déversoirs, reflets sur chaque niveau |

## Comparaison

- **1** montre la reconstruction, **2** ouvre le volet de comparaison et **3** montre l’illustration. Maintenir **Espace** pour la consulter brièvement.
- **T** isole le terrain. Les boutons commandent aussi la piste, les socles, la végétation et les accès séparément. **P** suspend ou reprend les mouvements.
- Utiliser la molette ou le pincement pour zoomer et glisser pour se déplacer. **0** recentre, **Tab** masque la barre et **R** réinitialise la vue et le temps.

## Réemploi

Les scènes sont des maquettes indépendantes de la campagne. Seule [la visionneuse](labo.gd) charge les modèles. [La carte](carte.gd) installe le portail, la serre, les véritables `BuildSlot` du profil `desert` et leurs ombres. Le dessin de la planète utilise l’anneau et le disque de l’atlas avec des paupières propres au labo.

Le [plan](dessin/plan.json) emploie les 1 672 × 941 pixels du modèle. La piste emploie les commandes SVG absolues `M`, `L`, `Q` et `C`, une largeur horizontale et une hauteur projetée. Les chevrons sont placés par leur centre et leur angle en degrés. Le [contrôle](dessin/controle.cjs) estime la marge entre les ellipses des socles et celles du pinceau de la piste. Il mesure aussi le décentrage des chevrons et vérifie que le décor statique opaque reste à l’écart de la piste. Pour une carte jouable, partir de ses propres courbes, de ses emplacements et de son interface. Adapter ensuite les formes du terrain et la portée des traversées. La voûte des aiguilles est dessinée pour ce passage précis.

- [Grès](dessin/gres.cjs) fournit les parois, les marches et les rochers. [Horizon](dessin/horizon.cjs) rassemble soleil, ciels, nuages, tables rocheuses et plans éloignés. Chaque fichier de scène décrit ses propres masses de sable.
- [Oasis](dessin/oasis.cjs) regroupe les plantes. L’ancrage des cactus et des palmiers se situe à la base du tronc. Les ombres suivent le pied. Les reflets des palmiers de l’arche se règlent dans [son dessin](dessin/arche.cjs) et suivent le bouton des accessoires.
- [Les chutes de sable](dessin/eaux.cjs) et [les vasques](dessin/salines.cjs) sont précalculées. Dans le plan, `sable` et `filets` donnent l’axe, le départ, l’arrivée et la largeur. Recaler ces points après un déplacement de rive. [Les mouvements](mouvement.gd) sont séparés du dessin statique. Vérifier les écoulements à deux instants et inspecter les lèvres au zoom.

Pour les parois, [le cirque de la Vallée](dessin/vallee.cjs) illustre la découpe d’une cuvette autour d’un promontoire. [Les bancs des Salines](dessin/salines.cjs) superposent plusieurs contours indépendants. La fonction `flanc` dans [Grès](dessin/gres.cjs) découpe les pans éclairés ou ombrés à l’intérieur d’un contour. Vérifier la crête derrière la serre et le pied du palier sous l’agave au-dessus de la diagonale.

## Recalcul et contrôle

Les textures sont fournies. Avec Node.js et `@napi-rs/canvas` 0.1.100, lancer depuis la racine du dépôt les commandes suivantes. Le contrôle visuel nécessite un affichage graphique.

```sh
node atelier_luma/labo_desert/dessin/preparer.cjs
godot --headless --path . --import
godot --path . --script res://atelier_luma/labo_desert/verifier.gd
node atelier_luma/labo_desert/dessin/apercu.cjs
```

[Les contrôles Godot](verifier.gd) vérifient le changement de carte, le zoom, les calques, la pause, les appuis et les mouvements. La galerie `build/labo-desert/Desert-solaire.html` réunit les six études et permet de changer de vue sur toute la planche. Chaque dossier `build/labo-desert/<étude>/` reçoit le comparateur fixe, le terrain seul, les vues complètes avec et sans socles, un décalage d’essai du ruban et deux gros plans.
