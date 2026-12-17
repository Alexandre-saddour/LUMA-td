# Le bois des lanternes

[![Départ du niveau 3](References/jeu_niveau_03.jpg)](References/jeu_niveau_03.jpg)

## Composer la carte

La [scène du bois](../../scenes/bois.tscn) sépare le ciel, la clairière, les végétaux, les insectes lumineux et la piste. Le sentier passe du turquoise près du portail et de la serre au bleu pervenche dans les boucles centrales. Un liseré menthe le distingue de la mousse bleu-vert. Les champignons orange et bleus ponctuent les rives. Garde le centre dégagé pour suivre les ennemis dans les virages.

La piste et les déplacements suivent la même courbe de Bézier à 21 points. La double spirale mesure 6 369,48 px au sol sur une fenêtre de référence de 1 920 × 1 080 px. Les sept luciottes se déplacent autour de leur position initiale.

## Dessins du niveau

Les [46 images WebP du bois](../../assets/bois) proviennent de neuf illustrations PNG créées avec l’outil intégré ImageGen. Les illustrations de référence viennent de l’atelier LUMA. Le modèle précis et le coût de génération ne sont pas communiqués par cet outil. Le découpage des planches en sprites, le cadrage et la conversion en WebP précèdent l’import dans Godot. Le [dégradé d’ombre](../../assets/bois/ombre.tres) est une ressource Godot séparée.

| Groupe | Images | Utilisation |
| --- | ---: | --- |
| Ciel et clairière | 2 | Fond, lune et île suspendue |
| Sous-bois | 9 | Arbres à lanternes, champignons, clochettes, pousses, champ de pierres, rondin et fougère |
| Socle, détails et effets | 9 | Ancienne souche conservée dans les fichiers, étoile, graine, étincelle, flocon, spores, feuilles et luciotte |
| Mycélios | 2 | Marche et charge |
| Luciole et Comète | 18 | Une base et huit directions par tour. La vue sud-est sert aussi d’icône |
| Givre et compteurs | 6 | Trois rangs, une icône, le cœur et les cristaux |

Les neuf cartes utilisent le même [socle violet au « + » vert](../../assets/socle_plus.webp) pour les emplacements libres. Le bois partage aussi le portail, la serre, les quatre espèces ordinaires et les tours classiques avec les autres niveaux. Le [thème du bois](../../content/styles/bois.tres) conserve la pilote, l’emblème et la police de l’interface. La [boutique de skins](References/boutique_skins.jpg) propose les variantes forestières sur toutes les cartes. Chaque achat change le dessin de la tour et de son icône. Les [trois tours](../../content/towers) conservent leurs caractéristiques.

### Collection du bois en jeu

Les [trois fiches de la boutique](References/boutique_skins.jpg) fournissent les socles et les têtes vues de trois quarts. Les six autres directions de Luciole et Comète reprennent les planches d’origine avec les couleurs de la collection. Les cristaux de Givre se multiplient à mesure que la tour grandit. Pour ajuster les contours, ouvre les ressources `.tres` du [dossier du bois](../../assets/bois). Les WebP des anciennes planches servent aussi aux autres collections.

[![Luciole, Comète et Givre du bois devant la serre Amanite](References/bois_tir.jpg)](References/bois_tir.jpg)

## Mycélios

| De 4 250 à 2 126 PV | À partir de 2 125 PV |
| --- | --- |
| ![Mycélios](../../assets/bois/mycelios.webp) | ![Charge de Mycélios](../../assets/bois/mycelios_charge.webp) |
| 84 px/s | 117,6 px/s |

Le chapeau de [Mycélios](../../content/species/mycelios.tres) se couvre d’étoiles dorées dès que sa vitesse augmente. Son portrait change au même moment. La charge conserve la sensibilité de Mycélios à Givre. La [capture de la vague 12](References/charge_mycelios.jpg) montre l’annonce et le nouveau portrait. L’[écran de victoire](References/victoire_bois.jpg) récapitule l’or gagné sur les douze vagues.

## Consignes originales de génération

<details>
<summary>Le ciel du bois (sky.png)</summary>

Création à partir du texte seul.

