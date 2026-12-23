#!/bin/sh
# atelier_luma/terrains/recompiler.sh [essai] [nom_de_scene]
set -eu
cd "$(dirname "$0")/../.."
essai=""
if [ "${1:-}" = "essai" ]; then
  essai=oui
  shift
fi
if [ "$#" -gt 1 ]; then
  echo "Utilisation : $0 [essai] [nom_de_scene]" >&2
  exit 2
fi
mkdir -p build
if [ ! -f .godot/global_script_class_cache.cfg ]; then
  godot --headless --path . --import
fi
if [ "${1:-}" = crateres ]; then
  node atelier_luma/terrains/crateres/calculer.cjs ${essai:+essai}
else
  godot --path . --rendering-method gl_compatibility --audio-driver Dummy --minimized \
    --resolution 320x180 --script res://atelier_luma/terrains/precalculer.gd -- "${1:-remparts}" ${essai:+essai}
fi
if [ -z "$essai" ]; then
  godot --headless --path . --import
  godot --headless --path . --script res://tests/cartographie.gd
fi
