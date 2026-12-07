#!/usr/bin/env bash
# Sauvegarde CHIFFRÉE de ce qui n'est pas dans le dépôt, avant de formater.
#
# Usage : scripts/sauvegarde.sh /Volumes/<disque-externe>
#
# Crée une image disque chiffrée (AES-256) contenant les clés SSH et GPG,
# les réglages git locaux, et un inventaire des apps installées.
# Le mot de passe de l'image est demandé : notez-le dans Bitwarden.
set -euo pipefail

DEST="${1:-}"
if [[ -z "$DEST" || ! -d "$DEST" ]]; then
  echo "Usage : $0 /Volumes/<disque-externe>" >&2
  exit 1
fi

# Fichiers à sauvegarder, relatifs à ~ (les absents sont ignorés).
ITEMS=(
  .ssh
  .gnupg
  .config/git/work
  .config/git/local
)

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
mkdir -p "$STAGING/home"

echo "==> Copie des fichiers"
present=()
for item in "${ITEMS[@]}"; do
  if [[ -e "$HOME/$item" ]]; then
    present+=("$item")
    echo "  + ~/$item"
  else
    echo "  - ~/$item (absent)"
  fi
done
# Les sockets des agents SSH et GPG ne se copient pas : on les exclut.
tar -C "$HOME" -cf - \
  --exclude '.ssh/agent' --exclude '.gnupg/S.*' --exclude '.gnupg/*.lock' \
  "${present[@]}" | tar -C "$STAGING/home" -xpf -

echo "==> Inventaire des apps (pour comparer après réinstallation)"
{
  echo "# Inventaire du $(date '+%Y-%m-%d %H:%M') sur $(scutil --get ComputerName)"
  echo
  echo "## /Applications"
  ls /Applications
  echo
  echo "## Homebrew casks"
  brew list --cask 2>/dev/null || echo "(Homebrew indisponible)"
  echo
  echo "## Mac App Store"
  mas list 2>/dev/null || echo "(mas indisponible)"
} >"$STAGING/inventaire.txt"

IMAGE="$DEST/sauvegarde-$(scutil --get LocalHostName)-$(date +%Y%m%d-%H%M).dmg"
echo "==> Création de l'image chiffrée : $IMAGE"
echo "    Choisissez un mot de passe solide et notez-le dans Bitwarden."
hdiutil create -srcfolder "$STAGING" -volname "Sauvegarde" \
  -encryption AES-256 -format UDZO "$IMAGE"

echo "==> Vérification de l'image"
hdiutil verify "$IMAGE"

cat <<EOF

Sauvegarde terminée : $IMAGE
Testez-la avant de formater : double-cliquez dessus, entrez le mot de passe,
vérifiez que home/.ssh contient vos clés, puis éjectez-la.
EOF