```text
Paint a wide 16:9 horizontal background layer for a whimsical premium 2D game, LUMA. This is JUST an expansive richly colored magical indigo NIGHT SKY over a forest of luminous lanterns, fully painted edge to edge, no terrain at all. Layered wisps of curved dreamy nocturnal violet and peacock blue nebulous clouds that roll into the image from the left and lower right edges. A few faint luminous swirls and dozens of tiny scattered golden and mint firefly sparks, tiny four point stars, deep night. In the UPPER LEFT near 9% horizontal and 17% vertical a small warm buttery golden luminous crescent moon tilted into a smile with a single dangling little star. At the outermost edges hugging the bottom corners, dark purplish silhouettes of leaves with a few softly glowing hanging golden seedpods like lanterns and a haze of soft atmospheric turquoise mist. Most of the middle of the screen will be obscured by a separate game board. Keep it dark, matte, serene and magical. Very stylized 2D children's storybook gouache brushwork, soft grain on big bold simple organic shapes, beautiful playful color gradients. No vignette border, no UI elements, no text, no characters, no islands, no platforms, no land or buildings. Extra wide 16:9 panorama, wallpaper quality.
```

</details>

<details>
<summary>La clairière suspendue (plateau.png)</summary>

Références dans l’ordre d’envoi · [plateau](References/plateau.png)

```text
Create one new original isolated terrain sprite for LUMA tower defense, a cutout on true transparent background. Use reference for brushwork, scale, perspective and ratio of ground to cliffs only. NEW island silhouette, new theme: midnight enchanted mushroom forest. Wide landscape view, orthographic from HIGH ABOVE. A wide floating tabletop clearing of soft velvet teal-green moss, with gently scalloped roughly rounded rectangular silhouette, 2:1 width to total height. Broad straight-ish sides with soft asymmetric rounded mossy corners. Make the enormous nearly flat top surface cover 86 percent of the island height. It is an EMPTY PLAYABLE MEADOW, medium value, slightly muted deep jade, peacock turquoise and petrol, quiet grainy gouache brush strokes, tiny sparse flecks, small scattered mint grass shapes just near the edge. Very slightly lighter towards center. Keep the ENTIRE huge top surface very plain. Rim around the meadow of plush tufts of blue-green moss with a few draping tendrils, tiny bell-like amber fungi on the front cliff face only. Extremely shallow front cliff edge of smooth layered chunky indigo stone and gnarled dark plum roots hangs below the moss at the bottom, accents of turquoise bioluminescence in the cracks. Soft colorful children's storybook painted texture, softly illuminated from upper left, clear simplified plump shapes, color gradients, no outlines. No paths, gaps, water, plants in the center, trees, crystals, large mushrooms, props, towers, pads, characters, sky, ground shadow, structures, text or UI. Do not copy the existing island. Aim for 2:1 ratio landscape. Fit the complete island in view, with a very slim even transparent margin around every side, nothing clipped.
```

</details>

<details>
<summary>Les neuf éléments du sous-bois (kit.png)</summary>

Références dans l’ordre d’envoi · [bourgeons](Exemples/bourgeons.png) · [corail_haut](Exemples/corail_haut.png)

