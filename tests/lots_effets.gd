extends SceneTree
## Les lots gardent l'ordre des calques et les badges suivent les constructions.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Modules := preload("res://scripts/presentation/vfx/module_fx.gd")
const JARDIN := preload("res://content/levels/jardin.tres")
var erreurs := 0

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	_geometrie()
	_badges()
	quit(int(erreurs > 0))

func _geometrie() -> void:
	var parent := Node2D.new()
	var lot := Plans.Lot.new(parent, Plans.PARTICULE)
	lot.intensite = .5
	for motif in range(Plans.TIR_ROUGE, Plans.Lot.FIL + 1):
		lot.quad(Vector2.ZERO, Vector2(3, 5), Color.WHITE, 0, motif)
		var x := 2 * motif
		var uv := PackedVector2Array([Vector2(x, 0), Vector2(x + 1, 0), Vector2(x + 1, 1), Vector2(x, 1)])
		_verifier(lot._uv.slice(-4) == uv, "Coordonnées du motif %d" % motif)
		_verifier(lot._couleurs[-1].a == .5, "Intensité du motif %d" % motif)
	var chemin := PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(2, 0)])
	lot.ruban(chemin, 4, Color.WHITE, .25)
	_verifier(lot._points[-7] == lot._points[-4] and lot._points[-6] == lot._points[-1],
			"Jonction entre deux tronçons")
	_verifier(lot._couleurs[-7].a == .375 and lot._couleurs[-2].a == .25, "Dégradé du ruban")
	lot.vider()
	lot.quad(Vector2.ZERO, Vector2.ONE, Color.TRANSPARENT)
	_verifier(lot._points.is_empty() and lot._uv.is_empty() and lot._couleurs.is_empty(), "Extinction du dernier effet")
	parent.free()

func _badges() -> void:
	var route := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(1600, 0)]), .8)
	var plateau := BoardLayout.new(route)
	plateau.add_slot(Vector2(200, 0))
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(2000)
	s.start(JARDIN, plateau)
	var jeu := s.game
	var fx := Modules.new()
	_verifier(jeu.build(0, "luciole"), "Construction")
	var t := jeu.towers[0]
	t.custom_modules = PackedStringArray(["", "M005"])
	s.launch()
	jeu.time = 4
	fx.update(jeu)
	_verifier(fx._lit.size() == 1 and fx._lit.has(1), "Premier emplacement vide, second allumé")
	t.counters.reserve_at = 10
	fx.update(jeu)
	jeu.time += .18
	fx.update(jeu)
	_verifier(fx._lit.has(1) and fx._lit[1].fill == 0, "Extinction progressive")
	jeu.time += .02
	fx.update(jeu)
	_verifier(fx._lit.is_empty(), "Fin de l'extinction")
	jeu.time = 11
	fx.update(jeu)
	_verifier(fx._lit.has(1), "Nouvelle réserve")
	_verifier(jeu._shop.sell(0, true) and jeu.build(0, "luciole"), "Remplacement sur le même socle")
	fx.update(jeu)
	_verifier(jeu.towers[0].build_id != t.build_id and fx._lit.is_empty(), "Aucun badge hérité")
