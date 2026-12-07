#!/usr/bin/env bash
# Installation sur un Mac fraîchement formaté.
#
# Prérequis (voir README) :
#   - compte "admin" créé à l'installation de macOS, FileVault activé
#   - compte standard "nozarno" créé depuis le compte admin
#
# À lancer depuis le compte STANDARD : les étapes privilégiées passent par
# `su admin` (le mot de passe admin est demandé à chaque étape).
# Lisez ce script avant de l'exécuter.
set -euo pipefail

ADMIN="admin"
REPO="https://github.com/Nozarno/dotfiles.git"
DEST="$HOME/dotfiles"

as_admin() { su "$ADMIN" -c "$1"; }

if id -Gn | grep -qw admin; then
  echo "Ce script se lance depuis le compte standard, pas depuis un compte admin." >&2
  exit 1
fi

echo "==> 1. Outils en ligne de commande Xcode (fournit git)"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  read -rp "Terminez l'installation dans la fenêtre ouverte, puis appuyez sur Entrée. "
fi

echo "==> 2. Rosetta 2 (certaines apps Intel)"
if [[ "$(uname -m)" == "arm64" ]] && ! /usr/bin/pgrep -q oahd; then
  as_admin "sudo softwareupdate --install-rosetta --agree-to-license"
fi

echo "==> 3. Homebrew, installé par le compte admin qui en sera propriétaire"
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  as_admin 'cd /tmp && /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
fi

echo "==> 4. Nix (installateur officiel, mode multi-utilisateur)"
if [[ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  as_admin "cd /tmp && curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install | sh -s -- --daemon"
fi
# shellcheck disable=SC1091
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

echo "==> 5. Clonage du dépôt (appartient au compte standard)"
[[ -d "$DEST" ]] || git clone "$REPO" "$DEST"

echo "==> 6. Fichiers que nix-darwin veut gérer lui-même"
as_admin 'for f in /etc/zshenv /etc/zshrc /etc/bashrc /etc/nix/nix.conf; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then sudo mv "$f" "$f.before-nix-darwin"; fi
done'

echo "==> 7. Première activation"
as_admin "sudo /nix/var/nix/profiles/default/bin/nix --extra-experimental-features 'nix-command flakes' \
  run nix-darwin -- switch --flake '$DEST#NozaBook'"

cat <<'EOF'

Terminé. Ouvrez un nouveau terminal, puis :
  - créez ~/.ssh/config pour votre clé GitHub
  - basculez le dépôt en SSH : git -C ~/dotfiles remote set-url origin git@github.com:Nozarno/dotfiles.git
  - connectez le compte admin à l'App Store, puis relancez scripts/update.sh pour les apps mas
  - vérifiez FileVault : fdesetup status
EOF
