#!/usr/bin/env bash
# Vérifie l'état de sécurité et de la config après installation.
# À lancer depuis le compte standard. Ne modifie rien.
set -uo pipefail

ADMIN="admin"
ok=0
ko=0

check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf '  \033[32m✓\033[0m %s\n' "$label"
    ok=$((ok + 1))
  else
    printf '  \033[31m✗\033[0m %s\n' "$label"
    ko=$((ko + 1))
  fi
}

fw=/usr/libexec/ApplicationFirewall/socketfilterfw

echo "Sécurité macOS"
check "FileVault activé" sh -c 'fdesetup status | grep -q "is On"'
check "SIP activé" sh -c 'csrutil status | grep -q enabled'
check "Gatekeeper activé" sh -c 'spctl --status | grep -q "assessments enabled"'
check "Pare-feu activé" sh -c "$fw --getglobalstate | grep -q enabled"
check "Pare-feu en mode furtif" sh -c "$fw --getstealthmode | grep -qi 'is on'"
check "Pas de serveur SSH à l'écoute" sh -c '! nc -z -G 1 127.0.0.1 22'
check "Récepteur AirPlay coupé" sh -c '! nc -z -G 1 127.0.0.1 7000'
check "sudo par Touch ID configuré" grep -q pam_tid /etc/pam.d/sudo_local

echo "Comptes"
check "Compte courant ($USER) sans droits admin" sh -c '! id -Gn | grep -qw admin'
check "Compte $ADMIN présent et administrateur" sh -c "id -Gn $ADMIN | grep -qw admin"
check "Homebrew appartient à $ADMIN" sh -c "[ \"\$(stat -f %Su /opt/homebrew)\" = $ADMIN ]"

echo "Protection contre les modifications sans droits admin"
check "Copie système /etc/nix-darwin présente" test -f /etc/nix-darwin/flake.nix
check "/etc/nix-darwin appartient entièrement à root" sh -c '[ -d /etc/nix-darwin ] && [ -z "$(find /etc/nix-darwin ! -user root -print -quit)" ]'
check "/etc/nix-darwin non modifiable par $USER" sh -c '[ -d /etc/nix-darwin ] && [ -z "$(find /etc/nix-darwin -perm -o+w -print -quit)" ] && [ ! -w /etc/nix-darwin/flake.nix ]'
check "/opt/homebrew non modifiable par $USER" sh -c '[ ! -w /opt/homebrew ] && [ ! -w /opt/homebrew/bin ]'
check "Clé de signature des commits en place (securite/LISEZMOI.md)" test -s /etc/nix-darwin/securite/cle-de-signature.pub
check "Seul root peut changer les sources de Nix (trusted-users)" sh -c '[ "$(nix config show trusted-users)" = root ]'
check "Store Nix en lecture seule" sh -c '[ ! -w /nix/store ]'

echo "Autorisations macOS"
check "Terminal avec Accès complet au disque" head -c1 "$HOME/Library/Application Support/com.apple.TCC/TCC.db"

echo "Config Nix"
check "nix-darwin actif" test -e /run/current-system/sw/bin/darwin-rebuild
check "Dépôt dans ~/dotfiles" test -f "$HOME/dotfiles/flake.nix"
check "~/.zshenv lié au dépôt" sh -c "readlink -f '$HOME/.zshenv' | grep -q '^$HOME/dotfiles/'"
check "~/.ssh/config lié au dépôt" sh -c "readlink -f '$HOME/.ssh/config' | grep -q '^$HOME/dotfiles/'"
check "~/.config/zsh lié au dépôt" sh -c "readlink -f '$HOME/.config/zsh' | grep -q '^$HOME/dotfiles/'"
check "zsh est le shell de connexion" sh -c 'dscl . -read ~ UserShell | grep -q zsh'
check "direnv disponible" command -v direnv
check "Dépôt dotfiles sans fuite (gitleaks)" sh -c "cd ~/dotfiles && gitleaks git --no-banner"

echo
echo "$ok réussis, $ko échoués."
[[ $ko -eq 0 ]]
