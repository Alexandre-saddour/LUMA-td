class_name MenuControls
extends RefCounted
## Clavier et commandes des panneaux du HUD. Les gestes restent au niveau.

signal action_requested(id: String)
signal feedback(cue: String)

var _session: GameSession
var _hud: GameHud

func _init(session: GameSession, hud: GameHud) -> void:
	_session = session
	_hud = hud

func handle_key(key: int, shift: bool, pressed: bool) -> bool:
	if _session.modal == "targeting":
		_target_key(key, shift, pressed)
		return true
	if _session.modal == "specialization":
		_specialization_key(key, shift, pressed)
		return true
	if _session.modal == "settings":
		var actions := _hud.layout.menu_buttons("settings").keys()
		actions.erase("close")
		actions.append("back")
		if _hud.hover.ends_with("_mute"):
			_hud.hover = _hud.hover.trim_suffix("_mute")
		if key in [KEY_LEFT, KEY_RIGHT] and _hud.hover == "frame_rate":
			_session.cycle_display_mode(-1 if key == KEY_LEFT else 1)
			feedback.emit("focus")
			return true
		if key in [KEY_LEFT, KEY_RIGHT] and _hud.hover in HudLayout.SETTINGS_SLIDERS:
			var delta := GameSession.VOLUME_STEP * (2.0 if shift else 1.0)
			if key == KEY_LEFT:
				delta = -delta
			if _hud.hover == "sound":
				_session.step_sound_volume(delta)
				if _session.sound:
					feedback.emit("focus")
			else:
				_session.step_music_volume(delta)
			return true
		if key in [KEY_UP, KEY_DOWN, KEY_TAB]:
			var step := -1 if key == KEY_UP or (key == KEY_TAB and shift) else 1
			var index := actions.find(_hud.hover)
			_hud.hover = actions[posmod(index + step, actions.size()) if index >= 0 else 0]
			return true
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			action_requested.emit(_hud.hover if _hud.hover in actions else "back")
			return true
	if _session.modal in ["pause", "admin"]:
		var actions := _hud.layout.menu_buttons(_session.modal).keys()
		actions.erase("close")
		actions.append("back")
		if key in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_TAB]:
			var step := -1 if key in [KEY_LEFT, KEY_UP] or (key == KEY_TAB and shift) else 1
			var index := actions.find(_hud.hover)
			_hud.hover = actions[posmod(index + step, actions.size()) if index >= 0 else 0]
			return true
		if key in [KEY_ENTER, KEY_KP_ENTER] or (key == KEY_SPACE and _session.modal != "pause"):
			var default_action := "resume" if _session.modal == "pause" else "back"
			action_requested.emit(_hud.hover if _hud.hover in actions else default_action)
			return true
	if _session.modal == "pilots":
		var pilots := SkinCollection.PILOTS.keys()
		var before := _hud.layout.pilot_choice
		match key:
			KEY_ESCAPE, KEY_P: action_requested.emit("back")
			KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_TAB:
				var index := pilots.find(_hud.hover)
				if index < 0:
					index = pilots.find(_hud.layout.pilot_choice)
				var step := HudLayout.PILOT_COLUMNS if key in [KEY_UP, KEY_DOWN] else 1
				if key in [KEY_LEFT, KEY_UP] or (key == KEY_TAB and shift):
					step = -step
				_hud.hover = pilots[posmod(index + step, pilots.size())]
				_hud.layout.pilot_choice = _hud.hover
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				action_requested.emit("apply_pilot")
			_ when key >= KEY_1 and key < KEY_1 + pilots.size():
				_hud.layout.pilot_choice = pilots[key - KEY_1]
			_ when key >= KEY_KP_1 and key < KEY_KP_1 + pilots.size():
				_hud.layout.pilot_choice = pilots[key - KEY_KP_1]
		if before != _hud.layout.pilot_choice:
			feedback.emit("focus")
		return true
	return false