```text
Create a single square 3 by 3 game sprite atlas, TRANSPARENT background, nine separate and fully isolated original enchanted forest props for LUMA. Illustrate in the same soft painterly gouache toy quality as the reference images, not the same subjects. Each of the 9 props is centered in its own equal square cell with 10% clear padding. Space the centers very regularly at 1/6, 1/2, 5/6 of canvas width and height. No gridlines, text, backdrop, shadow or floating particles. Absolutely no touching between cells. No faces. All objects shown in the same high three-quarter view, slightly from above, base at bottom. Clean cheerful cutouts, big chunky simple shapes, warm yellow lighting from top left, a little paper grain on rich gradients, soft glossy highlights, no outlines, gorgeous children's game. Theme: the twilight mushroom grove. Row ONE left to right: 1) A clump of three chubby ORANGE-red toadstool mushrooms, glowing cream spots and yellow gills, chubby pale stems and small green leaves. 2) A small whimsical bonsai tree with a twisted plum trunk, dense puffy rounded turquoise leaf canopy topped with a curl and TWO big orange glowing teardrop fruit dangling like lanterns beneath its branches. 3) A pair of slender curling deep indigo fern stems holding two large warm hanging butter-yellow bell flowers like lit paper lanterns above some broad blue-green leaves. Row TWO: 4) A cluster of three small glowing KYAN BLUE mushrooms with dotted caps, stubby stems and tiny moss. 5) A plump low rosette seedling with several large round luminous chartreuse and mint leaves, just a simple plant tuft. 6) A short fat fallen log with amber concentric tree rings visible on cut end, moss and two small white mushrooms. Row THREE: 7) A little pile of three rounded violet stones in velvety green moss with one fern leaf. 8) A group of two spreading pink and apricot fantasy fern fronds with a curled fiddlehead. 9) A clump of short teal bushes with three golden ball-shaped flower buds. Entire sheet has exactly nine unique props. Equal sized cells. All 9 objects have to fit fully inside, with good clear TRANSPARENT space on all sides of every prop.
```

</details>

<details>
<summary>Le socle, les effets et les luciottes (runes.png)</summary>

Création à partir du texte seul.

```text
Draw one production-quality SQUARE 3 x 3 sprite sheet of nine isolated, separated polished magical forest game pieces on a real transparent background, one per equal-size cell, each precisely centered and same outer diameter, fully visible including tips. Spaced apart, no contact, 10 percent clear margin within every cell. Each piece observed frontally except the very first. Premium children's game illustration, chunky cute clean 2.5d shapes, soft highlights upper left, slightly grainy gouache painted gradients, saturated bright colors, absolutely no black outlines. High contrast, readable even tiny. First row left: A simple very low circular build platform like a low dark violet wooden stump seen from above at a 35 degree angle making it a WIDE HORIZONTAL OVAL, one thin softly glowing golden wood rim, solid deep violet-blue top face bearing a big fat uncomplicated glowing pale mint plus sign + in its center for building a tower. No details covering the +. First row middle: a simple glossy four pointed golden star, like a big golden spark. First row right: one shiny round hot orange tiny fireball, a spherical glowing seed with a yellow center, no tail. Second row left: a magic glowing mint green star flash with a white center. Second row middle: one chunky cyan blue ice crystal snowflake with six arms. Second row right: a compact poof of lavender pink spore dust in a little cloud. Third row left: a single floating amber maple leaf. Third row middle: one little firefly with a glowing yellow round body and two mint wings. Third row right: a little single oval green leaf with a thick lime midrib. Simple isolated cutouts, each stands alone, no separate sparkles around them, no cast shadows, no background and no gridlines or text except for the single plus on the first platform. Equal sizes, 3 columns by 3 rows. Transparent PNG.
```

</details>

<details>
<summary>Mycélios (boss.png)</summary>

Références dans l’ordre d’envoi · [carapace_droite](Exemples/carapace_droite.png) · [pom_droite](Exemples/pom_droite.png)

```text
LUMA game art. Design one NEW original end-boss creature, "Mycélios", a chubby forest spirit under a huge glowing toadstool cap. Isolated transparent game sprite in the exact cute soft painterly gouache toy style and 3/4 right-facing perspective of the two supplied friendly small enemies, but a new distinctive creature with a big boss silhouette. He is running towards the RIGHT edge, dynamic three-quarter side view, both eyes visible looking right, feet planted. Compact and slightly wider than tall. One big crimson-to-orange domed mushroom cap with five fat glowing vanilla spots, golden yellow underside with a few broad ridges, one little sprout with TWO fresh lime mint leaves on top, a couple of tiny companion vermilion mushrooms growing from the left side of the cap. A rotund deep midnight aubergine fuzzy body under it, two little plump feet in a walking stride, two stubby fists, V-shaped EXPRESSIVE determined cream bushy eyebrows over enormous glossy vertical black oval eyes with warm white surrounds, round coral cheeks and a little fierce but adorable open smile. A teal leafy ruff around its neck. Highly legible large shapes. Hand-painted volume with soft grain, broad creamy specular highlights upper left, soft colored shadows, no line outlines. Match the reference finish at 145px in game. Single complete character cut out, filling the canvas almost to edges, narrow margin, no cropping, no floor, no shadow underneath, no loose particles or glow around the subject, no scenery, no labels, no props, no crown. Genuine transparent background PNG.
```

