extends "res://ville/archipel/chantier/plan.gd"
## La lumière qui dessine la tour remonte jusqu'au mât, puis passe dans la lanterne.
const FOYER := Vector2(100, 66)
const MAT := Vector2(100, 16)
var echelle_signal := 1.


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	ambiance = Color("050c30")
	contraste = .62


func assombrissement() -> float:
	return contraste * smoothstep(-.06, .13, temps) * (1. - smoothstep(.96, 1.58, temps))


func derriere() -> void:
	_lueur(Vector2(100, 96), 164., Color("197fff", .60 * smoothstep(0, .15, temps) * (1. - smoothstep(.88, 1.51, temps))))
	_spirale(false)
	_poussiere()


func _course(u: float) -> Vector2:
	var angle := TAU * 2.35 * u
	var rayon := lerpf(66., 32., u) * (1. - smoothstep(.81, 1., u))
	return Vector2(100. - rayon * cos(angle), 186. - 170. * u + 12. * sin(angle))


func _spirale(devant: bool) -> void:
	var phase := (temps - .048) / .797
	if phase < 0. or phase > 1.31:
		return
	for i in 46:
		var u := phase - i * .0065
		if u < .0065 or u > 1. or (sin(TAU * 2.35 * u) > 0.) != devant:
			continue
		var point := _course(u)
		var precedent := _course(u - .0065)
		var k := (1. - i / 46.) * smoothstep(.0, .08, u)
		_canvas.draw_line(precedent, point, Color(OR, .39 * k), 11. * k, true)
		_canvas.draw_line(precedent, point, Color("ffb321"), 5.8 * k, true)
		_canvas.draw_line(precedent, point, CREME, 2.4 * k, true)
	if devant:
		var a := smoothstep(.0, .11, phase) * (1. - smoothstep(.98, 1.15, phase))
		_eclat(_course(minf(phase, 1.)), 13. * a, OR, phase * 1.7)
		for j in 12:
			var u := (j + .5) / 12.
			var age := clampf((phase - u) / .28, 0., 1.)
			var q := _course(u) + Vector2(8. * cos(j * 4.), -21.) * age
			_eclat(q, 4.7 * sin(age * PI), CIEL, .3 + age)


func acteurs() -> void:
	_spirale(true)
	var flux := smoothstep(.826, .954, temps)
	if temps > .81 and temps < 1.08:
		var a := 1. - smoothstep(.953, 1.08, temps)
		var entree := MAT.lerp(FOYER, flux)
		_canvas.draw_line(MAT, entree, Color(OR, a * .65), 7., true)
		_canvas.draw_line(MAT, entree, Color(IVOIRE, a), 2.6, true)
		_eclat(entree, 15. * a, OR, flux * .73)
	var u := clampf((temps - .915) / .735, 0., 1.)
	if u <= 0. or u >= 1.:
		return
	var intensite := smoothstep(.0, .11, u) * (1. - smoothstep(.62, 1., u))
	var angle := lerpf(-.40, .22, smoothstep(.03, 1., u))
	var dir := Vector2.from_angle(angle)
	var n := dir.orthogonal()
	var longueur := smoothstep(0., .26, u) * 390. * echelle_signal
	if longueur < .25:
		return
	for signe in [-1, 1]:
		for i in 3:
			var rayon: float = [94., 59., 15.][i] * echelle_signal
			var bord: Vector2 = FOYER + dir * signe * longueur
			var a: float = intensite * [.25, .44, .53][i]
			var teinte := Color(OR if i == 0 else CREME, a)
			_canvas.draw_polygon(
				PackedVector2Array([FOYER - n * 6., bord - n * rayon, bord + n * rayon, FOYER + n * 6.]),
				PackedColorArray([teinte, Color(OR, 0.), Color(OR, 0.), teinte])
			)
		for i in 6:
			var t := clampf((u - .04 - i * .065) / .5, 0., 1.)
			var q: Vector2 = FOYER + dir * (47. + i * 28. + 12. * t) * signe + n * (8. * sin(4.7 * i))
			_eclat(q, (4. + i % 3 * 2.) * sin(t * PI) * echelle_signal, IVOIRE, t * .7)
	_lueur(FOYER, 78. * echelle_signal, Color(OR, intensite * .87))
	_lueur(FOYER, 38. * echelle_signal, Color(CREME, intensite))
	_eclat(FOYER, 24. * intensite * echelle_signal, CREME, .51 * u)
	_eclat(MAT, 9. * sin(u * PI) * echelle_signal, OR, .42 * u)
