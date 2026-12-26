extends RefCounted
## Un dessin complet occupe environ 128 unités. Les éléments partagent le
## mouvement du bandeau, y compris quand il pivote sur la tranche.
const FX := preload("sparkle.gd")
const FIGURES := preload("res://assets/succes/figurines.png")
const PROPS := preload("res://assets/succes/accessoires.svg")
const STAR := preload("res://assets/succes/etoile.svg")
const ITEMS := [
	"fanion", "ile", "vague", "glacon", "rouage", "cle", "pages", "loupe",
	"couronne", "coffre", "couvercle", "note", "casquette", "recu", "rempart", "vie"
]
const GOLD := Color("ffda63")
const MINT := Color("62fff3")
const PINK := Color("ff668c")
const LIGHT := Color("fffbe4")
static var regions := preload("motifs.gd").regions()

var canvas: HudCanvas
var frame: Transform2D
var t: float
var progress: float
var lift: float


func _init(c: HudCanvas, pose: Transform2D, elapsed: float, phase: float) -> void:
	canvas = c
	frame = Transform2D(0., c._draw_offset) * pose
	t = elapsed
	progress = phase
	lift = sin(PI * phase)


func phase(start: float, end: float) -> float:
	return smoothstep(start, end, progress)


func pop(start := 0., duration := .45) -> float:
	var u := phase(start, start + duration)
	return u + .36 * sin(PI * u)


func place(p := Vector2.ZERO, angle := 0., stretch := Vector2.ONE) -> void:
	canvas.draw_set_transform_matrix(frame * Transform2D(angle, stretch, 0., p))


func piece(key: String, x: float, y: float, size: float, angle := 0., stretch := Vector2.ONE, color := Color.WHITE) -> void:
	if size < .5 or color.a <= .005:
		return
	place(Vector2(x, y), angle, stretch)
	var rect := Rect2(-.5 * size * Vector2.ONE, size * Vector2.ONE)
	if regions.has(key):
		canvas.draw_texture_rect_region(FIGURES, rect, regions[key], color)
	else:
		var i := ITEMS.find(key)
		assert(i >= 0, key)
		var src := Rect2(Vector2(i % 4, i / 4) * 256., Vector2.ONE * 256.)
		canvas.draw_texture_rect_region(PROPS, rect, src, color)


func star(x: float, y: float, size: float, angle := 0.) -> void:
	if size < .5:
		return
	place(Vector2(x, y), angle)
	FX.glow(canvas, Vector2.ZERO, Vector2.ONE * size, Color("ffa12694"))
	canvas.draw_image(STAR, 0., 0., size)


func glow(x: float, y: float, r: float, ink := GOLD) -> void:
	place()
	FX.glow(canvas, Vector2(x, y), Vector2.ONE * r, ink)


func line(a: Vector2, b: Vector2, w: float, ink: Color) -> void:
	place()
	FX.line(canvas, a, b, w, ink)


func dots(p: Vector2, radius: float, ink: Color) -> void:
	place()
	canvas.draw_circle(p, radius, ink, true, -1., true)


func sweep(center: Vector2, radius: Vector2, start: float, end: float, width: float, ink: Color, tilt := 0.) -> void:
	if absf(end - start) < .02 or width < .05 or radius.length_squared() < .01:
		return
	place(center, tilt)
	var pts := PackedVector2Array()
	for i in 41:
		pts.append(Vector2.from_angle(lerpf(start, end, i / 40.)) * radius)
	canvas.draw_polyline(pts, ink, width, true)


func coin(x: float, y: float, size: float, turn: float) -> void:
	piece("piece", x, y, size, -.14, Vector2(maxf(.12, absf(cos(turn))), 1.))


func flecks(ink: Color, count: int, offset: float, distance := 54.) -> void:
	for i in count:
		var u := phase(offset + i * .018, offset + i * .018 + .43)
		if u <= 0. or u >= 1.:
			continue
		var d := Vector2.from_angle(i * TAU / count + .43)
		var p := d * distance * (1. - (1. - u) ** 2) + Vector2.DOWN * u * u * 11.
		line(p - d * 13. * sin(u * PI), p, 5. * sin(u * PI), ink)


func chest(open: float) -> void:
	piece("couvercle", 0, -6. - 30. * open, 112., -.12 * open)
	glow(0, -7, 42. * open, GOLD)
	for i in 3:
		coin(28. * (i - 1), 1. - (16. if i == 1 else 8.) * open, 36., (1. - open) * TAU)
	piece("coffre", 0, 20., 112.)

