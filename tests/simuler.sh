#!/bin/sh
# Depuis un projet importé. Les journaux sont séparés des sauvegardes de jeu.
# tests/simuler.sh dossier [--avant build/eval/temoin] [--sortie bilan.html]
set -eu
cd "$(dirname "$0")/.."
dossier=${1:-mesures}
if [ "$#" -gt 0 ]; then shift; fi
sortie=build/eval/"$dossier"
mkdir -p "$sortie"
mesurer() {
    type_test=$1
    journal=$sortie/$2.log
    shift 2
    if ! godot --headless --path . --script "res://tests/support/$type_test.gd" -- "$dossier" "$@" >"$journal" 2>&1 ||
            grep -q 'ERROR:' "$journal"; then
        cat "$journal" >&2
        return 1
    fi
    tail -1 "$journal"
}
attendre() {
    statut=0
    for pid in $jobs; do wait "$pid" || statut=1; done
    return "$statut"
}
# Quatre instances au maximum pour limiter le chargement des textures.
for lot in 'decouverte prudent collection depensier' 'impatient mixte minimaliste tacticien' 'batisseur specialiste reference integral' 'sobre sans prevoyant econome' 'mixte_cible tacticien_cible avant_finale'; do
    jobs=""
    for profil in $lot; do
        mesurer campagnes "$profil" "$profil" &
        jobs="$jobs $!"
    done
    attendre
done
mesurer calendrier calendrier
mesurer reparations reparations
for banc in arsenal classement clairiere; do
    jobs=""
    for indice in 0 1 2 3; do
        mesurer "$banc" "$banc-$indice" "$indice" 4 &
        jobs="$jobs $!"
    done
    attendre
done
mesurer clairiere bombardement 0 1 artillerie
mesurer clairiere batterie 0 1 batterie
mesurer contres contres
python3 tests/support/rapport_equilibrage.py --apres "$sortie" "$@"
