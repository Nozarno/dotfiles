"""Extrait du catalogue ArtCraft (TOML, signature déjà vérifiée) les apps Craft
officielles pour macOS, au format lu par pkgs/craft/default.nix.

Usage : python3 -I craft-catalogue.py <catalogue.toml> <sources.json>
Appelé par scripts/maj-craft.sh, pas directement.
"""

import json
import sys
import tomllib

EDITEUR = "storytold/"  # dépôts de l'équipe ArtCraft ; les apps tierces sont ignorées


def asset(release, suffixe):
    for a in release.get("assets", []):
        if a["name"].endswith(suffixe):
            return {"url": a["download_url"], "sha256": a["sha256"]}
    return None


def main(catalogue, sortie):
    with open(catalogue, "rb") as f:
        cat = tomllib.load(f)

    apps = {}
    for app in cat["apps"]:
        if app.get("kind") != "official" or not app.get("repo", "").startswith(EDITEUR):
            continue
        rel = app.get("releases", {}).get("stable")
        if not rel or rel.get("prerelease"):
            continue
        v = rel["version"]
        dmg = asset(rel, f"-{v}-macos-universal.dmg")
        cli = asset(rel, f"-cli-{v}-macos-universal.zip")
        if not (dmg and cli):
            continue
        apps[app["id"]] = {
            "nom": app["mac_bundle_name"],
            "description": app.get("tagline", ""),
            "version": v,
            "equipe": app["mac_team"],
            "app": dmg,
            "cli": cli,
        }

    with open(sortie, "w") as f:
        json.dump(dict(sorted(apps.items())), f, indent=2, ensure_ascii=False)
        f.write("\n")


if __name__ == "__main__":
    main(*sys.argv[1:3])
