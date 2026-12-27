#!/bin/zsh
# Lancer directement la visionneuse du labo depuis le Finder.
set -eu
cd "${0:A:h}"
godot_bin="/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$godot_bin" ]]; then
	godot_bin="$(command -v godot)" || {
		print -u2 "Godot 4.7 est introuvable. Ouvre atelier_luma/labo_citadelle/labo.tscn dans Godot et appuie sur F6."
		exit 1
	}
fi
if [[ ! -s .godot/global_script_class_cache.cfg || ! -s .godot/uid_cache.bin ]] || \
   ! compgen_ref=$(find .godot/imported -name 'reference.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_ref" ]] || \
   ! compgen_porte=$(find .godot/imported -name 'porte.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_porte" ]] || \
   ! compgen_lave=$(find .godot/imported -name 'deversoirs.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_lave" ]] || \
   ! compgen_port=$(find .godot/imported -name 'port.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_port" ]] || \
   ! compgen_dirigeable=$(find .godot/imported -name 'dirigeable.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_dirigeable" ]] || \
   ! compgen_chaine=$(find .godot/imported -name 'chaines.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_chaine" ]] || \
   ! compgen_gouffre=$(find .godot/imported -name 'gouffre.png-*.ctex' -print -quit 2>/dev/null) || [[ -z "$compgen_gouffre" ]]; then
	"$godot_bin" --headless --single-threaded-scene --path . --import
fi
exec "$godot_bin" --path . "$@" res://atelier_luma/labo_citadelle/labo.tscn
