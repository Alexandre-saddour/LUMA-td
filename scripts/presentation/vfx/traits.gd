extends RefCounted
## Un trait anticrénelé occupe quatre sommets opaques et quatre sommets
## transparents. La frange s'affine avec le trait en fin d'animation.
const FACES := [0, 1, 2, 0, 2, 3,
	0, 4, 5, 0, 5, 1, 1, 5, 6, 1, 6, 2, 2, 6, 7, 2, 7, 3, 3, 7, 4, 3, 4, 0]

static func demi_largeur(largeur: float) -> float:
	# Le cœur du trait s'élargit progressivement entre 2,5 et 5 unités.
	return lerpf(largeur * .25, largeur * .5 - .3125, clampf((largeur - 2.5) / 2.5, 0, 1))

static func points(a: Vector2, b: Vector2, largeur: float) -> PackedVector2Array:
	var axe := a.direction_to(b)
	var frange := 1.25 * minf(1, largeur * .5)
	var demi := demi_largeur(largeur)
	var interieur := axe.orthogonal() * demi
	var exterieur := axe.orthogonal() * (demi + frange)
	var bout := axe * frange
	return PackedVector2Array([a - interieur, b - interieur, b + interieur, a + interieur,
			a - bout - exterieur, b + bout - exterieur, b + bout + exterieur, a - bout + exterieur])

static func couleurs(c: Color) -> PackedColorArray:
	var vide := Color(c, 0)
	return PackedColorArray([c, c, c, c, vide, vide, vide, vide])
