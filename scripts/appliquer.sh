#!/usr/bin/env bash
# Applique la config système à partir de ~/dotfiles, après vérification.
#
# C'est root qui applique la config : il ne doit exécuter que ce que vous avez
# validé. ~/dotfiles appartient au compte standard, donc n'importe quel
# programme lancé sous ce compte peut le modifier. D'où trois garde-fous :
#   1. root ne lit jamais ~/dotfiles directement : il importe les commits dans
#      sa propre copie, /etc/nix-darwin, qui lui appartient ;
#   2. le dernier commit doit être signé par votre clé (agent Bitwarden, qui
#      demande votre accord à chaque signature) : il valide tout ce qui précède. La clé autorisée est lue dans
#      sa copie, jamais dans ~/dotfiles (voir securite/LISEZMOI.md) ;
#   3. il vous montre les changements et attend votre accord.
# Les modifications non commitées ne sont jamais appliquées. GitHub ne sert
# plus qu'à sauvegarder et partager le dépôt.
#
# Usage, depuis le compte standard, en tapant le chemin complet :
#   /usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"
# Option :
#   --sans-verification  accepte des commits non signés (mise en place de la
#                        clé, clé perdue). Relisez bien les changements.
set -euo pipefail

REPO=/etc/nix-darwin
HOST=NozaBook
STANDARD=nozarno
SOURCE="/Users/$STANDARD/dotfiles"
CLE="$REPO/securite/cle-de-signature.pub"

verifier=1
case "${1:-}" in
  "") ;;
  --sans-verification) verifier=0 ;;
  *)
    echo "Option inconnue : $1 (voir l'en-tête du script)." >&2
    exit 1
    ;;
esac

if [[ $EUID -ne 0 ]]; then
  echo "À lancer avec sudo depuis le compte admin (voir l'en-tête du script)." >&2
  exit 1
fi
# pwd -P des deux côtés : sur macOS, /etc est un lien vers /private/etc.
if [[ "$(cd "$(dirname "$0")/.." && pwd -P)" != "$(cd "$REPO" && pwd -P)" ]]; then
  echo "Ce script ne s'exécute que depuis $REPO, jamais depuis ~/dotfiles." >&2
  exit 1
fi

# Les réglages d'accessibilité (com.apple.universalaccess) sont protégés par
# macOS : sans « Accès complet au disque » pour le terminal, l'activation
# s'arrête en plein milieu, avant home-manager.
tcc="/Users/$STANDARD/Library/Application Support/com.apple.TCC/TCC.db"
if [[ -e "$tcc" ]] && ! head -c1 "$tcc" >/dev/null 2>&1; then
  echo "Le terminal n'a pas l'Accès complet au disque." >&2
  echo "Réglages Système → Confidentialité et sécurité → Accès complet au disque :" >&2
  echo "activez votre terminal, quittez-le, rouvrez-le, puis relancez." >&2
  exit 1
fi

cd "$REPO"

echo "==> Récupération des commits de $SOURCE"
if [[ -n "$(sudo -u "$STANDARD" -H git -C "$SOURCE" status --porcelain)" ]]; then
  echo "    Des modifications ne sont pas commitées : elles ne seront pas appliquées."
fi
# Le paquet de commits est produit sous le compte standard (aucun droit de plus),
# puis importé par root dans sa copie. Root n'exécute rien dans ~/dotfiles.
paquet="$(mktemp)"
signataires="$(mktemp)"
trap 'rm -f "$paquet" "$signataires"' EXIT
sudo -u "$STANDARD" -H git -C "$SOURCE" bundle create - HEAD >"$paquet" 2>/dev/null
git fetch --quiet "$paquet" HEAD
cible="$(git rev-parse FETCH_HEAD)"

if [[ "$(git rev-parse HEAD)" == "$cible" ]]; then
  echo "Aucun nouveau commit : reconstruction de la version actuelle."
else
  if ! git merge-base --is-ancestor HEAD "$cible"; then
    echo "L'historique de ~/dotfiles ne prolonge pas la dernière config appliquée" >&2
    echo "(commit réécrit ou retiré). Rien n'a changé." >&2
    exit 1
  fi

  if ((verifier)); then
    if [[ ! -s "$CLE" ]]; then
      echo "Aucune clé de signature dans la config appliquée." >&2
      echo "Mise en place : securite/LISEZMOI.md (option --sans-verification)." >&2
      exit 1
    fi
    echo "* namespaces=\"git\" $(head -n1 "$CLE")" >"$signataires"
    # Seul le dernier commit doit être signé par vous : il vaut validation de tout
    # ce qui précède (y compris des commits venus de GitHub, comme une PR
    # fusionnée). Les changements complets sont affichés juste après.
    if ! git -c gpg.format=ssh -c gpg.ssh.allowedSignersFile="$signataires" \
      verify-commit "$cible" >/dev/null 2>&1; then
      echo "Le dernier commit n'est pas signé par votre clé : $(git log -1 --format='%h %s' "$cible")" >&2
      echo "Si ces changements viennent de vous ou d'une PR que vous avez relue, validez-les" >&2
      echo "par un commit signé :  git -C ~/dotfiles commit --allow-empty -m \"Relu\"" >&2
      echo "Sinon, quelque chose a modifié ~/dotfiles : inspectez-le avant tout. Rien n'a changé." >&2
      exit 1
    fi
    echo "    Dernier commit signé par votre clé."
  else
    echo "    ⚠️  Vérification des signatures désactivée : relisez bien."
  fi

  echo
  echo "Changements à appliquer :"
  git log --oneline HEAD.."$cible"
  echo
  git diff --stat HEAD "$cible"
  echo
  read -rp "Voir le détail complet ? [o/N] " reponse
  [[ "$reponse" == [oO] ]] && git diff HEAD "$cible" | less -R
  read -rp "Appliquer ces changements ? [o/N] " reponse
  if [[ "$reponse" != [oO] ]]; then
    echo "Annulé, rien n'a changé."
    exit 1
  fi
  git merge --ff-only --quiet "$cible"
fi

# La copie reste à root, sans écriture pour les autres comptes.
chown -R root:wheel "$REPO"
chmod -R go-w "$REPO"

echo "==> Activation"
/run/current-system/sw/bin/darwin-rebuild switch --flake "$REPO#$HOST"
