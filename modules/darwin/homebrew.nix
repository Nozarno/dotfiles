# Applications macOS via Homebrew, gérées de façon déclarative.
# Ce qui n'est pas listé ici est désinstallé à chaque `darwin-rebuild switch`.
# Homebrew lui-même doit être installé avant (voir scripts/bootstrap.sh).
#
# Homebrew appartient au compte admin : lui seul peut installer dans /Applications
# et lancer les installateurs .pkg qui demandent sudo. Le compte standard utilise
# les apps mais ne lance jamais `brew` lui-même.
{ adminUser, ... }:
{
  homebrew = {
    enable = true;
    user = adminUser;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap"; # désinstalle l'app ET ses données
    };

    # Taps tiers. Homebrew 6 refuse de les charger s'ils ne sont pas approuvés :
    # `trusted = true` les approuve proprement pendant l'activation.
    # Sécurité : un tap tiers peut exécuter du code à chaque activation.
    # Protégez le compte GitHub qui le publie (2FA par clé matérielle).
    taps = [
      {
        name = "nozarno/tap";
        trusted = true;
      }
    ];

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
      "onlyoffice" # bureautique de secours si un document Craft s'affiche mal

      # Création et médias
      "obs"
      "figma"
      "affinity"
      "vlc"
      "nozarno/tap/davinci-resolve-studio"
      "commandpost" # Speed Editor ; dépend de Marker Toolbox (masApps), voir docs/commandpost.md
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
      "Marker Toolbox" = 6446810965; # requis par CommandPost
      "NordVPN" = 905953485;
      "Things 3" = 904280696;
      "WhatsApp" = 310633997;
    };
  };
}