</details>

<details>
<summary>Mycélios en pleine charge (charge.png)</summary>

Références dans l’ordre d’envoi · `boss.png`

```text
Edit this transparent game character sprite for his powered-up faster running phase at half life. Keep precisely the same original character Mycélios, THREE QUARTERS FACING TO THE RIGHT, same body proportions, same height and width, same leaf sprout, same facial features, same gouache art style and lighting, same general silhouette and position. Only make the following changes: mushroom cap becomes a rich fiery ruby-red with golden luminous star-shaped markings instead of cream circles, soft internal light from the gills under the cap, his mint collar becomes fiery golden orange, his eyes become narrower with even more determined eyebrows, his mouth a fierce smile, arms a little further back like a sprinting runner, keeping both feet on the same baseline. The character is charging towards the RIGHT. Big simple readable shapes at 140px. Absolutely no flames, no extra objects, no detached particles, no ground, no halo around him, no background and no cast shadow. Fill the frame with a tiny safe margin. Same true transparent cutout. PNG.
```

</details>

<details>
<summary>Luciole (luciole.png)</summary>

Références dans l’ordre d’envoi · [pieces_luciole](References/pieces_luciole.png) · [luciole_tete_so](Exemples/luciole_tete_so.png)

```text
LUMA game art. Redesign the entire first image as an ORIGINAL enchanted forest costume for the same tower, on a transparent square 3 by 3 sprite sheet. First image STRICTLY controls the nine silhouettes, scale, camera angle, grid spacing, order and all eight orientations. Second image shows what the tower's southwest view ordinarily looks like and sets its identity and color. The designs must be clearly NEW but a compact leafy variation of that same friendly round magical orb. 
STYLE
The Luciole orb is a lovely emerald and turquoise flower bud with a circular magic chartreuse and lemon glowing lens in its front. Three beautiful overlapping pointed jade LEAVES form its outside shell with a distinctive pale mint vein and subtle aqua striations, one golden four-point sparkle motif inlaid on each flank, a small curled sprout poking up at back. Delicate bright gold ring around glowing lens, and an indigo band just behind. Pure lime-green glow, warm yellow-white center. Keep the width and height of each orb like the template, no broad wings, no limbs.
Every cell is one separate sprite, generous 12 percent fully transparent margin on all four sides of each cell. The 8 spherical lantern heads around the edge have NO bases attached. The base alone is in the single CENTER cell, a short upright dark wood stump base with a dark violet mount on top and little gold inlaid windows like reference, bronze trim, grass leaves at ankle height. Same soft gouache hand-painted volume, broad bright highlight always lit from upper left, soft slightly mottled grain, no outlines, no text. Center each sprite precisely where the original is. Keep sizes uniform, every sprite fully visible, no shadows on ground, no labels, no gridlines or background. TRUE alpha transparency required.
DIRECTIONS
Keep the orientations and perspective as in the original! TOP ROW: rear views of the same orb lantern facing northwest, north, northeast, all viewed from behind (light at the top points AWAY from the viewer, so NO visible glowing aperture in all three). MIDDLE ROW: perfect side profile pointing left with light at far left, the base alone, then perfect side profile pointing right with light at far right. BOTTOM ROW: front three quarter pointed down left, then straight on with glowing aperture in the center bottom, then front three quarter pointed down right; all 3 clearly show the glowing light lens. No further elements.
```

</details>

<details>
<summary>Comète (comete.png)</summary>

Références dans l’ordre d’envoi · [pieces_luciole](References/pieces_luciole.png) · [comete_tete_so](Exemples/comete_tete_so.png)

