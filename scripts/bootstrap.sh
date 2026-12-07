#!/usr/bin/env bash
# Installation sur un Mac fraîchement formaté.
# Usage : bash bootstrap.sh   (lisez-le avant de l'exécuter)
set -euo pipefail

REPO="https://github.com/Nozarno/dotfiles.git"
DEST="$HOME/dotfiles"

echo "==> 1. Outils en ligne de commande Xcode (fournit git)"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  read -rp "Terminez l'installation dans la fenêtre ouverte, puis appuyez sur Entrée. "
fi

echo "==> 2. Rosetta 2 (certaines apps Intel)"
if [[ "$(uname -m)" == "arm64" ]] && ! /usr/bin/pgrep -q oahd; then
  sudo softwareupdate --install-rosetta --agree-to-license
fi

echo "==> 3. Homebrew (nix-darwin le pilote mais ne l'installe pas)"
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

echo "==> 4. Nix (installateur officiel, mode multi-utilisateur)"
if ! command -v nix >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install | sh -s -- --daemon
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

echo "==> 5. Clonage du dépôt"
[[ -d "$DEST" ]] || git clone "$REPO" "$DEST"

echo "==> 6. Fichiers que nix-darwin veut gérer lui-même"
for f in /etc/zshenv /etc/zshrc /etc/bashrc /etc/nix/nix.conf; do
  [[ -f "$f" && ! -L "$f" ]] && sudo mv "$f" "$f.before-nix-darwin"
done

echo "==> 7. Première activation"
cd "$DEST"
sudo nix --extra-experimental-features 'nix-command flakes' \
  run nix-darwin -- switch --flake ".#NozaBook"

cat <<'EOF'

Terminé. Ouvrez un nouveau terminal, puis :
  - créez ~/.ssh/config pour votre clé GitHub
  - basculez le dépôt en SSH : git -C ~/dotfiles remote set-url origin git@github.com:Nozarno/dotfiles.git
  - vérifiez que FileVault est actif : fdesetup status
EOF
