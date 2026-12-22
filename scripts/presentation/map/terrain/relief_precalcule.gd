@tool
extends Resource
## Un seul dessin transparent dans le repère du décor, sans la piste ni les tours.
const Empreinte := preload("empreinte.gd")
@export var image: Texture2D
@export var cadre: Rect2
@export var remplace_details := false
## L'ouverture du sol laisse passer l'illustration et lui porte une ombre.
@export var piste_encaissee := false
@export_storage var signature := 0


static func mesurer(chemin: Path2D) -> int:
	var routes := Empreinte.signature(
		chemin.courbes(), chemin.largeur / absf(chemin.scale.x), chemin.projection_y
	)
	var socles := chemin.get_node("../Socles") as Node2D
	var decor := chemin.get_node("../Decor") as Node2D
	# Le zoom et le déplacement de la caméra se font au-dessus de ces nœuds.
	var etat := "%d|%s|%s|%s" % [routes, chemin.transform, decor.transform, socles.transform]
	for support in socles.get_children():
		etat += "|%s/%.4f/%.4f" % [support.id, support.position.x, support.position.y]
	return etat.hash()


func valable(chemin: Path2D) -> bool:
	return image != null and cadre.has_area() and signature == mesurer(chemin)