func _target_key(key: int, shift: bool, pressed: bool) -> void:
	if key in [KEY_ESCAPE, KEY_T]:
		action_requested.emit("back")
		return
	if pressed:
		return
	var modes := TowerState.PRIORITIES
	var fixed := _session.selected.strategic_priority_fixed
	var actions := modes + (["target_all"] if fixed else ["target_strategic", "target_all"])
	var index := actions.find(_hud.hover)
	var active := modes.find(_session.selected.priority)
	if index < 0:
		index = active
	match key:
		KEY_LEFT, KEY_RIGHT, KEY_TAB:
			var step := -1 if key == KEY_LEFT or (key == KEY_TAB and shift) else 1
			_hud.hover = actions[posmod(index + step, actions.size())]
		KEY_UP, KEY_DOWN:
			if _hud.hover == "target_strategic":
				_hud.hover = modes[2 + active % 2] if key == KEY_UP else "target_all"
			elif _hud.hover == "target_all":
				if key == KEY_DOWN:
					_hud.hover = modes[active % 2]
				else:
					_hud.hover = modes[2 + active % 2] if fixed else "target_strategic"
			elif key == KEY_DOWN:
				_hud.hover = modes[index + 2] if index < 2 else actions[modes.size()]
			else:
				_hud.hover = modes[index - 2] if index >= 2 else "target_all"
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _hud.hover == "back":
				action_requested.emit("back")
			elif _hud.hover in modes:
				action_requested.emit(_hud.hover)
				if shift:
					action_requested.emit("target_all")
			elif shift or _hud.hover == "target_all":
				action_requested.emit("target_all")
			else:
				action_requested.emit("target_strategic" if _hud.hover == "target_strategic" else "back")
		KEY_5, KEY_KP_5:
			if not fixed:
				action_requested.emit("target_strategic")
				_hud.hover = ""
		_ when (key >= KEY_1 and key <= KEY_4) or (key >= KEY_KP_1 and key <= KEY_KP_4):
			action_requested.emit(modes[key - (KEY_KP_1 if key >= KEY_KP_1 else KEY_1)])
			_hud.hover = ""

func _specialization_key(key: int, shift: bool, pressed: bool) -> void:
	if key == KEY_ESCAPE:
		action_requested.emit("back")
		return
	if pressed:
		return
	var actions := HudLayout.SPECIALIZATION_ACTIONS
	match key:
		KEY_LEFT, KEY_A, KEY_1, KEY_KP_1: _hud.hover = actions[0]
		KEY_RIGHT, KEY_B, KEY_2, KEY_KP_2: _hud.hover = actions[1]
		KEY_TAB:
			var items := actions + ["back"]
			var index := items.find(_hud.hover)
			_hud.hover = items[posmod((maxi(index, 0) - 1) if shift else index + 1, items.size())]
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _session.selected.specialization or _hud.hover == "back":
				action_requested.emit("back")
			elif _hud.hover in actions:
				action_requested.emit(_hud.hover)

func activate(id: String) -> bool:
	var enabled: bool
	match id:
		"mute":
			_session.toggle_audio()
			enabled = _session.audio_enabled
		"sound", "sound_mute":
			if _session.modal == "settings" or id == "sound_mute":
				_session.toggle_sound()
				enabled = _session.sound
			else:
				_session.toggle_audio()
				enabled = _session.audio_enabled
		"music", "music_mute":
			_session.toggle_music()
			enabled = _session.music
		"background":
			_session.toggle_run_in_background()
			enabled = _session.run_in_background
		"mute_background":
			_session.toggle_mute_in_background()
			enabled = _session.mute_in_background
		"frame_rate" when _session.modal == "settings":
			_session.cycle_display_mode()
			feedback.emit("focus")
			return true
		"free_purchases":
			_session.toggle_admin()
			enabled = _session.wallet.admin
		"skip_story":
			_session.toggle_skip_story()
			enabled = _session.skip_story
		"auto_victory":
			_session.toggle_auto_victory()
			enabled = _session.auto_victory
		"unlock_all":
			_session.unlock_all_purchases()
			return true
		_ when id in HudLayout.SPECIALIZATION_ACTIONS:
			_session.specialize(HudLayout.SPECIALIZATION_ACTIONS.find(id))
			return true
		_ when id in TowerState.PRIORITIES and _session.modal == "targeting":
			_session.select_priority(id)
			return true
		"target_strategic":
			_session.toggle_strategic()
			return true
		"target_all":
			_session.apply_priority_to_model()
			return true
		_ when id in SkinCollection.PILOTS and _session.modal == "pilots":
			_hud.layout.pilot_choice = id
			feedback.emit("focus")
			return true
		"apply_pilot":
			_session.select_pilot(_hud.layout.pilot_choice)
			return true
		"skins":
			if _session.modal != "city":
				return true
			if not _session.can_open_skin_shop:
				if _session.shows_skin_shortcut:
					feedback.emit("city_travel")
					_hud.city.reperer_boutique()
				return true
			_session.menu(id)
			return true
		_: return false
	feedback.emit("toggle_on" if enabled else "toggle_off")
	return true
