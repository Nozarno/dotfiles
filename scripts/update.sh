#!/usr/bin/env bash
# Met à jour les entrées du flake puis reconstruit la machine courante.
# Sur macOS, lancé depuis le compte standard : l'activation passe par le compte admin.
set -euo pipefail

ADMIN="admin"
FLAKE="$HOME/dotfiles"

cd "$FLAKE"
nix flake update

case "$(uname -s)" in
  Darwin)
    if id -Gn | grep -qw admin; then
      sudo darwin-rebuild switch --flake "$FLAKE"
    else
      echo "Activation via le compte $ADMIN (mot de passe admin demandé)."
      su "$ADMIN" -c "sudo darwin-rebuild switch --flake '$FLAKE'"
    fi
    ;;
  Linux)
    if [[ -e /etc/NIXOS ]]; then
      sudo nixos-rebuild switch --flake "$FLAKE"
    else
      home-manager switch --flake "$FLAKE#$USER@$(hostname -s)"
    fi
    ;;
esac

echo "Pensez à commiter flake.lock."
