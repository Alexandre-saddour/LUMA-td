extends RefCounted
## Superposition partagée par toutes les armes. Les nappes restent sous les
## acteurs, les étincelles passent devant et les gains restent lisibles.
const Lot := preload("res://scripts/presentation/vfx/batch.gd")
const Couronne := preload("rank_five/couronne.gd")
const PARTICULE := preload("res://scripts/presentation/vfx/particle.gdshader")
const RANG_CINQ := 4 # Indice du cinquième rang, indépendant du plafond débloqué.
const TIR_ROUGE := -1 # UV négatifs pour teinter un seul faisceau et ses lumières dans les lots partagés.
const SOL_V := preload("res://scripts/presentation/vfx/rank_five/field.gdshader")
enum { POLLEN, CANON, LENTILLE, RAIL, LAVE, FEU, FOUDRE = 7, ROSE, FOURNAISE }
enum { IEM = 1, FLEUR, CHOC, VISEUR }
enum { AURORE, LOTUS, DOME, MAGMA, LOTUS_VERT = 5 }
enum { RUPTURE = 1, PORTE = 3, SOLEIL, COLONNE, ECLAIR = 7, ORBITE }

var couronnes: Dictionary[int, Couronne] = {}
var terrain := Vector2.ONE
var sol: Lot
var sol_v: Lot
var feu: Lot
var fond: Lot
var jets: Lot
var flammes: Lot
var accents: Lot
var grains: Lot
var lumieres: Lot

func _init(parent: Node2D, portee: Node2D) -> void:
	sol = Lot.new(portee, preload("res://scripts/presentation/vfx/attack_field.gdshader"), true)
	sol_v = Lot.new(portee, SOL_V, true)
	feu = Lot.new(portee, preload("res://scripts/presentation/vfx/rank_five/fire.gdshader"), true)
	fond = Lot.new(parent, PARTICULE, true)
	jets = Lot.new(parent, preload("res://scripts/presentation/vfx/beam.gdshader"), true)
	flammes = Lot.new(parent, preload("res://scripts/presentation/vfx/blast.gdshader"), true)
	accents = Lot.new(parent, preload("res://scripts/presentation/vfx/rank_five/signature.gdshader"), true)
	grains = Lot.new(parent, PARTICULE, true)
	lumieres = Lot.new(parent, preload("res://scripts/presentation/vfx/attack_light.gdshader"), true)

func vider() -> void:
	sol.vider()
	sol_v.vider()
	feu.vider()
	fond.vider()
	jets.vider()
	flammes.vider()
	accents.vider()
	grains.vider()
	lumieres.vider()

## Les couches additives saturent plus vite que les tracés opaques.
func exposition(facteur: float) -> void:
	sol.intensite = facteur
	sol_v.intensite = facteur * facteur
	feu.intensite = facteur
	accents.intensite = facteur * sqrt(facteur)
	fond.intensite = facteur
	grains.intensite = sqrt(facteur)
	lumieres.intensite = 0.84 * facteur * facteur
	flammes.intensite = sqrt(facteur)

## Influence d'un champ voisin, dans le plan du sol avant projection.
static func couverture(delta: Vector2, portees: float, projection: Vector2, age: float) -> float:
	var distance := (delta / projection).length() / portees
	var opacite := smoothstep(0.0, 0.19, age) * (1.0 - smoothstep(0.41, 0.82, age))
	return (1.0 - smoothstep(0.26, 1.0, distance)) * opacite

func signature(motif: int, p: Vector2, demi: Vector2, f: float, phase: float, alpha: float, angle := 0.0) -> void:
	accents.quad(p, demi, Color(f, phase, 0, alpha), angle, motif)

func surface(motif: int, p: Vector2, rayon: float, f: float, phase: float, alpha: float) -> void:
	sol_v.quad(p, terrain * (rayon / 0.95), Color(f, phase, 0, alpha), 0, motif)

func champ(famille: int, p: Vector2, rayon: float, f: float, phase: float, alpha: float) -> void:
	sol.quad(p, terrain * (rayon / 0.95), Color(f, famille / 6.0, phase, alpha))

func flash(motif: int, p: Vector2, taille: float, f: float, phase: float, alpha: float, angle := 0.0, rouge := false) -> void:
	lumieres.quad(p, Vector2.ONE * taille, Color(f, motif / 12.0, phase, alpha), angle, TIR_ROUGE if rouge else 0)

func etoile(p: Vector2, rayon: float, teinte: Color, angle := 0.0) -> void:
	grains.quad(p, Vector2(0.82, 1.0) * rayon, teinte, angle, Lot.ETOILE)

func anneau(p: Vector2, rayon: float, teinte: Color, ratio := 1.0, angle := 0.0) -> void:
	grains.quad(p, Vector2(1.0, ratio) * rayon, teinte, angle, Lot.ANNEAU)

## Gerbe balistique. Le dernier tiers de chaque trajectoire s'éteint
## indépendamment des autres. La pointe s'oriente selon la vitesse instantanée.
func gerbe(p: Vector2, f: float, phase: float, teinte: Color, n: int, rayon: float,
		gravite := 0.0, axe := 0.0, ouverture := TAU, force := 1.0) -> void:
	if f < 0 or f >= 1:
		return
	for i in n:
		var s := fposmod(phase + i * 0.61803, 1.0)
		var u := f / (0.55 + 0.45 * s)
		if u >= 1:
			continue
		var angle := axe + ouverture * ((i + 0.5 + 0.27 * sin(i * 3.42 + phase * TAU)) / n - 0.5)
		var dir := Vector2.from_angle(angle)
		var v := dir * rayon * (0.49 + 0.61 * fposmod(i * 0.417 + phase, 1.0))
		v.y -= 0.47 * gravite
		var pos := p + v * (1.0 - pow(1.0 - u, 2.7)) + Vector2.DOWN * gravite * u * u
		var vitesse := v * (1.0 - u) + Vector2.DOWN * gravite * u
		var alpha := 1.0 - smoothstep(0.46, 1.0, u)
		var r := force * (0.5 + s * 0.7) * (1.0 - 0.62 * u)
		var couleur := Color(teinte, alpha * teinte.a)
		if i % 4 == 0:
			etoile(pos, r * (8.0 + 9.0 * sin(u * PI)), couleur, u * 1.8 + s)
		else:
			var demi := Vector2(minf(17, 3.5 + vitesse.length() * 0.13), 3.0) * r
			grains.quad(pos, demi, couleur, vitesse.angle(), Lot.TRAIT)
