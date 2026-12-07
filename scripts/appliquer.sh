#!/usr/bin/env bash
# Applique la config système depuis la copie protégée /etc/nix-darwin.
#
# Pourquoi une copie à part : c'est root qui applique la config. Si elle venait
# de ~/dotfiles (modifiable par le compte standard), n'importe quel programme
# lancé sous ce compte pourrait y glisser du code exécuté en root.
# /etc/nix-darwin appartient à root et ne reçoit que ce qui est sur GitHub.
#
# Usage, depuis le compte standard, en tapant le chemin complet :
#   /usr/bin/su admin -c "sudo /etc/nix-darwin/scripts/appliquer.sh"
set -euo pipefail

REPO=/etc/nix-darwin
HOST=NozaBook

if [[ $EUID -ne 0 ]]; then
  echo "À lancer avec sudo depuis le compte admin (voir l'en-tête du script)." >&2
  exit 1
fi
if [[ "$(cd "$(dirname "$0")/.." && pwd -P)" != "$REPO" ]]; then
  echo "Ce script ne s'exécute que depuis $REPO, jamais depuis ~/dotfiles." >&2
  exit 1
fi

cd "$REPO"

echo "==> Récupération depuis GitHub"
git fetch --quiet origin main

if [[ -n "$(git rev-list HEAD..origin/main)" ]]; then
  echo
  echo "Changements à appliquer :"
  git log --oneline HEAD..origin/main
  echo
  git diff --stat HEAD origin/main
  echo
  read -rp "Voir le détail complet ? [o/N] " reponse
  [[ "$reponse" == [oO] ]] && git diff HEAD origin/main | less -R
  read -rp "Appliquer ces changements ? [o/N] " reponse
  if [[ "$reponse" != [oO] ]]; then
    echo "Annulé, rien n'a changé."
    exit 1
  fi
  git merge --ff-only --quiet origin/main
else
  echo "Aucun changement sur GitHub : reconstruction de la version actuelle."
fi

# La copie reste à root, sans écriture pour les autres comptes.
chown -R root:wheel "$REPO"
chmod -R go-w "$REPO"

echo "==> Activation"
/run/current-system/sw/bin/darwin-rebuild switch --flake "$REPO#$HOST"
