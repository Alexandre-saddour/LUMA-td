extends SceneTree
## Une planche partagée par les menus et le bandeau de combat.
## godot --headless --script res://atelier_luma/miniatures_boutique.gd -- <dossier HD>

const CASE := 192
const SORTIE := "res://assets/boutique/bleu_nuit/tours.webp"
const MODELES := {
	"T01": "luciole", "T02": "canon", "T03": "sniper", "T04": "comete",
	"T05": "railgun", "T06": "artillerie", "T07": "acide", "T08": "givre",
	"T10": "iem", "T11": "inhibitrice",
}

static func cellule(tour: Dictionary) -> Vector2i:
	return Vector2i(CityState.ALL_TOWERS.find(MODELES[tour.id]), SkinCollection.FAMILIES.keys().find(tour.famille))

static func generer(dossier: String, tours: Array) -> Error:
	var taille := Vector2i(MODELES.size(), SkinCollection.FAMILIES.size()) * CASE
	var planche := Image.create_empty(taille.x, taille.y, false, Image.FORMAT_RGBA8)
	for tour in tours:
		var image := Image.load_from_file(dossier.path_join(tour.png["512"].fichier))
		if not image or image.get_size() != Vector2i(512, 512):
			push_error("Vignette invalide pour " + tour.cle)
			return ERR_INVALID_DATA
		image.convert(Image.FORMAT_RGBA8)
		image.fix_alpha_edges()
		image.resize(CASE, CASE, Image.INTERPOLATE_LANCZOS)
		planche.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), cellule(tour) * CASE)
	return planche.save_webp(SORTIE)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Indiquer le dossier LUMA-Tours-HD après --")
		quit(1)
		return
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0].path_join("catalogue.json")))
	quit(generer(args[0], catalogue.tours))
