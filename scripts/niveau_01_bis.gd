@tool
extends "res://scripts/niveau.gd"
## Une partie autonome avec les règles et les six vagues du Jardin.
## La campagne et son profil restent disponibles via « Continuer ».

func _ready() -> void:
	if not Engine.is_editor_hint():
		level = level.duplicate()
		level.id = "niveau_1_bis"
		level.title = "La pluie des Perséides"
		if preferences:
			_stockage_accueil = _storage
			_storage = _stockage_accueil.profil_essai()
			if not session.wallet and not _storage.has_progress():
				_stockage_accueil.initialiser_essai(session, level.id)
	super._ready()


func recommencer() -> void:
	if not session.game and session.city.factory.is_empty():
		# L'essai commence en préparation. La ville reste fermée avant la victoire.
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
