@tool
extends "res://scripts/niveau.gd"
## Une partie autonome avec les vagues du niveau correspondant.
## La campagne et son profil restent disponibles via « Continuer ».

@export var titre_essai: String
@export_multiline var conseil_essai: String
## Les essais commencent sans les économies et les modules de la campagne.
## Zéro conserve la puissance du niveau d'origine.
@export var puissance_finale_essai := 0.0

func _ready() -> void:
	if not Engine.is_editor_hint():
		level = level.duplicate()
		level.id = "niveau_%d_bis" % level.number
		level.title = titre_essai
		if puissance_finale_essai > 0.0:
			level.final_power = puissance_finale_essai
		if not conseil_essai.is_empty():
			level.defeat_hint = conseil_essai
		if preferences:
			_stockage_accueil = _storage
			_storage = _stockage_accueil.profil_essai(level.number)
			if not session.wallet and not _storage.has_progress():
				_stockage_accueil.initialiser_essai(session, level.id)
		if level.number > 1:
			# Un accès direct aux essais ne suppose pas le prologue terminé.
			var victoire: bool = preferences and (_stockage_accueil.records().get("niveau_1", 0) > 0
				or _stockage_accueil.profil_essai().records().get("niveau_1_bis", 0) > 0)
			if not victoire:
				session.started.connect(func(): session.profile.prologue = "defend")
	super._ready()


func recommencer() -> void:
	if not session.game and session.city.factory.is_empty():
		# Tous les modèles sont disponibles dès la préparation.
		session.profile.prologue = "defend"
		session.prepare_profile(level.id)
		session.wallet.balance = level.start_gold
		var modeles := {}
		for tour in level.towers:
			modeles[tour.id] = {}
		session.city.restore(PackedStringArray(["technologie", "usine"]), null, modeles,
			PackedStringArray(Research.TECH.keys()))
	super.recommencer()


func _input(event: InputEvent) -> void:
	if _overlay_active:
		return
	if event is InputEventKey and event.keycode == KEY_I and event.pressed and not event.echo \
			and not event.is_command_or_control_pressed() and session.modal.is_empty() \
			and not _prologue.dialogue_visible:
		session.cancel()
		controls.reset()
		$Interface.visible = not $Interface.visible
		return
	if not $Interface.visible:
		# Aucun achat à l'aveugle. Un clic ou une touche rend les commandes.
		if event.is_pressed():
			$Interface.show()
		return
	super._input(event)


func actualiser(dt: float) -> void:
	super.actualiser(dt)
	if not $Interface.visible and (not session.modal.is_empty() or _prologue.dialogue_visible):
		$Interface.show()
