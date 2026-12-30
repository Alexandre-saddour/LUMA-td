extends RefCounted
## Steam Auto-Cloud synchronise uniquement <SteamID64>/citadelle.cfg, avant le
## lancement et après la fermeture. Le client gère ses conflits et le mode hors
## ligne. Même avec le Cloud désactivé, le joueur conserve le même fichier.

static func select_account(steam_id: int, base := "user://") -> void:
	Preferences.select_account(str(steam_id) if steam_id > 0 else "", base)
