# Config zsh interactive, portable macOS / Linux. Aucun chemin du store Nix en dur.

# --- PATH ---
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
typeset -U path fpath
path=("$HOME/.local/bin" $path)

# --- Agent SSH : Bitwarden, s'il tourne ---
# ssh le trouve déjà via ~/.ssh/config ; git en a besoin ici pour signer les commits.
# Bitwarden lancé après l'ouverture du terminal : ouvrez un nouveau terminal.
for sock in "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock" \
            "$HOME/.bitwarden-ssh-agent.sock"; do
  [[ -S "$sock" ]] && { export SSH_AUTH_SOCK="$sock"; break; }
done
unset sock

# --- Historique court : seulement les 2 derniers jours (hors du dépôt) ---
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE:h}"
HISTSIZE=2000
SAVEHIST=2000
setopt extended_history share_history hist_ignore_space hist_ignore_all_dups

# Au démarrage, retire du fichier les commandes de plus de 2 jours.
# Chaque entrée est horodatée (« : 1700000000:0;commande ») grâce à extended_history.
# Cas limite accepté : une ligne de suite de commande multi-ligne suit le sort
# de la ligne horodatée qui la précède.
if [[ -s "$HISTFILE" ]]; then
  zmodload zsh/datetime
  awk -v limite=$((EPOCHSECONDS - 2 * 86400)) '
    /^: [0-9]+:[0-9]+;/ { split($2, t, ":"); garder = (t[1] >= limite) }
    garder
  ' "$HISTFILE" >"$HISTFILE.tmp" && mv -f "$HISTFILE.tmp" "$HISTFILE"
fi

# --- Complétion (cache hors du dépôt) ---
for profile in ${(z)NIX_PROFILES}; do
  fpath+=("$profile/share/zsh/site-functions" "$profile/share/zsh/vendor-completions")
done
zcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$zcache"
autoload -Uz compinit
compinit -d "$zcache/zcompdump"
unset zcache profile

# Menu de complétion navigable aux flèches, en couleur.
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# --- Plugins installés par Nix ---
zsh_plugin() {
  local profile
  for profile in ${(z)NIX_PROFILES}; do
    [[ -r "$profile/share/$1" ]] && { source "$profile/share/$1"; return; }
  done
}
zsh_plugin zsh-autosuggestions/zsh-autosuggestions.zsh
zsh_plugin zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
unfunction zsh_plugin

command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# --- Prompt ---
# À gauche : dossier courant, flèche verte (ou rouge si la commande a échoué).
PROMPT='%F{blue}%~%f %(?.%F{green}.%F{red})❯%f '

# À droite, dans un dépôt git : branche, puis ● rouge (modifs non indexées)
# et ● jaune (modifs indexées, prêtes à commiter). vcs_info est intégré à zsh.
autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr ' %F{red}●%f'
zstyle ':vcs_info:git:*' stagedstr ' %F{yellow}●%f'
zstyle ':vcs_info:git:*' formats '%F{magenta}⎇ %b%f%u%c'
zstyle ':vcs_info:git:*' actionformats '%F{magenta}⎇ %b%f %F{red}(%a)%f%u%c'
precmd_functions+=(vcs_info)
setopt prompt_subst
RPROMPT='${vcs_info_msg_0_}'

# --- Couleurs et alias ---
export CLICOLOR=1 # ls en couleur sur macOS
alias ls='ls --color=auto'
alias clean='clear'
