@tool
class_name GameSkin
extends Resource
## Les identifiants relient ce thème aux ressources de jeu, sans dépendance inverse.

const PILOT_KIT := preload("res://assets/pilotes/portrait.gd")

@export var towers: Dictionary[String, TowerSkin]
@export var outfits: Dictionary[String, Texture2D]
@export var creatures: Dictionary[String, CreatureSkin]
@export var tower_scene: PackedScene
@export var creature_scene: PackedScene
@export var images: Dictionary[String, Texture2D]
@export var font: Font
@export var white := Color("#fff6dd")
@export var mint := Color("#95ffe0")
@export var light := Color("#e9dcff")
@export var plum := Color("#36205f")
@export var palette: Dictionary[String, PackedColorArray]

@export_group("Chemin et socles")
@export var path_shadow := Color("492c8945"):
	set(value):
		path_shadow = value
		emit_changed()
@export var path_outline := Color("ab7bdd"):
	set(value):
		path_outline = value
		emit_changed()
@export var path_border := Color("efcdfc"):
	set(value):
		path_border = value
		emit_changed()
@export var path_ends := Color("e5c1f7"):
	set(value):
		path_ends = value
		emit_changed()
@export var path_middle := Color("cbaef2"):
	set(value):
		path_middle = value
		emit_changed()
@export var path_highlight := Color("fff7fe1a"):
	set(value):
		path_highlight = value
		emit_changed()
@export var path_dashes := Color("fff4ff4b"):
	set(value):
		path_dashes = value
		emit_changed()
@export var path_grain_light := Color("fff5ff40"):
	set(value):
		path_grain_light = value
		emit_changed()
@export var path_grain_dark := Color("9965c323"):
	set(value):
		path_grain_dark = value
		emit_changed()
@export var slot_hover := Color("92ffde"):
	set(value):
		slot_hover = value
		emit_changed()
@export var slot_selected := Color("fff59b"):
	set(value):
		slot_selected = value
		emit_changed()

func pilot_texture(id: String) -> Texture2D:
	if outfits.has(id):
		return outfits[id]
	var base := SkinCollection.pilot_id(id)
	var pilot := PILOT_KIT.PERSONNAGES.find(base.trim_prefix("pilote_"))
	var look := id.trim_prefix(base).trim_prefix("_")
	var outfit := PILOT_KIT.TENUES.find(look if look else "classique")
	if pilot < 0 or outfit < 0:
		return images.pilote
	return PILOT_KIT.PORTRAITS[pilot][outfit]

func _variant_path(id: String) -> String:
	if SkinCollection.is_classic(id):
		return "res://content/styles/%s.tres" % id.get_slice("_", 0)
	return "res://content/styles/tours_modulaires/%s.tres" % id

## Sélectionner une variante ne charge ni sa planche de combat ni son portrait HD.
func tower_variant(id: String) -> TowerSkin:
	if id.get_slice("_", 0) in SkinCollection.TOWER_PRICES and (id in SkinCollection.PRICES or SkinCollection.is_classic(id)):
		return load(_variant_path(id)) as TowerSkin
	return null

func broken_texture(id: String) -> Texture2D:
	var style: TowerSkin = towers.get(id)
	if style and style.broken:
		return style.broken
	var classic := tower_variant(id + "_" + SkinCollection.DEFAULT_FAMILY)
	return classic.broken if classic else null

func common_error() -> String:
	if not tower_scene or not creature_scene or not font:
		return "Scène d’acteur ou police manquante dans le thème."
	for key in ["ombre", "socle_plus", "impact", "flocon", "etoile", "poussiere",
			"coeur", "projectile", "pilote", "embleme"]:
		if not images.get(key):
			return "Image manquante dans le thème (%s)." % key
	for key in ["dark", "card", "selected", "dim", "mint", "red"]:
		if not palette.has(key) or palette[key].size() != 4:
			return "Palette de bouton incomplète (%s)." % key
	return ""

func validation_error(level: LevelDefinition) -> String:
	var error := common_error()
	if not error.is_empty():
		return error
	for tower in level.towers:
		if "," in tower.id or tower.id == "libre":
			return "Identifiant de tour incompatible avec le menu des socles (%s)." % tower.id
		if not towers.get(tower.id) or not towers[tower.id].is_valid():
			return "Apparence de tour manquante ou incomplète (%s)." % tower.id
		if tower.id in SkinCollection.TOWER_PRICES:
			for family in SkinCollection.FAMILIES:
				var id := tower.id + "_" + family
				if not ResourceLoader.exists(_variant_path(id)):
					return "Skin de tour manquant (%s)." % id
	for wave in level.waves:
		for group in wave.groups:
			var id := group.species.id
			if not creatures.get(id) or not creatures[id].right:
				return "Apparence de créature manquante (%s)." % id
	return ""
