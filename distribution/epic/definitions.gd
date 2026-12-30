extends RefCounted
## Noms partagés par le client et l’archive d’import du Developer Portal.
## Chaque statistique reçoit le MAX des totaux successifs d'un seul joueur.

const STATS := {
	"kills": "enemiesDefeated",
	"boss_kills": "bossesDefeated",
	"waves": "wavesDefended",
	"towers": "towersBuilt",
	"gold_earned": "goldEarned",
	"max_gold": "maxGold",
	"wins": "gamesWon",
	"losses": "gamesLost",
	"perfect_maps": "perfectMaps",
}

static func achievement_id(id: String) -> String:
	return id.to_camel_case()
