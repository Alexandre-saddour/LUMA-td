extends RefCounted
## Mesures dans le repère du pied, recalculées à chaque changement de vue.
const COURBE := preload("res://scripts/presentation/vfx/assembly_motion.gd")
const DUREE := .19
const ORDRE := ["socle", "affut", "mobile", "avant", "detail"]
const ENTREES := {
	"socle": Vector2(0, -38),
	"affut": Vector2(-73, -40),
	"mobile": Vector2(79, -44),
	"avant": Vector2(-54, 6),
	"detail": Vector2(0, -80)
}

var sprite: Sprite2D
var indice: int
var demi: Vector2
var couche: String
var repos: Transform2D
var centre: Vector2
var entree: Vector2
var angle: float
var debut: float
var pivot: Vector2
var impact: Vector2


func installer(image: AtlasTexture, miroir: float, id: String) -> void:
	couche = image.resource_name
	repos = sprite.transform
	centre = repos * (image.margin.position + image.region.size * .5 - TowerSkin.CELL * .5)
	pivot = centre
	impact = centre
	entree = ENTREES[couche] * Vector2(miroir, 1.)
	demi = image.region.size * repos.get_scale().abs() * .5
	indice = ORDRE.find(couche)
	debut = indice * .075
	angle = -.004 * entree.x
	match couche:
		"socle":
			pivot = Vector2.ZERO
			impact = Vector2(0, -6)
		"mobile":
			match id:
				"givre", "iem", "inhibitrice":
					entree = Vector2(0., -88.)
					angle = .78 * miroir
				"canon", "artillerie", "comete":
					entree = Vector2(58. * miroir, -86.)
					angle = -.51 * miroir
				"sniper", "railgun":
					entree = Vector2(100. * miroir, -24.)
					angle = -.09 * miroir
		"avant":
			entree.x = 62. if centre.x > 0 else -62.
			angle = -.003 * entree.x
		"detail":
			entree.x = centre.x * .58
			angle = .39 * miroir


func poser(t: float) -> void:
	var u := clampf((t - debut) / DUREE, 0., 1.)
	if u >= 1.:
		return
	var vol := 1. - COURBE.sample(u)
	var decalage := entree * vol
	decalage.y -= 11. * sin(PI * u / COURBE.IMPACT) * maxf(0., vol)
	var echelle := Vector2.ONE * (1. - .32 * vol)
	if couche == "socle":
		echelle = Vector2(1. - .19 * vol, 1. - .50 * vol)
	appliquer(pivot, decalage, angle * vol, echelle, smoothstep(0., .39, u))


func appliquer(ancre: Vector2, decalage: Vector2, rotation: float, echelle: Vector2, alpha: float, biais := 0.) -> void:
	var geste := Transform2D(rotation, echelle, biais, ancre + decalage)
	sprite.transform = geste.translated_local(-ancre) * repos
	sprite.modulate.a = alpha
