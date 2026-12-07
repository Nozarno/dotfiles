# Config zsh interactive, portable macOS / Linux. Aucun chemin du store Nix en dur.

# --- PATH ---
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
typeset -U path fpath
path=("$HOME/.local/bin" $path)

# --- Historique (hors du dépôt) ---
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE:h}"
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_ignore_space hist_ignore_all_dups

# --- Complétion (cache hors du dépôt) ---
for profile in ${(z)NIX_PROFILES}; do
  fpath+=("$profile/share/zsh/site-functions" "$profile/share/zsh/vendor-completions")
done
zcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$zcache"
autoload -Uz compinit
compinit -d "$zcache/zcompdump"
unset zcache profile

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
PROMPT='%F{blue}%~%f %(?.%F{green}.%F{red})❯%f '

# --- Alias ---
alias ls='ls --color=auto'
alias clean='clear'
