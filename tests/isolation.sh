#!/bin/sh
# Compile et exécute le cœur dans un projet sans scènes, contenu ni stockage.
set -eu
cd "$(dirname "$0")/.."
project=$(mktemp -d "${TMPDIR:-/tmp}/luma-isolation.XXXXXXXX")
trap 'rm -rf "$project"' EXIT
mkdir "$project/scripts" "$project/tests"
printf 'config_version=5\n[application]\nconfig/name="LUMA Isolation"\n' > "$project/project.godot"
cp -R scripts/domain scripts/application "$project/scripts/"
cp tests/architecture.gd "$project/tests/"

# Godot peut rendre un code de sortie nul après une erreur de script.
log="$project/test.log"
if ! (godot --headless --path "$project" --import &&
		godot --headless --path "$project" --script res://tests/architecture.gd) >"$log" 2>&1 ||
		grep -q 'ERROR:' "$log"; then
	cat "$log" >&2
	exit 1
fi
tail -n 1 "$log"
