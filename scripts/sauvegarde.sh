#!/usr/bin/env bash
# Sauvegarde CHIFFRÉE de ce qui n'est pas dans le dépôt, avant de formater.
#
# Usage : scripts/sauvegarde.sh [options] /Volumes/<disque-externe>
#
#   --liste        affiche les éléments et s'ils sont activés, puis quitte
#   --sans <nom>   n'inclut pas cet élément (répétable)
#   --avec <nom>   inclut cet élément même s'il est désactivé (répétable)
#
# Exemple : scripts/sauvegarde.sh --avec obs --sans gpg /Volumes/Disque
#
# Crée une image disque chiffrée (AES-256). Le mot de passe de l'image est
# demandé : notez-le dans Bitwarden.
set -euo pipefail

# ---------------------------------------------------------------------------
# Éléments à sauvegarder : nom | activé (oui/non) | chemins relatifs à ~, séparés par « ; »
# Pour changer ce qui est sauvegardé par défaut, modifiez oui/non ici.
# ---------------------------------------------------------------------------
ELEMENTS=(
  "ssh|oui|.ssh"
  "gpg|oui|.gnupg"
  "git|oui|.config/git/work;.config/git/local"
  "commandpost|oui|Library/Application Support/CommandPost"
  "obs|non|Library/Application Support/obs-studio"
  "inventaire|oui|" # liste des apps installées, pour comparer après réinstallation
)

usage() {
  sed -n '4,9p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 1
}

sans=" "
avec=" "
liste=0
DEST=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --liste) liste=1 ;;
    --sans) [[ $# -ge 2 ]] || usage; sans+="$2 "; shift ;;
    --avec) [[ $# -ge 2 ]] || usage; avec+="$2 "; shift ;;
    -*) usage ;;
    *) DEST="$1" ;;
  esac
  shift
done

# Vérifie que les noms passés en option existent.
noms=" "
for e in "${ELEMENTS[@]}"; do noms+="${e%%|*} "; done
for n in $sans $avec; do
  [[ "$noms" == *" $n "* ]] || { echo "Élément inconnu : $n (voir --liste)" >&2; exit 1; }
done

actif() { # nom défaut
  if [[ "$sans" == *" $1 "* ]]; then return 1; fi
  if [[ "$avec" == *" $1 "* ]]; then return 0; fi
  [[ "$2" == oui ]]
}

if [[ $liste -eq 1 ]]; then
  for e in "${ELEMENTS[@]}"; do
    IFS='|' read -r nom defaut chemins <<<"$e"
    if actif "$nom" "$defaut"; then etat="✓"; else etat="·"; fi
    printf '  %s %-12s %s\n' "$etat" "$nom" "${chemins//;/, }"
  done
  exit 0
fi

if [[ -z "$DEST" || ! -d "$DEST" ]]; then
  usage
fi

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
mkdir -p "$STAGING/home"

echo "==> Copie des fichiers"
present=()
inventaire=0
for e in "${ELEMENTS[@]}"; do
  IFS='|' read -r nom defaut chemins <<<"$e"
  if ! actif "$nom" "$defaut"; then
    echo "  · $nom (désactivé)"
    continue
  fi
  if [[ "$nom" == inventaire ]]; then
    inventaire=1
    continue
  fi
  if [[ "$nom" == commandpost ]] && /usr/bin/pgrep -xq CommandPost; then
    echo "  ! Quittez CommandPost avant la sauvegarde, pour que ses réglages soient complets." >&2
    exit 1
  fi
  IFS=';' read -ra items <<<"$chemins"
  for item in "${items[@]}"; do
    if [[ -e "$HOME/$item" ]]; then
      present+=("$item")
      echo "  + $nom : ~/$item"
    else
      echo "  - $nom : ~/$item (absent)"
    fi
  done
done

# Les sockets des agents SSH et GPG ne se copient pas : on les exclut.
if [[ ${#present[@]} -gt 0 ]]; then
  tar -C "$HOME" -cf - \
    --exclude '.ssh/agent' --exclude '.gnupg/S.*' --exclude '.gnupg/*.lock' \
    "${present[@]}" | tar -C "$STAGING/home" -xpf -
fi

if [[ $inventaire -eq 1 ]]; then
  echo "==> Inventaire des apps"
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
fi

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
vérifiez que home/ contient bien vos clés et réglages, puis éjectez-la.
EOF
