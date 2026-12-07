"""Configure DaVinci Resolve Studio pour ce projet, à partir de davinci.toml.

  davinci            crée ou ouvre le projet, applique les réglages,
                     importe medias/ et règle le dossier de rendu sur exports/
  davinci reglages   affiche toutes les clés de réglage du projet et leur valeur

Prérequis : DaVinci Resolve Studio ouvert, et dans ses Préférences → Système →
Général : « Script externe » sur **Local** (jamais Réseau).
"""

import os
import sys
import tomllib
from pathlib import Path

RACINE = Path(os.environ.get("PROJET_VIDEO", os.getcwd()))


def erreur(message):
    print(f"✗ {message}", file=sys.stderr)
    sys.exit(1)


def connecter():
    api = os.environ.get("RESOLVE_SCRIPT_API")
    if not api:
        erreur("variables DaVinci absentes : lancez la commande depuis le dossier du projet (direnv).")
    sys.path.append(os.path.join(api, "Modules"))
    try:
        import DaVinciResolveScript as dvr
    except ImportError:
        erreur("module de script DaVinci introuvable : DaVinci Resolve Studio est-il installé ?")
    resolve = dvr.scriptapp("Resolve")
    if not resolve:
        erreur(
            "impossible de joindre DaVinci. Ouvrez-le, puis vérifiez Préférences → Système → "
            "Général → Script externe : Local."
        )
    return resolve


def ouvrir_projet(resolve, conf):
    nom = conf.get("nom") or RACINE.name
    pm = resolve.GetProjectManager()
    projet = pm.LoadProject(nom)
    if projet:
        print(f"Projet ouvert : {nom}")
    else:
        projet = pm.CreateProject(nom)
        if not projet:
            erreur(f"impossible de créer le projet « {nom} » (nom déjà pris dans un autre dossier ?).")
        print(f"Projet créé : {nom}")
    return pm, projet


def appliquer_reglages(projet, reglages):
    for cle, valeur in reglages.items():
        if projet.SetSetting(cle, str(valeur)):
            print(f"  ✓ {cle} = {valeur}")
        else:
            print(f"  ✗ {cle} = {valeur} (refusé : clé inconnue, ou timeline déjà créée)")


def importer_medias(projet):
    medias = RACINE / "medias"
    pool = projet.GetMediaPool()
    deja = {c.GetClipProperty("File Path") for c in pool.GetRootFolder().GetClipList() or []}
    nouveaux = [
        str(f)
        for f in sorted(medias.rglob("*"))
        if f.is_file() and not f.name.startswith(".") and str(f) not in deja
    ]
    if nouveaux:
        pool.SetCurrentFolder(pool.GetRootFolder())
        importes = pool.ImportMedia(nouveaux) or []
        print(f"  ✓ {len(importes)} média(s) importé(s) depuis medias/")
    else:
        print("  · aucun nouveau média dans medias/")


def main():
    conf_path = RACINE / "davinci.toml"
    if not conf_path.exists():
        erreur(f"{conf_path} introuvable.")
    with open(conf_path, "rb") as f:
        conf = tomllib.load(f)

    resolve = connecter()
    pm, projet = ouvrir_projet(resolve, conf)

    if sys.argv[1:] == ["reglages"]:
        for cle, valeur in sorted(projet.GetSetting().items()):
            print(f"{cle} = {valeur}")
        return
    if sys.argv[1:]:
        erreur(__doc__)

    print("Réglages :")
    appliquer_reglages(projet, conf.get("reglages", {}))

    print("Médias et rendu :")
    if conf.get("importer_medias", True):
        importer_medias(projet)
    if projet.SetRenderSettings({"TargetDir": str(RACINE / "exports")}):
        print("  ✓ rendus dans exports/")

    pm.SaveProject()
    print("Projet enregistré.")


if __name__ == "__main__":
    main()
