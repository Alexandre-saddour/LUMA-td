extends SceneTree
## Lit les points ET les poignées de la scène, dans le repère du décor.
## Aucune vague lancée ni donnée de campagne écrite.
const FICHIER := "res://build/labo-29/plan.json"


static func _xy(p: Vector2) -> Array:
	return [snappedf(p.x, .0001), snappedf(p.y, .0001)]


static func plan(carte: MapView) -> Dictionary:
	var decor := carte.get_node("Decor") as Node2D
	var chemin := carte.get_node("Chemin")
	var repere: Transform2D = decor.transform.affine_inverse() * chemin.transform
	var plateau := carte.layout()
	var resultat := {"voies": [], "socles": {}, "diametre": chemin.largeur / absf(chemin.scale.x),
		"projection": chemin.projection_y}
	var traces: Array[Curve2D] = chemin.courbes()
	for i in traces.size():
		var courbe := traces[i]
		var points := []
		for j in courbe.point_count:
			var p := courbe.get_point_position(j)
			points.append([_xy(repere * p), _xy(repere * (p + courbe.get_point_in(j))),
					_xy(repere * (p + courbe.get_point_out(j)))])
		resultat.voies.append({"id": chemin.identifiant if i == 0 else chemin.voies[i - 1].identifiant,
			"ouverture": plateau.routes[i].opens_at, "points": points})
	var socles := carte.get_node("Socles") as Node2D
	for s: BuildSlot in socles.get_children():
		resultat.socles[s.id] = _xy(decor.transform.affine_inverse() * (socles.transform * s.position))
	return resultat


func _initialize() -> void:
	var carte := preload("res://scenes/sceau.tscn").instantiate() as MapView
	preload("parcours.gd").appliquer(carte)
	var data := plan(carte)
	carte.free()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FICHIER.get_base_dir()))
	var fichier := FileAccess.open(FICHIER, FileAccess.WRITE)
	if not fichier:
		push_error("Écriture du plan impossible")
		quit(1)
		return
	fichier.store_string(JSON.stringify(data))
	fichier.close()
	print("Sceau • %d voies, %d socles" % [data.voies.size(), data.socles.size()])
	quit()
