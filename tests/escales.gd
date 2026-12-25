extends SceneTree
## Contrôle les calques de l’atlas, les pivots, la pause et les skins en miroir.

const Terrasse := preload("res://scripts/presentation/map/terrain/terrasse.gd")
const MIROIRS := [3, 11, 12, 14, 15, 16, 22, 23, 25, 28, 29]
const SERRES := ["serre", "serre_lagon", "serre_canopee", "serre_eclipse"]
var erreurs := 0
var accessoires := {}
var fonds := {}
var pistes := {}

func _initialize() -> void:
	_verifier_cartes.call_deferred()

func _verifier(condition: bool, texte: String) -> void:
	if not condition:
		erreurs += 1
		push_error(texte)

func _proportions(carte: MapView, numero: int) -> void:
	# Mesures dans le dessin de l'île, indépendantes du zoom du joueur.
	var k: float = 1.0 / carte.get_node("Decor").scale.x
	var combat: GameSkin = carte.effets.skin
	var socle := carte.get_node("Socles").get_child(0) as BuildSlot
	var tour := combat.towers.luciole
	var taille := k * tour.width / carte.skin.towers.luciole.width
	_verifier(is_equal_approx(taille, maxf(0.50, k * 1.4)), "Lisibilité de Luciole • %d" % numero)
	_verifier(is_equal_approx(taille, k * socle.taille_tour), "Aperçu de la tour • %d" % numero)
	_verifier(k * socle.taille_socle >= 0.334 and socle.taille_socle <= socle.taille_tour, "Taille du socle • %d" % numero)
	for id in carte.skin.creatures:
		var origine := carte.skin.creatures[id]
		var visible := combat.creatures[id]
		_verifier(is_equal_approx(k * visible.width, taille * origine.width), "Échelle de %s par rapport à Luciole • %d" % [id, numero])
		_verifier(is_equal_approx(k * visible.bar_width, taille * origine.bar_width), "Barre de vie de %s • %d" % [id, numero])
	var canon := carte.skin.towers.luciole.shot_origin(3, Vector2.LEFT)
	_verifier((tour.shot_origin(3, Vector2.LEFT) * k).is_equal_approx(canon * taille), "Tir au rang 4 • %d" % numero)
	for porte in carte.get_node("Acces").get_children():
		var rapport: float = absf(porte.scale.x) * k / maxf(0.40, k)
		_verifier(rapport >= 0.90 and rapport <= 1.01, "Proportions de %s • %d" % [porte.name, numero])

func _serres(jeu: Node, numero: int) -> void:
	var carte: MapView = jeu.carte
	var s: GameSession = jeu.session
	var serre: Sprite2D = carte.get_node("Acces/Sortie/Serre_01")
	var ombre: Sprite2D = carte.get_node("Acces/Sortie/Ombre")
	var arrivee := s.game.board.route.sample(INF).origin
	var point := carte.to_global(arrivee)
	var repere := serre.global_transform
	_verifier((repere.x.x < 0) == (numero in MIROIRS), "Miroir • %d" % numero)
	_verifier(not serre.centered and serre.offset == Vector2(-456, -920), "Pivot de la porte")
	_verifier(ombre.visible and ombre.texture != null and ombre.global_position.is_equal_approx(point), "Ombre indépendante")
	for id in SERRES:
		if id != "serre":
			_verifier(s.collection.purchase(id, s.wallet), "Achat de " + id)
		carte.equip(s.collection, s.game)
		_verifier(serre.texture == carte.skin.outfits[id] and serre.texture.get_size() == Vector2(1312, 1104), "Texture • " + id)
		_verifier(serre.global_transform == repere and serre.global_position.is_equal_approx(point), "Porte à l’arrivée • " + id)
		var centre := serre.to_global(serre.get_rect().get_center())
		var coin := serre.to_global(serre.get_rect().position + Vector2(5, 5))
		_verifier(jeu.controls._target(coin) != "city", "Coin transparent • " + id)
		_verifier(jeu.controls._target(point) == "city", "Porte de la serre • " + id)
		for presse in [true, false]:
			var clic := InputEventMouseButton.new()
			clic.button_index = MOUSE_BUTTON_LEFT
			clic.position = centre
			clic.pressed = presse
			root.push_input(clic, true)
		jeu.actualiser(0.0)
		_verifier(s.modal == "city" and jeu.hud.city.visible, "Ouverture de la ville • %d • %s" % [numero, id])
		s.back()
		jeu.actualiser(0.0)
	_verifier(s.wallet.balance == 0 and s.collection.toggle("serre"), "Trois achats et retour au classique")
	carte.equip(s.collection, s.game)
	_verifier(serre.texture == carte.skin.outfits.serre, "Rétablissement sans achat")

