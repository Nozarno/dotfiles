# Applications macOS via Homebrew, gérées de façon déclarative.
# Ce qui n'est pas listé ici est désinstallé à chaque `darwin-rebuild switch`.
# Homebrew lui-même doit être installé avant (voir scripts/bootstrap.sh).
#
# Homebrew appartient au compte admin : lui seul peut installer dans /Applications
# et lancer les installateurs .pkg qui demandent sudo. Le compte standard utilise
# les apps mais ne lance jamais `brew` lui-même.
#
# Apps du Mac App Store : listées ci-dessous, installées par `mas` avec
# l'identifiant Apple du compte STANDARD (pas par Homebrew, qui tourne sous admin
# et obligerait à se connecter à l'App Store côté admin). `mas install` exige root :
# il est lancé par root pendant l'activation, au nom du compte standard.
{
  adminUser,
  username,
  pkgs,
  lib,
  ...
}:
let
  # Identifiants : `mas search <nom>`. Ajouter une ligne l'installe à la prochaine
  # application ; en retirer une ne désinstalle pas l'app (à faire à la main).
  appStore = {

    "Cloudflare One Agent" = 6443476492; # à connecter en premier : Bitwarden en dépend
    "Bitwarden" = 1352778147;
    "Marker Toolbox" = 6446810965; # requis par CommandPost
    "NordVPN" = 905953485;
    "Things 3" = 904280696;
    "WhatsApp" = 310633997;
  };

  mas = "${pkgs.mas}/bin/mas";
  installerAppStore = builtins.concatStringsSep "\n" (
    builtins.attrValues (
      builtins.mapAttrs (nom: id: ''
        if ! grep -q "^ *${toString id} " <<<"$deja"; then
          echo "App Store : installation de ${nom}"
          if ! sortie="$(masUtilisateur install ${toString id} 2>&1)" \
            && ! sortie="$(masUtilisateur get ${toString id} 2>&1)"; then
            echo "  ⚠️  ${nom} non installée. Message de mas :" >&2
            echo "$sortie" | tail -n 3 | sed 's/^/      /' >&2
            echo "      Vérifiez la connexion à l'App Store (compte ${username}), ou installez-la une fois depuis l'App Store." >&2
          fi
        fi
      '') appStore
    )
  );
in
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

    casks = [
      # Système
      "alt-tab"

      #"logi-options+" # gestes et boutons de la MX Master 3, à la place de Logi Options+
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
      "commandpost" # Speed Editor ; dépend de Marker Toolbox (App Store), voir docs/commandpost.md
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
      "lm-studio-bionic"
    ];
  };

  # Installation à chaque application de la config, par root (mas l'exige) mais
  # dans la session et au nom du compte standard : SUDO_USER/SUDO_UID désignent
  # celui dont l'App Store est utilisé. Ne bloque jamais l'activation : une app
  # qui échoue est signalée avec le message de mas.
  system.activationScripts.postActivation.text = lib.mkAfter ''
    echo "Apps du Mac App Store (compte ${username})..."
    uid="$(id -u ${username})"
    gid="$(id -g ${username})"
    masUtilisateur() {
      launchctl asuser "$uid" env HOME=/Users/${username} USER=${username} \
        SUDO_USER=${username} SUDO_UID="$uid" SUDO_GID="$gid" ${mas} "$@"
    }
    deja="$(launchctl asuser "$uid" sudo -u ${username} ${mas} list 2>/dev/null || true)"
    ${installerAppStore}
  '';
}
