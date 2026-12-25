extends "res://ville/archipel/chantier/finales.gd"


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	ambiance = Color("170638")
	contraste = .81
	filtre.shader = preload("res://ville/archipel/chantier/projection.gdshader")
	filtre.set_shader_parameter("etoile_filante", true)
	filtre.set_shader_parameter("sens", direction)


func derriere() -> void:
	_lueur(
		limites.get_center(),
		147,
		Color("8255ff", .66 * smoothstep(.04, .23, temps) * (1. - smoothstep(.90, 1.38, temps)))
	)


func acteurs() -> void:
	_peindre(temps)


func _passage(v: float) -> Vector2:
	return Vector2(100. - direction * 119. * cos(v * PI), 190. - 61. * v + 12. * sin(v * PI))


func _peindre(t: float):
	var s: float = (t - .31) / 1.01 * 3.
	if s < -.18 or s > 3.78:
		return
	var v: float = clampf(s, 0., 3.)
	var tete := _passage(v)
	var points := PackedVector2Array()
	var tailles := PackedFloat32Array()
	var a := smoothstep(-.18, .02, s) * (1. - smoothstep(3., 3.46, s))
	for i in 55:
		var u: float = maxf(0., s - .77 + i * .77 / 54.)
		if u > 3. or (u == 0 and i < 54):
			continue
		var point := _passage(u)
		points.append(point)
		var k := smoothstep(0., .86, i / 54.) * smoothstep(0., .15, u) * (1. - smoothstep(3., 3.77, s))
		tailles.append((6.3 + 2.6 * absf(sin(u * PI))) * k)
	if points.size() > 1:
		_bande(points, tailles, Color("ff51af", .23), 1.6)
		_bande(points, tailles, Color("ec3d7c"), 1.0)
		_bande(points, tailles, Color("ff9b0a"), .29)
		_bande(points, tailles, Color("ffe129"), -.36)
		_bande(points, tailles, Color("fffcc7"), -.96)
	_lueur(tete, 43. * a, Color("ffae1a", a))
	_eclat(tete, 17. * a, Color("ffb808"), t * 2.4)
	_etoile(tete, 10. * a, Color.WHITE, t * 2.4)
	for j in 9:
		var age: float = (s - .18 - j * .324) / .73
		if age <= 0 or age >= 1:
			continue
		var point := _passage(.18 + j * .324) + Vector2(7. * sin(j), -age * (16. + j))
		_eclat(point, (6. + j % 3) * sin(PI * age), OR, age * .4)
