#!/usr/bin/env bash
# Met à jour les versions des apps Craft (pkgs/craft/sources.json) depuis le
# catalogue officiel, en vérifiant chaque maillon. Au moindre doute, rien n'est
# modifié et le script s'arrête avec un avertissement.
#
# Vérifications :
#   1. signature Ed25519 du catalogue, avec la clé figée dans pkgs/craft/catalogue.pub ;
#   2. empreinte SHA-256 de chaque téléchargement (contrôlée par Nix au build) ;
#   3. signature Apple de l'app et de son outil CLI : équipe ArtCraft et notarisation.
#
# À lancer depuis la copie de travail, compte standard. Appelé par scripts/update.sh.
set -euo pipefail

EQUIPE="DJ6XS33FX8" # Learning Machines LLC, éditeur des apps Craft
CATALOGUE="https://getartcraft.com/launcher-catalog.toml"

cd "$(dirname "$0")/.."
SOURCES=pkgs/craft/sources.json
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

alerte() {
  printf '\033[31m⚠ Craft : %s\033[0m\n' "$1" >&2
  /usr/bin/osascript -e "display notification \"$1\" with title \"Mise à jour Craft\"" 2>/dev/null || true
}

echo "==> Catalogue Craft"
curl -fsSL "$CATALOGUE" -o "$TMP/catalogue.toml"
curl -fsSL "$CATALOGUE.sig" -o "$TMP/catalogue.sig"
base64 -d -i "$TMP/catalogue.sig" -o "$TMP/catalogue.bin"
if ! nix shell nixpkgs#openssl -c openssl pkeyutl -verify -pubin -inkey pkgs/craft/catalogue.pub \
  -rawin -in "$TMP/catalogue.toml" -sigfile "$TMP/catalogue.bin" >/dev/null; then
  alerte "signature du catalogue invalide. Rien n'a été modifié."
  exit 1
fi

python3 -I scripts/craft-catalogue.py "$TMP/catalogue.toml" "$TMP/sources.json"

# Apps dont la version change.
changees=$(python3 -I -c '
import json, sys
a = json.load(open(sys.argv[1])); n = json.load(open(sys.argv[2]))
for k in n:
    if k not in a or a[k]["version"] != n[k]["version"]:
        print(k, a.get(k, {}).get("version", "nouvelle"), "->", n[k]["version"])
' "$SOURCES" "$TMP/sources.json")

if [[ -z "$changees" ]]; then
  echo "Apps Craft déjà à jour."
  exit 0
fi
echo "$changees"

cp "$SOURCES" "$TMP/sources.avant.json"
cp "$TMP/sources.json" "$SOURCES"

echec=0
while read -r id _; do
  if ! out=$(nix build ".#$id" --no-link --print-out-paths 2>"$TMP/build.log"); then
    alerte "$id : téléchargement ou empreinte invalide."
    tail -5 "$TMP/build.log" >&2
    echec=1
    continue
  fi
  for f in "$out"/Applications/*.app "$out/bin/$id-cli"; do
    equipe=$(codesign -dv "$f" 2>&1 | sed -n 's/^TeamIdentifier=//p')
    if ! codesign --verify --deep --strict "$f" 2>/dev/null || [[ "$equipe" != "$EQUIPE" ]]; then
      alerte "$id : signature Apple invalide ou d'un autre éditeur ($equipe) pour $(basename "$f")."
      echec=1
    elif ! spctl -a -t exec "$f" 2>/dev/null && ! spctl -a -t install "$f" 2>/dev/null; then
      alerte "$id : $(basename "$f") n'est pas notarisé par Apple."
      echec=1
    fi
  done
done <<<"$changees"

if [[ $echec -ne 0 ]]; then
  cp "$TMP/sources.avant.json" "$SOURCES"
  alerte "mise à jour annulée, les versions précédentes sont conservées."
  exit 1
fi

echo "Apps Craft vérifiées : pensez à commiter $SOURCES."
