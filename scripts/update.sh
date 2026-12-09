#!/usr/bin/env bash
# Met à jour les entrées du flake (nixpkgs, nix-darwin, home-manager…),
# commite le nouveau flake.lock (signé, Bitwarden demande votre accord),
# l'applique, puis le pousse sur GitHub pour la sauvegarde.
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
  echo "flake.lock mis à jour et commité."
fi

case "$(uname -s)" in
  Darwin)
    echo "Application via le compte admin (mot de passe admin demandé)."
    /usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"
    ;;
  Linux)
    if [[ -e /etc/NIXOS ]]; then
      sudo nixos-rebuild switch --flake "$FLAKE"
    else
      home-manager switch --flake "$FLAKE#$USER@$(hostname -s)"
    fi
    ;;
esac

# Sauvegarde sur GitHub : facultative, l'application ne dépend plus de GitHub.
git push -q 2>/dev/null || echo "Push vers GitHub impossible : à refaire plus tard (git push)." >&2
