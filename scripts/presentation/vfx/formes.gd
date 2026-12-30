@tool
extends RefCounted
## Planche des lumières du portail et des six ambiances. Les marges protègent
## les bords transparents. Les tailles incluent la frange anticrénelée de Godot.

const COTE := 1024
const MARGE := 2.5
const RAYONS := [1.3, 2.0, 2.7, 2.1, 3.1, 4.1, 1.6]
const REFLET := 6
const BULLE := 8
const SABLE := 12
const AURA := 16
const NEIGE := 20
const FEU := 24
const BRAISE := 28
const HALO := 32
const POLLEN := 36
const LUEUR := 40
const ETOILE := 41
const BOIS := 42
const SOURCES := ["res://assets/etoile.webp", "res://assets/bois/etoile.webp"]
# Veille (@tool) lit déjà ces régions à l'instanciation pendant l'export.
static var regions := _regions()

static func _regions() -> Array[Rect2]:
	var cases: Array[Rect2] = []
	for i in LUEUR:
		var coin := Vector2(i % 8, floori(i / 8.0)) * 128 + Vector2.ONE * 16
		cases.append(Rect2(coin / COTE, Vector2.ONE * 96 / COTE))
	cases.append(Rect2(Vector2(32, 800) / COTE, Vector2(192, 192) / COTE))
	for i in SOURCES.size():
		var image := load(SOURCES[i]) as Texture2D
		cases.append(Rect2(Vector2(288 + 256 * i, 800) / COTE, image.get_size() / COTE))
	return cases

static func demi_trait(delta: Vector2, largeur: float) -> Vector2:
	return delta.abs() * 0.5 + Vector2.ONE * (largeur * 0.5 + MARGE)
