class_name CampaignData
extends RefCounted
## Données communes aux parties. Les clés des niveaux restent stables quand
## les numéros changent. Les espèces sont dans l’ordre du bestiaire.

var level_ids: Dictionary[int, String] = {}
var species: Dictionary[String, Species] = {}
var islands: Array[Dictionary] = []
var luciole: TowerDefinition
