# Applications macOS via Homebrew, gérées de façon déclarative.
# Ce qui n'est pas listé ici est désinstallé à chaque `darwin-rebuild switch`.
# Homebrew lui-même doit être installé avant (voir scripts/bootstrap.sh).
#
# Homebrew appartient au compte admin : lui seul peut installer dans /Applications
# et lancer les installateurs .pkg qui demandent sudo. Le compte standard utilise
# les apps mais ne lance jamais `brew` lui-même.
{ adminUser, lib, ... }:
let
  user = adminUser;
  home = "/Users/${adminUser}";

  # Taps tiers, sous la forme "utilisateur/nom".
  # Sécurité : un tap tiers peut exécuter du code à chaque activation.
  # Protégez le compte GitHub qui le publie (2FA par clé matérielle).
  taps = [ "nozarno/tap" ];
in
{
  homebrew = {
    enable = true;
    inherit user;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap"; # désinstalle l'app ET ses données
    };

    inherit taps;

    brews = [ "mas" ];

    casks = [
      # Système
      "alt-tab"
      "mac-mouse-fix" # gestes et boutons de la MX Master 3, à la place de Logi Options+
      "cloudflare-warp"
      "the-unarchiver"

      # Navigateurs
      "brave-browser"
      "google-chrome"
      "tor-browser"

      # Communication
      "discord"
      "signal"

      # Productivité
      "obsidian"
      "calibre"

      # Création et médias
      "obs"
      "figma"
      "affinity"
      "vlc"
      "nozarno/tap/davinci-resolve-studio"
      "commandpost"
      "downie"

      # Accès distant, temporaire, pour dépanner : installe des services root.
      # Retirer la ligne le désinstalle entièrement au rebuild suivant.
      "teamviewer"

      # Cloud
      "nextcloud"
      "google-drive"

      # Développement
      "zed"
      "claude-code"

      # Web : analyse de sites
      "screaming-frog-seo-spider"

      # IA
      "claude"
      "google-gemini"
      "superwhisper"
    ];

    # Identifiants : `mas search <nom>`.
    # mas tourne sous le compte admin : celui-ci doit être connecté à l'App Store.
    masApps = {
      "Bitwarden" = 1352778147;
      "Marker Toolbox" = 6446810965;
      "NordVPN" = 905953485;
      "Things 3" = 904280696;
      "WhatsApp" = 310633997;
    };
  };

  # Homebrew refuse de charger un tap non approuvé (`brew trust`).
  # Le fichier d'approbation dépend de XDG_CONFIG_HOME, on approuve donc
  # dans les deux emplacements, avant le `brew bundle` de nix-darwin.
  system.activationScripts.preActivation.text = ''
    if [ -x /opt/homebrew/bin/brew ]; then
      echo >&2 "Homebrew : approbation des taps tiers..."
      for xdg in "" "${home}/.config"; do
        sudo -H -u ${user} env HOME=${home} XDG_CONFIG_HOME="$xdg" HOMEBREW_NO_AUTO_UPDATE=1 \
          /opt/homebrew/bin/brew trust --quiet --tap ${lib.escapeShellArgs taps} \
          || echo >&2 "warning: brew trust a échoué (XDG_CONFIG_HOME='$xdg')"
      done
    else
      echo >&2 "warning: Homebrew introuvable, installez-le d'abord (scripts/bootstrap.sh)"
    fi
  '';
}
