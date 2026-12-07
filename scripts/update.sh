#!/usr/bin/env bash
# Met à jour les entrées du flake (nixpkgs, nix-darwin, home-manager…),
# publie le nouveau flake.lock sur GitHub, puis l'applique.
# À lancer depuis le compte standard.
set -euo pipefail

FLAKE="$HOME/dotfiles"
cd "$FLAKE"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Des modifications ne sont pas commitées dans $FLAKE : commitez-les d'abord." >&2
  exit 1
fi

nix flake update

# Apps Craft : en cas d'échec d'une vérification, le script alerte et garde les
# anciennes versions ; le reste de la mise à jour continue.
if [[ "$(uname -s)" == Darwin ]]; then
  "$FLAKE/scripts/maj-craft.sh" || echo "Apps Craft non mises à jour : voir l'alerte ci-dessus." >&2
fi

if git diff --quiet flake.lock pkgs/craft/sources.json; then
  echo "Déjà à jour."
else
  git commit -q -m "Mise à jour des entrées du flake et des apps Craft" flake.lock pkgs/craft/sources.json
  git push -q
  echo "flake.lock mis à jour et poussé sur GitHub."
fi

case "$(uname -s)" in
  Darwin)
    echo "Application via le compte admin (mot de passe admin demandé)."
    /usr/bin/su admin -c "sudo /etc/nix-darwin/scripts/appliquer.sh"
    ;;
  Linux)
    if [[ -e /etc/NIXOS ]]; then
      sudo nixos-rebuild switch --flake "$FLAKE"
    else
      home-manager switch --flake "$FLAKE#$USER@$(hostname -s)"
    fi
    ;;
esac
