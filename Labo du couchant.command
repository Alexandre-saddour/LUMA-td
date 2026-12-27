#!/bin/zsh
# Lancer directement la visionneuse du labo depuis le Finder.
set -eu
cd "${0:A:h}"
godot_bin="/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$godot_bin" ]]; then
	godot_bin="$(command -v godot)" || {
		print -u2 "Godot 4.7 est introuvable. Ouvre atelier_luma/labo_couchant/labo.tscn dans Godot et appuie sur F6."
		exit 1
	}
fi
if [[ ! -s .godot/global_script_class_cache.cfg || ! -s .godot/uid_cache.bin ]] || \
   ! compgen_ref=$(find .godot/imported -name 'ciel_couchant.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_ref" ]] || \
   ! compgen_bambous=$(find .godot/imported -name 'bambous.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_bambous" ]] || \
   ! compgen_lanternes=$(find .godot/imported -name 'lanternes.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_lanternes" ]]; then
	"$godot_bin" --headless --single-threaded-scene --path . --import
fi
exec "$godot_bin" --path . "$@" res://atelier_luma/labo_couchant/labo.tscn
