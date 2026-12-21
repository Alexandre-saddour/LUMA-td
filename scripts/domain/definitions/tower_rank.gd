class_name TowerRank
extends Resource
## Un rang complet. Le premier prix est celui de la construction.

const DOUBLE_SHOT := "double_shot"
const TEAMWORK := "teamwork"
const BLIZZARD := "blizzard"
const ICE_PRISON := "ice_prison"
const BLAZE := "blaze"
const FIRE_RING := "fire_ring"
const SKY_EYE := "sky_eye"
const HEADHUNTER := "headhunter"
const TRANSFER := "transfer"
const INVERSION := "inversion"
const MAGNET := "magnet"
const SHORT_CIRCUIT := "short_circuit"
const CRUSHER := "crusher"
const CARPET := "carpet"
const IMPALE := "impale"
const ROADBLOCK := "roadblock"
const WALL_BOUNCE := "wall_bounce"
const GUIDED_SHOT := "guided_shot"
const AUTO_COOLDOWNS := {ICE_PRISON: 3.0, MAGNET: 8.0, CARPET: 12.0}
const MAGNET_FLIGHT := .4
const MAGNET_HOLD := 1.0
const MAGNET_DELAY := MAGNET_FLIGHT + MAGNET_HOLD
const MAGNET_RADIUS := 200.0
const STUN_DURATION := 1.0
const WOUND_DURATION := 4.0
const CARPET_COUNT := 8
const CARPET_DELAY := .5
const CARPET_INTERVAL := .28
const BLOCK_DURATION := 0.75
const SHELL_COUNT := 3
const TEAMWORK_PERCENT := 50
const FREEZE_DURATION := 0.8
const BLAZE_TICKS := 4
const BLAZE_PERCENT := 28
const KILL_PERCENT := 3
const TRANSFER_PERCENT := 25
const TRANSFER_DURATION := 3.0
const SPECIALIZATION_NAMES := {
	DOUBLE_SHOT: "Tir double", TEAMWORK: "Travail d’équipe",
	BLIZZARD: "Ralentissement constant", ICE_PRISON: "Neutralisation individuelle",
	BLAZE: "Brasier", FIRE_RING: "Cercle de feu",
	SKY_EYE: "Œil du ciel", HEADHUNTER: "Tableau de chasse",
	TRANSFER: "Transfert", INVERSION: "Inversion",
	MAGNET: "Bombe magnétique", SHORT_CIRCUIT: "Court-circuit",
	CRUSHER: "Bombe écrasante", CARPET: "Tapis de bombes",
	IMPALE: "Empalement", ROADBLOCK: "Regroupement",
	WALL_BOUNCE: "Rebond mural", GUIDED_SHOT: "Tir guidé",
}

static func freeze_time_label() -> String:
	return str(FREEZE_DURATION).replace(".", ",") + " s"

static func block_time_label() -> String:
	return str(BLOCK_DURATION).replace(".", ",") + " s"

@export var cost: int = 75
@export var radius: float = 250.0
@export var period: float = 1.0
@export var damage: int = 10
@export_range(0.0, 1.0, 0.01) var slow: float = 0.0
@export var blast: float = 0.0
## Vide pour un rang ordinaire. Le prix du rang couvre l'une des deux options.
@export var specializations := PackedStringArray()

func is_valid() -> bool:
	if specializations:
		if specializations.size() != 2 or specializations[0] == specializations[1]:
			return false
		for choice in specializations:
			if choice not in SPECIALIZATION_NAMES:
				return false
	return cost > 0 and radius > 0 and period > 0 and damage >= 0 \
		and slow >= 0 and slow <= 1 and blast >= 0