func _piste(carte: MapView, plateau: BoardLayout, numero: int) -> void:
	var chemin := carte.get_node("Chemin")
	if chemin.illustration_active:
		var dessin: Texture2D = chemin.illustration
		_verifier(dessin.get_size() == Vector2(3520, 1440), "Chemin double définition • %d" % numero)
		_verifier(not chemin.piste and chemin.lits.is_empty() and chemin.ponts.is_empty(), "Piste classique seule • %d" % numero)
		var affiche: bool = chemin.relief_actif and chemin.relief_precalcule != null
		_verifier(carte.get_node("Decor/Ile/Collines").visible == affiche, "Fond et relief local • %d" % numero)
		for piece in carte.get_node("Decor").get_children():
			if piece is Terrasse:
				_verifier(not piece.visible, "Terrasse désactivée • %d" % numero)
		_alignement(carte, plateau, numero, chemin.CADRE_ILLUSTRATION, dessin.get_image(), true)
		# Tester en mémoire les mêmes courbes avec l'habillage modulaire.
		chemin.relief_precalcule = null
		chemin.relief_actif = true
		chemin.recomposer()
	_verifier(chemin.piste != null and chemin.piste.masque != null, "Piste générée • %d" % numero)
	if not chemin.piste or not chemin.piste.masque:
		return
	var cadre: Rect2 = chemin.piste.cadre
	var piste: Texture2D = chemin.piste.masque
	_verifier(piste.get_size() == cadre.size, "Un texel du champ par pixel de l'île")
	var image := piste.get_image()
	if not image:
		# Le moteur de rendu factice ne permet pas la relecture GPU.
		image = preload("res://scripts/presentation/map/terrain/empreinte.gd").calculer(
			chemin.courbes(), chemin.largeur / chemin.scale.x, chemin.projection_y, cadre)
	pistes[hash(image.get_data())] = true
	_alignement(carte, plateau, numero, cadre, image, false)

func _alignement(carte: MapView, plateau: BoardLayout, numero: int, cadre: Rect2, image: Image, classique: bool) -> void:
	var chemin := carte.get_node("Chemin")
	var echelle := Vector2(image.get_size()) / cadre.size
	for route in plateau.routes:
		for s in range(0, ceili(route.length), 4):
			var point: Vector2 = chemin.to_local(carte.to_global(route.sample(s).origin))
			var pixel := Vector2i((point - cadre.position) * echelle)
			var teinte := image.get_pixelv(pixel) if cadre.has_point(point) else Color.TRANSPARENT
			if (teinte.a < 0.5 if classique else teinte.r < 0.86):
				_verifier(false, "Trajectoire hors du dessin • carte %d, distance %d" % [numero, s])
				break

func _verifier_cartes() -> void:
	for numero in range(1, 31):
		var jeu = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		jeu.preferences = false
		jeu.session.profile.wallet = GoldWallet.new(3 * SkinCollection.BUILDING_PRICE)
		jeu.session.sound = false
		root.add_child(jeu)
		var carte: MapView = jeu.carte
		var decor := carte.get_node("Decor") as Node2D
		_verifier(decor.global_transform.is_equal_approx(jeu.hud.camera.cadrage), "Cadrage du fond • %d" % numero)
		_verifier(carte.get_node("Chemin").global_transform.is_equal_approx(decor.global_transform), "Piste alignée sur le fond • %d" % numero)
		var cadre := decor.global_transform * TerrainCamera.CADRE_ILE
		for acces in carte.get_node("Acces").get_children():
			var sprite := acces.get_node("Serre_01" if acces.name == &"Sortie" else "Portail_01") as Sprite2D
			_verifier(cadre.encloses(sprite.global_transform * sprite.get_rect()), "Accès entier • %d • %s" % [numero, acces.name])
		var fond: Texture2D = decor.get_node("Ile").texture
		_verifier(fond.get_size() * (decor.get_node("Ile") as Sprite2D).scale == Vector2(1920, 1080), "Fond du biome")
		fonds[fond.resource_path] = true
		for objet in decor.get_children():
			if objet is Sprite2D and objet.texture.resource_path.begins_with("res://assets/atlas/accessoires/"):
				accessoires[objet.texture.resource_path] = true
		var astre := decor.get_node("Planete") as Sprite2D
		var avant := astre.position
		jeu.session.advance(0.73)
		jeu.actualiser(0.73)
		var apres := astre.position
		_verifier(avant != apres, "Mouvement de la planète")
		var guide: float = carte.portee._guide
		_verifier((guide > 0) == (jeu.session.game.board.routes.size() > 1), "Guidage avant la vague • %d" % numero)
		jeu.session.menu("pause")
		jeu.session.advance(0.8)
		jeu.actualiser(0.8)
		_verifier(apres == astre.position, "Arrêt du décor en pause")
		_verifier(guide == carte.portee._guide, "Arrêt des flèches en pause")
		jeu.session.menu("")
		for index in jeu.session.game.board.slots.size():
			carte.portee.actualiser(jeu.session.game, -1, index, "givre")
			_verifier(carte.portee._guide < 0, "Priorité à la portée de tir")
			_verifier(not carte.portee._passages.is_empty(), "Portée de Givre • carte %d, socle %d" % [numero, index + 1])
		jeu.actualiser(0.0)
		_serres(jeu, numero)
		_proportions(carte, numero)
		jeu.session.launch()
		jeu.actualiser(0.0)
		_verifier(carte.portee._guide < 0, "Fin du guidage en combat")
		_piste(carte, jeu.session.game.board, numero)
		jeu.free()
	_verifier(fonds.size() >= 6 and pistes.size() == 30 and accessoires.size() >= 13, "Toutes les illustrations du pack")
	print("Six biomes • 30 tracés • 120 placements de serre • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
