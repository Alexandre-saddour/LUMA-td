extends RefCounted
## Un achat possède un seul chantier. Le choix du spectacle est indépendant de
## l'ordre d'achat, de l'apparence équipée et du générateur aléatoire du jeu.
const DECOUPE := preload("res://ville/archipel/pieces_reconstruction.gd")
const DESSIN := preload("res://ville/archipel/chantier/dessin.gd")
const PLAN := preload("res://ville/archipel/chantier/plan.gd")
const ETOILE := preload("res://ville/archipel/chantier/etoile.gd")
const LIVRAISON := preload("res://ville/archipel/chantier/livraison.gd")
const MECANOS := preload("res://ville/archipel/chantier/mecanos.gd")
const BATISSEURS := preload("res://ville/archipel/chantier/batisseurs.gd")
const PHARE := preload("res://ville/archipel/chantier/phare.gd")
const AssemblyMotion := DESSIN.AssemblyMotion
const DUREE_POSE := DESSIN.DUREE_POSE
const FIN := 1.68
const RETOUR := 1.35

# Chaque piste est calée sur le temps du dessin, à partir de la première image.
const SONS := {
	PHARE: preload("res://assets/audio/chantier/phare.wav"),
	PLAN: preload("res://assets/audio/chantier/plan.wav"),
	ETOILE: preload("res://assets/audio/chantier/etoile.wav"),
	LIVRAISON: preload("res://assets/audio/chantier/livraison.wav"),
	MECANOS: preload("res://assets/audio/chantier/mecanos.wav"),
	BATISSEURS: preload("res://assets/audio/chantier/batisseurs.wav"),
}

const SPECTACLES := {
	"port-1": PHARE, "port-2": BATISSEURS, "port-3": PLAN, "port-4": LIVRAISON,
	"port-5": ETOILE, "port-6": BATISSEURS, "port-7": LIVRAISON, "port-8": MECANOS,
	"port-9": LIVRAISON, "port-10": MECANOS, "port-11": PLAN, "port-12": ETOILE,
	"port-13": PLAN, "port-14": PLAN, "port-15": ETOILE, "port-16": BATISSEURS,
	"port-17": PLAN, "port-18": BATISSEURS, "port-19": ETOILE, "port-20": MECANOS,
	"ecume-1": PLAN, "ecume-2": LIVRAISON, "ecume-3": ETOILE,
	"ecume-4": BATISSEURS, "ecume-5": LIVRAISON, "ecume-6": MECANOS,
	"alizes-1": MECANOS, "alizes-2": BATISSEURS, "alizes-3": PLAN,
	"alizes-4": LIVRAISON, "alizes-5": BATISSEURS, "alizes-6": LIVRAISON,
	"petales-1": ETOILE, "petales-2": BATISSEURS, "petales-3": LIVRAISON,
	"petales-4": MECANOS, "petales-5": BATISSEURS, "petales-6": ETOILE,
	"veille-1": PLAN, "veille-2": LIVRAISON, "veille-3": ETOILE,
	"veille-4": MECANOS, "veille-5": ETOILE, "veille-6": PLAN,
}

var id: String
var cle: String
var ruine: String
var temps: float
var pieces: Array[DECOUPE.Piece] = []
var tache := -1
var pret := false
var spectacle: DESSIN
var son: AudioStreamWAV
var premier_plan: Node2D
var _scene: Node2D
var _fond: ShaderMaterial
var _toile: Node2D
var _avant: Node2D

func _init(site: Dictionary, dessin: String, prologue: bool) -> void:
	id = site.id
	cle = dessin
	ruine = site.ruine
	temps = -0.06 if prologue else -0.23
	var style: GDScript = SPECTACLES.get(id, PLAN)
	spectacle = style.new()
	son = SONS[style]
	spectacle.id = id
	spectacle.cle = cle

func charger() -> void:
	tache = WorkerThreadPool.add_task(_preparer, false, "Assemblage de " + id)

func _preparer() -> void:
	pieces = DECOUPE.preparer(id, cle)
	if not pieces.is_empty():
		spectacle.pieces = pieces
		spectacle.limites = pieces.front().cadre
		for p in pieces:
			spectacle.limites = spectacle.limites.merge(p.cadre)
		spectacle.preparer()

func terminer_chargement(utiliser: bool) -> void:
	WorkerThreadPool.wait_for_task_completion(tache)
	tache = -1
	if utiliser:
		for piece in pieces:
			piece.texture = ImageTexture.create_from_image(piece.image)
			piece.image = null
		pret = true

# Le shader ne traite que les pièces. Les acteurs et les traînées peuvent
# déborder de ce petit tampon transparent, sans copie de l'écran entier.
func installer(carte: Node2D, cadre: Rect2, planete: Texture2D) -> void:
	if pieces.is_empty():
		return
	_fond = carte.material
	_scene = Node2D.new()
	_scene.name = "Reconstruction"
	_scene.position = cadre.position
	_scene.scale = Vector2.ONE * cadre.size.x / 200.0
	_scene.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tampon := SubViewport.new()
	tampon.size = Vector2i(960, 960)
	tampon.transparent_bg = true
	tampon.disable_3d = true
	tampon.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_scene.add_child(tampon)
	_toile = Node2D.new()
	_toile.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tampon.add_child(_toile)
	var batiment := Sprite2D.new()
	batiment.texture = tampon.get_texture()
	batiment.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	batiment.position = Vector2(100, 100)
	batiment.scale = Vector2.ONE / 3.0
	spectacle.installer(planete)
	batiment.material = spectacle.filtre
	_scene.add_child(batiment)
	# Les habitants, les étals et les balustrades placés devant le bâtiment
	# conservent leur profondeur pendant la reconstruction.
	premier_plan = Node2D.new()
	premier_plan.transform = _scene.transform.affine_inverse()
	premier_plan.material = _fond
	_scene.add_child(premier_plan)
	_avant = Node2D.new()
	_scene.add_child(_avant)
	_scene.draw.connect(spectacle.tracer.bind(_scene, spectacle.derriere))
	_toile.draw.connect(spectacle.tracer.bind(_toile, spectacle.assembler, true))
	_avant.draw.connect(spectacle.tracer.bind(_avant, spectacle.devant))
	carte.add_child(_scene)
	_fond.set_shader_parameter("ambiance", Vector3(spectacle.ambiance.r, spectacle.ambiance.g, spectacle.ambiance.b))

func avancer(delta: float) -> void:
	temps += delta
	if not pret:
		temps = minf(temps, 0.0)
	if _scene:
		# La nuit du prologue teinte la carte. La lanterne émet sa propre lumière.
		if id == CityState.LIGHTHOUSE:
			var carte := _scene.get_parent() as CanvasItem
			var nuit := carte.modulate
			_scene.modulate = Color(1.0 / nuit.r, 1.0 / nuit.g, 1.0 / nuit.b)
			premier_plan.modulate = nuit
		_scene.visible = temps > 0
		spectacle.temps = temps
		_fond.set_shader_parameter("poids", spectacle.assombrissement())
		if _scene.visible:
			spectacle.actualiser()
			_scene.queue_redraw()
			_toile.queue_redraw()
			premier_plan.queue_redraw()
			_avant.queue_redraw()

func fermer() -> void:
	if _fond:
		_fond.set_shader_parameter("poids", 0.0)
		_fond = null
	if is_instance_valid(_scene):
		_scene.hide()
		_scene.queue_free()
		_scene = null
