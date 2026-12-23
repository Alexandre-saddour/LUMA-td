#!/bin/sh
# Un scénario par processus. Godot peut rendre 0 après une erreur de script.
set -eu
cd "$(dirname "$0")/.."
if [ "$#" -eq 0 ]; then
    echo "Usage : tests/verifier.sh reprise checkpoint ..." >&2
    exit 2
fi
log=$(mktemp "${TMPDIR:-/tmp}/luma-tests.XXXXXXXX")
trap 'rm -f "$log"' EXIT
for test in "$@"; do
    if ! godot --headless --path . --script "res://tests/$test.gd" >"$log" 2>&1 ||
            grep -q 'ERROR:' "$log"; then
        cat "$log" >&2
        exit 1
    fi
    printf '%s OK\n' "$test"
done
