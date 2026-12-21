#!/bin/zsh
# Lancement autonome depuis le Finder, quel que soit le répertoire courant.
set -eu
cd "${0:A:h}"
godot_bin="/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$godot_bin" ]]; then
	godot_bin="$(command -v godot)" || {
		print -u2 "Godot 4.7 est introuvable. Ouvre atelier_luma/labo_attaques.tscn dans Godot et appuie sur F6."
		exit 1
	}
fi
if [[ ! -s .godot/global_script_class_cache.cfg || ! -s .godot/uid_cache.bin ]]; then
	(
		# Sur macOS, Godot 4.7 peut planter en important les deux polices en
		# parallèle. Limiter le pool au seul import, sans écraser de réglages.
		if [[ ! -e override.cfg && ! -L override.cfg ]]; then
			mkdir -p .godot
			config=$(mktemp .godot/labo_XXXXX)
			trap 'if [[ override.cfg -ef "$config" ]]; then unlink override.cfg; fi; unlink "$config"' EXIT
			printf '[threading]\nworker_pool/max_threads=1\n' > "$config"
			ln "$config" override.cfg
		fi
		"$godot_bin" --headless --single-threaded-scene --path . --import
	)
fi
exec "$godot_bin" --path . "$@" res://atelier_luma/labo_attaques.tscn
