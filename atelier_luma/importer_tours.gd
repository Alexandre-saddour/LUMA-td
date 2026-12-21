extends SceneTree
## Mise à jour hors jeu des 70 apparences. Les deux dossiers sources restent
## à l'extérieur de res://. Les références aux PNG existants gardent leur UID.

const Vignettes := preload("res://atelier_luma/miniatures_boutique.gd")
const THEME := preload("res://content/styles/orbital.tres")
const TIRS := ["E", "SE", "S", "SO", "O", "NO", "N", "NE"]
const SOUTIENS := ["FIXE", "S", "N"]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("Indiquer les dossiers des tours modulaires et HD après --")
		quit(1)
		return
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[1].path_join("catalogue.json")))
	var tours: Array = catalogue.tours
	var sources := {}
	for tour in tours:
		var dossier := args[0].path_join("LUMA_512/%s/%s" % [tour.famille, tour.id])
		var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dossier.path_join("rig.json")))
		if sources.has(tour.cle) or not _valide(tour, plan):
			push_error("Plan invalide pour " + tour.cle)
			quit(1)
			return
		sources[tour.cle] = plan
		plan.fichier = dossier.path_join(plan.atlas)
	if sources.size() != Vignettes.MODELES.size() * SkinCollection.FAMILIES.size():
		push_error("Catalogue incomplet")
		quit(1)
		return
	var resultat := Vignettes.generer(args[1], tours)
	for tour in tours:
		if resultat != OK:
			break
		resultat = _importer(tour, sources[tour.cle], args[1])
	if resultat != OK:
		push_error(error_string(resultat))
	else:
		print("%d tours importées. Relancer Godot avec --import." % tours.size())
	quit(resultat)

func _valide(tour: Dictionary, plan: Dictionary) -> bool:
	if plan.version != 3 or plan.family != tour.famille or plan.id != tour.id \
			or tour.cle != tour.famille + tour.id.trim_prefix("T") or tour.id not in Vignettes.MODELES \
			or tour.famille not in SkinCollection.FAMILIES or plan.visible_width <= 0 \
			or Vector2(plan.width, plan.height) != TowerSkin.CELL or _point(plan.anchor_px) != TowerSkin.FOOT:
		return false
	var vues := SOUTIENS if tour.id in ["T08", "T10", "T11"] else TIRS
	if plan.poses.size() != vues.size():
		return false
	for i in vues.size():
		var pose: Dictionary = plan.poses[i]
		if pose.dir != vues[i] or pose.index != i:
			return false
		for calque in pose.layers:
			if not plan.pieces.has(calque.id) or calque.name != calque.id.get_slice("_", 1):
				return false
	return true

func _point(valeurs: Array) -> Vector2:
	return Vector2(valeurs[0], valeurs[1])

func _importer(tour: Dictionary, plan: Dictionary, hd: String) -> Error:
	var style := THEME.tower_variant(Vignettes.MODELES[tour.id] + "_" + tour.famille)
	style.code = tour.cle
	style.profile_pixels = plan.visible_width
	style.origins.clear()
	style.kicks.clear()
	var dessin: Array = tour.png["1024"].dessin_px
	var region := Rect2(_point(dessin) / 1024, Vector2(dessin[2], dessin[3]) / 1024)
	style.portrait_region = region
	style.portrait_anchor = _point(tour.ancre_uv)
	var icone := AtlasTexture.new()
	icone.atlas = load(Vignettes.SORTIE)
	icone.region = Rect2((Vector2(Vignettes.cellule(tour)) + region.position) * Vignettes.CASE, region.size * Vignettes.CASE)
	icone.filter_clip = true
	style.icon = icone
	var atlas := style.rig_path().get_basename() + ".png"
	var resultat := DirAccess.copy_absolute(plan.fichier, atlas)
	if resultat != OK:
		return resultat
	for taille in ["1024", "2048"]:
		var cible := "res://assets/skins/tours_hd/%s/%s.png" % [taille, tour.cle]
		resultat = DirAccess.copy_absolute(hd.path_join(tour.png[taille].fichier), cible)
		if resultat != OK:
			return resultat
	var pieces := {}
	var texture: Texture2D = load(atlas)
	for id in plan.pieces:
		var partie: Dictionary = plan.pieces[id]
		var r: Array = partie.region
		var image := AtlasTexture.new()
		image.resource_name = id.get_slice("_", 1)
		image.resource_scene_unique_id = id
		image.atlas = texture
		image.region = Rect2(r[0], r[1], r[2], r[3])
		image.margin = Rect2(_point(partie.offset), TowerSkin.CELL - image.region.size)
		image.filter_clip = true
		pieces[id] = image
	var rig := TowerSkin.Rig.new()
	for vue in plan.poses:
		style.origins.append(_point(vue.origin_px))
		style.kicks.append(_point(vue.kick_px))
		rig.mirrors.append(int(vue.mirror_x))
		var ordre := []
		for calque in vue.layers:
			if calque.name != "emission" or style.effect != "frost":
				ordre.append(pieces[calque.id])
		rig.poses.append(ordre)
	resultat = ResourceSaver.save(rig, style.rig_path())
	if resultat != OK:
		return resultat
	return ResourceSaver.save(style)
