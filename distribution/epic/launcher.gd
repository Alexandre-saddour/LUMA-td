extends RefCounted
## L'identifiant du lanceur détermine le dossier Cloud dès l'ouverture,
## même hors ligne. Seule la connexion EOS authentifie les envois.

static func arguments(args: PackedStringArray) -> Dictionary:
	var values := {}
	for arg in args:
		var pair := arg.split("=", true, 1)
		if pair.size() != 2:
			continue
		var key := pair[0].to_lower()
		if key in ["-epicuserid", "-auth_type", "-auth_password"]:
			if values.has(key):
				return {}
			values[key] = pair[1].trim_prefix('"').trim_suffix('"')
	var id := str(values.get("-epicuserid", "")).to_lower()
	if id.length() != 32 or id == "0".repeat(32):
		return {}
	for c in id:
		if c not in "0123456789abcdef":
			return {}
	var exchange := str(values.get("-auth_type", "")).to_lower() == "exchangecode"
	return {"id": id, "code": values.get("-auth_password", "") if exchange else ""}

static func configuration() -> Dictionary:
	const PATH := "res://addons/epic-online-services-godot/luma-client.json"
	if not FileAccess.file_exists(PATH):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return data if data is Dictionary else {}
