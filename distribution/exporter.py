#!/usr/bin/env python3
"""Exporte un seul magasin dans un projet Godot temporaire, sans modifier l'éditeur."""

import argparse
import configparser
import hashlib
import mmap
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
FEATURES = {"standard": "", "steam": "store_steam", "epic": "store_epic"}
TARGETS = {
    "linux": ("Linux", "LUMA.x86_64", "linux_release.x86_64"),
    "windows": ("Windows Desktop", "LUMA.exe", "windows_release_x86_64.exe"),
    "macos": ("macOS", "LUMA.app", "macos.zip"),
}
GODOT = os.getenv("GODOT", "godot")
# GodotSteam 4.24, GDExtension pour Godot 4.4+ (Asset Library, fiche 2445).
URL = "https://codeberg.org/godotsteam/godotsteam/archive/363010b702c34a454178c80ead87f45127608460.zip"
SHA256 = "d21d7b7a85afedf3cc3294d27bdaf0748c1e70c50f443de4926dc5af04679d8c"
# Nom stable, indépendant du titre affiché. Correspond au chemin Steam Auto-Cloud.
STEAM_DATA_DIR = "LUMA-Steam"


def install_steam(project, output, archive):
    if not archive:
        archive = project.parent / "godotsteam.zip"
        urllib.request.urlretrieve(URL, archive)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
        raise SystemExit("Empreinte invalide de GodotSteam 4.24.")

    addon = project / "addons/godotsteam"
    with zipfile.ZipFile(archive) as package:
        for entry in package.namelist():
            path = Path(entry).relative_to("godotsteam")
            if path.name == "license.md":
                (output / "GodotSteam-LICENSE.md").write_bytes(package.read(entry))
            elif path.suffix in (".gdextension", ".dll", ".so", ".dylib"):
                destination = project / path
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(package.read(entry))
    # Charger l'extension dès le démarrage du premier import, sans rechargement à chaud.
    (project / ".godot/extension_list.cfg").write_text(
        "res://addons/godotsteam/godotsteam.gdextension\n", encoding="utf-8")
    for script in ("achievements.gd", "cloud.gd"):
        shutil.copyfile(ROOT / "distribution/steam" / script, addon / script)
    with (project / "project.godot").open("a", encoding="utf-8") as config:
        config.write(f'\n[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="{STEAM_DATA_DIR}"\n')
        config.write('\n[autoload]\n\nPlatformAchievements="res://addons/godotsteam/achievements.gd"\n')


def prepare(project, store, target):
    # Ne jamais reprendre les extensions, la configuration ou les exports d'un autre build.
    for folder in ("assets", "content", "scenes", "scripts", "ville"):
        shutil.copytree(ROOT / folder, project / folder)
    shutil.copyfile(ROOT / "project.godot", project / "project.godot")
    (project / ".godot").mkdir()
    if (ROOT / ".godot/imported").is_dir():
        shutil.copytree(ROOT / ".godot/imported", project / ".godot/imported")

    # Réutiliser les filtres de ressources du préréglage LUMA.
    config = configparser.ConfigParser(interpolation=None)
    config.optionxform = str
    config.read(ROOT / "export_presets.cfg", encoding="utf-8")
    preset = config["preset.0"]
    platform, _, template = TARGETS[target]
    preset["platform"] = '"%s"' % platform
    preset["custom_features"] = '"%s"' % FEATURES[store]
    # Modèles officiels installés dans Godot ou décompressés localement pour ce projet.
    version = subprocess.check_output([GODOT, "--version"], text=True).strip().split(".")
    local = ROOT / "build/export_templates" / ".".join(version[:4]) / template
    if local.is_file():
        config["preset.0.options"]["custom_template/release"] = '"%s"' % local.as_posix()
    if target == "macos":
        config["preset.0.options"]["binary_format/architecture"] = '"universal"'
        config["preset.0.options"]["application/bundle_identifier"] = '"game.luma.desktop"'
        with (project / "project.godot").open("a", encoding="utf-8") as settings:
            settings.write("\n[rendering]\ntextures/vram_compression/import_etc2_astc=true\n")
    with (project / "export_presets.cfg").open("w", encoding="utf-8") as file:
        config.write(file, space_around_delimiters=False)


def godot(project, *args):
    command = [GODOT, "--headless", "--path", str(project), *args]
    run = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if run.returncode or b"ERROR:" in run.stdout:
        messages = run.stdout.decode(errors="replace").splitlines()
        raise SystemExit("\n".join(line for line in messages if "savepack" not in line))


def verify(output, store):
    """Vérifier le paquet réellement produit et les bibliothèques à côté de l'exécutable."""
    steam = store == "steam"
    names = {path.name.lower() for path in output.rglob("*") if path.is_file()}
    if "steam_appid.txt" in names:
        raise SystemExit("Fichier de développement steam_appid.txt dans la livraison.")
    for lib in ("godotsteam", "steam_api"):
        present = any(lib in name and name.endswith((".dll", ".so", ".dylib")) for name in names)
        if present != steam:
            raise SystemExit(f"Bibliothèque {lib} absente ou inattendue pour {store}.")

    packs = list(output.rglob("*.pck"))
    if len(packs) != 1:
        raise SystemExit("La livraison doit contenir exactement un fichier PCK.")
    with packs[0].open("rb") as file, mmap.mmap(file.fileno(), 0, access=mmap.ACCESS_READ) as data:
        # Les noms de ressources et balises du projet sont en clair dans le PCK LUMA.
        markers = {
            b"addons/godotsteam/achievements.gd": steam,
            b"addons/godotsteam/cloud.gd": steam,
            b"application/config/use_custom_user_dir": steam,
            b"application/config/custom_user_dir_name": steam,
            STEAM_DATA_DIR.encode(): steam,
            b"addons/godotsteam/godotsteam.gdextension": steam,
            b"autoload/PlatformAchievements": steam,
            **{feature.encode() + b"\0": store == name for name, feature in FEATURES.items() if feature},
            b"steam_appid.txt": False,
        }
        for marker, expected in markers.items():
            if (data.find(marker) >= 0) != expected:
                raise SystemExit(f"Paquet incohérent pour {store}, vérifier {marker!r}.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("store", choices=FEATURES)
    parser.add_argument("target", choices=TARGETS)
    parser.add_argument("--godotsteam", type=Path, help="Archive ZIP locale de GodotSteam 4.24")
    parser.add_argument("--output", type=Path, help="Nouveau dossier de destination")
    args = parser.parse_args()
    if args.godotsteam and args.store != "steam":
        parser.error("--godotsteam est réservé au build Steam.")
    destination = args.output or ROOT / "build" / args.store / args.target
    if destination.exists():
        parser.error("Dossier déjà présent. Choisir un nouveau dossier avec --output.")
    if not args.output:
        (ROOT / "build").mkdir(exist_ok=True)
        (ROOT / "build/.gdignore").touch()
    with tempfile.TemporaryDirectory(prefix="luma-") as temp:
        project = Path(temp) / "project"
        output = Path(temp) / "export"
        output.mkdir()
        prepare(project, args.store, args.target)
        if args.store == "steam":
            install_steam(project, output, args.godotsteam)
        godot(project, "--import")
        godot(project, "--export-release", "LUMA", str(output / TARGETS[args.target][1]))
        verify(output, args.store)
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(output, destination)
    print(destination)


if __name__ == "__main__":
    main()
