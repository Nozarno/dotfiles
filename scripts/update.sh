#!/usr/bin/env bash
# Met à jour les entrées du flake puis reconstruit la machine courante.
set -euo pipefail

cd "$HOME/dotfiles"

nix flake update

case "$(uname -s)" in
  Darwin) sudo darwin-rebuild switch --flake . ;;
  Linux)
    if [[ -e /etc/NIXOS ]]; then
      sudo nixos-rebuild switch --flake .
    else
      home-manager switch --flake ".#$USER@$(hostname -s)"
    fi
    ;;
esac

echo "Pensez à commiter flake.lock."
