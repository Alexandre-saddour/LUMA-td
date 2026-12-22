@tool
extends Node2D
## Détails au-dessus de l'eau et derrière la piste. L'horloge est celle du jeu.
const Cours := preload("cours.gd")
const Profil := preload("profil.gd")
var lit: Cours
var profil: Profil
var graine: int
var temps := 0.0
var cascade: Node2D

func _ready() -> void:
	# Les pierres et les touffes restent dans la liste de dessin statique.
	if lit.chute >= 0.0 and lit.matiere != Cours.Matiere.FAILLE:
		cascade = Node2D.new()
		cascade.position = lit.courbe.sample_baked(lit.courbe.get_baked_length() * lit.chute)
		cascade.draw.connect(_cascade)
		add_child(cascade, false, Node.INTERNAL_MODE_BACK)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var courbe := lit.courbe
	var taille := courbe.get_baked_length()
	var eau := lit.matiere == Cours.Matiere.EAU
	var teinte := Color("b8fef2") if eau else profil.soleil
	var s := 10.0
	while s < taille - 10.0:
		var pose := courbe.sample_baked_with_rotation(s)
		var cote := 1.0 if rng.randf() > 0.5 else -1.0
		var point := pose.origin + pose.y * lit.largeur * 0.54 * cote
		var echelle := rng.randf_range(0.55, 1.25)
		draw_set_transform(point, 0, Vector2(1.0, 0.66)*echelle)
		var taille_pierre := rng.randf_range(2.2, 5.2)
		draw_circle(Vector2(0, 1), taille_pierre + 1, Color(profil.ombre, 0.63), true, -1, true)
		draw_circle(Vector2.ZERO, taille_pierre, profil.roche, true, -1, true)
		draw_circle(Vector2(0, -1.6), taille_pierre * 0.88, profil.herbe.lerp(teinte, 0.25), true, -1, true)
		if eau:
			for i in 4:
				var pointe := Vector2(rng.randf_range(-10,10), rng.randf_range(-13,-3))
				var base := Vector2(3.0 - i, -0.5)
				var couleur := profil.herbe.lerp(profil.soleil, rng.randf())
				draw_colored_polygon(PackedVector2Array([base, pointe, base + Vector2(2.8, -1.0)]), couleur)
		s += rng.randf_range(17.0, 61.0)
	draw_set_transform(Vector2.ZERO)
	if lit.matiere == Cours.Matiere.FAILLE:
		for pos in [0.0, taille]:
			var p := courbe.sample_baked(pos)
			var vers := -1.0 if pos else 1.0
			var axe := (p - courbe.sample_baked(pos + vers * 15)).normalized()
			for i in 3:
				var direction := axe.rotated((i-1)*0.75)
				var fin := p + direction * rng.randf_range(24.0,42.0)
				var milieu := p.lerp(fin,0.47) + direction.orthogonal() * 4.0
				draw_colored_polygon(PackedVector2Array([p-direction.orthogonal()*6, milieu, fin, milieu + direction.orthogonal()*3, p+direction.orthogonal()*6]), profil.ombre)

func _cascade() -> void:
	var largeur := lit.largeur
	var reflets := Color("e6fffa") if lit.matiere == Cours.Matiere.EAU else Color("ffdd64")
	var lit_sombre := Color("248aab") if lit.matiere == Cours.Matiere.EAU else Color("bb3045")
	var bas := Vector2(4, largeur*0.52)
	var haut := -Vector2(4, largeur*0.5)
	for i in 17:
		var u := i / 16.0 - 0.5
		var a := haut + Vector2(u * largeur, u * u * 5)
		var b := bas + Vector2(u * largeur * 1.22, -u*u * 6)
		var vague := fposmod(temps*1.6 + i * 0.618, 1.0)
		cascade.draw_line(a, b, lit_sombre.lerp(reflets, 0.46 + 0.27*cos(i*2.4)), largeur*0.08, true)
		cascade.draw_line(a.lerp(b, maxf(0, vague-0.42)), a.lerp(b, vague), Color(reflets,0.77), 1.1, true)
		cascade.draw_circle(a, 1.7, reflets, true, -1, true)
		cascade.draw_circle(b + Vector2(0, 2*sin(vague*TAU)), 2.3 + vague, Color(reflets,0.79), true, -1, true)
