class_name GameWindow
extends RefCounted
## La fenêtre principale reste la même entre l'accueil, le chargement et les cartes.

static func is_fullscreen(window: Window) -> bool:
	return window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]

static func set_fullscreen(window: Window, enabled: bool) -> void:
	if enabled == is_fullscreen(window):
		return
	if enabled:
		window.set_meta(&"luma_windowed_mode", window.mode)
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = window.get_meta(&"luma_windowed_mode", Window.MODE_MAXIMIZED)