```text
LUMA game art. Redesign the entire first image as an ORIGINAL enchanted forest costume for the same tower, on a transparent square 3 by 3 sprite sheet. First image STRICTLY controls the nine silhouettes, scale, camera angle, grid spacing, order and all eight orientations. Second image shows what the tower's southwest view ordinarily looks like and sets its identity and color. The designs must be clearly NEW but a compact leafy variation of that same friendly round magical orb. 
STYLE
Comète is now a glossy vermilion and clementine orange acorn lantern with a big circular magic incandescent amber lens in its front. Orange and gold light above a warm pale cream glow. The shell is orange-red with bold pale shell marks and has a chocolate-brown acorn cap at back like a pinecone with overlapping golden brown scales and a tiny green two-leaf sprout sticking out on top. Warm bronze and dark aubergine ring around the bright orb lens. Small golden accents. Whimsical, extremely cute. NO blue at all anywhere in this design, red and orange exactly as second image. Keep the width and height of the bulb like the template. Do not copy the existing design. Make a new rendition of it.
Every cell is one separate sprite, generous 12 percent fully transparent margin on all four sides of each cell. The 8 spherical lantern heads around the edge have NO bases attached. The base alone is in the single CENTER cell, a short upright dark wood stump base with a dark violet mount on top and little gold inlaid windows like reference, bronze trim, grass leaves at ankle height. Same soft gouache hand-painted volume, broad bright highlight always lit from upper left, soft slightly mottled grain, no outlines, no text. Center each sprite precisely where the original is. Keep sizes uniform, every sprite fully visible, no shadows on ground, no labels, no gridlines or background. TRUE alpha transparency required.
DIRECTIONS
Keep the orientations and perspective as in the original! TOP ROW: rear views of the same orb lantern facing northwest, north, northeast, all viewed from behind (light at the top points AWAY from the viewer, so NO visible glowing aperture in all three). MIDDLE ROW: perfect side profile pointing left with light at far left, the base alone, then perfect side profile pointing right with light at far right. BOTTOM ROW: front three quarter pointed down left, then straight on with glowing aperture in the center bottom, then front three quarter pointed down right; all 3 clearly show the glowing light lens. No further elements.
```

</details>

<details>
<summary>Givre, le cœur et les cristaux (givre.png)</summary>

Références dans l’ordre d’envoi · [givre_01](Exemples/givre_01.png) · [bourgeons](Exemples/bourgeons.png)

```text
LUMA tower defense art. Make one transparent landscape-sheet 3:2 of six fully isolated game sprites in a precise 3 column by 2 row grid. First reference is the normal frost tower for its scale, camera and identity, second for the painterly glossy botanical style. The whole sheet is for original NEW icy flower designs in an enchanted moonlit forest. No text or background anywhere. All six sprites of uniform size and generous clear transparent padding between them, the same anchor within each square cell.
TOP ROW Three successive levels of the same blue frost tower in a special forest costume. Three-quarter high frontal angle just like first image. Each a squat circular plum bark wood base with thin metallic amber ring and gold windows, two mint leaves at its feet, light blue frost on the rim, surmounted by a huge flower of thick luminous pointed ice-crystal petals, broad and faceted, growing upward like a lotus. Chunky triangular aqua crystals, deep blue bottoms with a bright white icy vein, glowing light cyan edges, a tiny pale gold core. Top LEFT: rank 1, simple compact closed bud, three large pointed cyan crystal petals. Top MIDDLE: rank 2 with five such icy blue petals opening a little, medium height. Top RIGHT: rank 3 a magnificent blossom of seven blue petals, taller central crystal, gold trim at its base. Keep the WOOD BASE just as wide as the crystals and same width across all 3 stages. No clipping.
BOTTOM ROW Three separate simple game icons. Bottom LEFT a closeup of just the open cyan blue ice crystal flower without any base, for its icon. Bottom MIDDLE three warm GOLDEN YELLOW faceted crystal nuggets with tiny emerald leaves at the base for a money symbol. Bottom RIGHT one round puffy red heart-shaped ruby berry with just two tiny green leaves at the very top, for a health symbol. Bright glints and reflections from upper left, very charming painterly gradients, little paper texture, no outlines. No cast shadows, floating parts, letters, labels, gridlines, or numbers. Center each of the 6 cutouts in its own space. Transparent PNG.
```

</details>
