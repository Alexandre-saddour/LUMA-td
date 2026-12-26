extends Resource
## Images produites par atelier_luma/vignettes.gd à partir des imports du jeu.

const PORTRAITS: Dictionary[String, String] = {
	"pilote": "res://assets/boutique/pilotes/guide_classique.webp",
	"pilote_lunaire": "res://assets/boutique/pilotes/guide_lunaire.webp",
	"pilote_amanite": "res://assets/boutique/pilotes/guide_amanite.webp",
	"pilote_emerveillement": "res://assets/boutique/pilotes/guide_emerveillement.webp",
	"pilote_printemps_eternel": "res://assets/boutique/pilotes/guide_printemps_eternel.webp",
	"pilote_zelie": "res://assets/boutique/pilotes/zelie_classique.webp",
	"pilote_zelie_lunaire": "res://assets/boutique/pilotes/zelie_lunaire.webp",
	"pilote_zelie_amanite": "res://assets/boutique/pilotes/zelie_amanite.webp",
	"pilote_zelie_emerveillement": "res://assets/boutique/pilotes/zelie_emerveillement.webp",
	"pilote_zelie_printemps_eternel": "res://assets/boutique/pilotes/zelie_printemps_eternel.webp",
	"pilote_tao": "res://assets/boutique/pilotes/tao_classique.webp",
	"pilote_tao_lunaire": "res://assets/boutique/pilotes/tao_lunaire.webp",
	"pilote_tao_amanite": "res://assets/boutique/pilotes/tao_amanite.webp",
	"pilote_tao_emerveillement": "res://assets/boutique/pilotes/tao_emerveillement.webp",
	"pilote_tao_printemps_eternel": "res://assets/boutique/pilotes/tao_printemps_eternel.webp",
	"pilote_alba": "res://assets/boutique/pilotes/alba_classique.webp",
	"pilote_alba_lunaire": "res://assets/boutique/pilotes/alba_lunaire.webp",
	"pilote_alba_amanite": "res://assets/boutique/pilotes/alba_amanite.webp",
	"pilote_alba_emerveillement": "res://assets/boutique/pilotes/alba_emerveillement.webp",
	"pilote_alba_printemps_eternel": "res://assets/boutique/pilotes/alba_printemps_eternel.webp",
	"pilote_nils": "res://assets/boutique/pilotes/nils_classique.webp",
	"pilote_nils_lunaire": "res://assets/boutique/pilotes/nils_lunaire.webp",
	"pilote_nils_amanite": "res://assets/boutique/pilotes/nils_amanite.webp",
	"pilote_nils_emerveillement": "res://assets/boutique/pilotes/nils_emerveillement.webp",
	"pilote_nils_printemps_eternel": "res://assets/boutique/pilotes/nils_printemps_eternel.webp",
	"pilote_mei": "res://assets/boutique/pilotes/mei_classique.webp",
	"pilote_mei_lunaire": "res://assets/boutique/pilotes/mei_lunaire.webp",
	"pilote_mei_amanite": "res://assets/boutique/pilotes/mei_amanite.webp",
	"pilote_mei_emerveillement": "res://assets/boutique/pilotes/mei_emerveillement.webp",
	"pilote_mei_printemps_eternel": "res://assets/boutique/pilotes/mei_printemps_eternel.webp",
}

@export var pilots: Dictionary[String, Texture2D]
@export var locked: Dictionary[String, Texture2D]
@export var planet: Texture2D
