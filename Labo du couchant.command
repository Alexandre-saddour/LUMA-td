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
   ! compgen_lanternes=$(find .godot/imported -name 'lanternes.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_lanternes" ]] || \
   ! compgen_roue=$(find .godot/imported -name 'roue.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_roue" ]] || \
   ! compgen_eventails=$(find .godot/imported -name 'eventails.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_eventails" ]] || \
   ! compgen_fenetre=$(find .godot/imported -name 'fenetre.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_fenetre" ]] || \
   ! compgen_brume=$(find .godot/imported -name 'brume.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_brume" ]] || \
   ! compgen_carillons=$(find .godot/imported -name 'carillons.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_carillons" ]] || \
   ! compgen_menthe=$(find .godot/imported -name 'menthe.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_menthe" ]] || \
   ! compgen_torii=$(find .godot/imported -name 'torii.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_torii" ]] || \
   ! compgen_grue=$(find .godot/imported -name 'grue.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_grue" ]] || \
   ! compgen_lampion=$(find .godot/imported -name 'lampion.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_lampion" ]]; then
	"$godot_bin" --headless --single-threaded-scene --path . --import
fi
exec "$godot_bin" --path . "$@" res://atelier_luma/labo_couchant/labo.tscn
