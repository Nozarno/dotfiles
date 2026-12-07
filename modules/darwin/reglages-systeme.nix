# Réglages Système de macOS (Finder, Dock, saisie…), équivalent déclaratif de `defaults write`.
# Le clavier est dans keyboard.nix.
{ ... }:
{
  system.defaults = {
    # --- Finder ---
    finder = {
      AppleShowAllFiles = true; # affiche les fichiers cachés (ceux qui commencent par un point)
      ShowPathbar = true; # barre du chemin en bas des fenêtres (Macintosh HD › Utilisateurs › …)
      FXPreferredViewStyle = "Nlsv"; # vue par défaut : Nlsv liste, icnv icônes, clmv colonnes, Flwv galerie
    };

    # --- Dock ---
    dock = {
      autohide = true; # le Dock se cache et réapparaît quand la souris touche le bord
      autohide-delay = 0.15; # délai (secondes) avant qu'il réapparaisse
      autohide-time-modifier = 0.1; # durée (secondes) de l'animation d'apparition
      orientation = "right"; # position à l'écran : "bottom", "left" ou "right"
      tilesize = 48; # taille des icônes (pixels)
      magnification = true; # les icônes grossissent au survol
      largesize = 128; # taille des icônes grossies (pixels)
      show-recents = false; # pas de section « apps récentes » dans le Dock
      mru-spaces = false; # macOS ne réordonne pas les Bureaux selon leur utilisation
      appswitcher-all-displays = true; # Cmd+Tab s'affiche sur tous les écrans
      # Apps épinglées dans le Dock, dans cet ordre
      persistent-apps = [
        "/Applications/Brave Browser.app"
        "/System/Applications/Utilities/Terminal.app"
        "/System/Applications/System Settings.app"
      ];
    };

    # --- Réglages généraux (toutes les apps) ---
    NSGlobalDomain = {
      AppleInterfaceStyleSwitchesAutomatically = true; # thème clair le jour, sombre la nuit
      AppleShowAllExtensions = true; # affiche toujours l'extension des fichiers (.pdf, .app…)
      AppleICUForce24HourTime = true; # heure au format 24 h
      AppleMeasurementUnits = "Centimeters"; # unités de mesure métriques
      AppleTemperatureUnit = "Celsius"; # températures en degrés Celsius

      # Saisie de texte : macOS ne modifie pas ce que vous tapez
      NSAutomaticSpellingCorrectionEnabled = false; # pas de correction orthographique automatique
      NSAutomaticCapitalizationEnabled = false; # pas de majuscule automatique en début de phrase
      NSAutomaticPeriodSubstitutionEnabled = false; # deux espaces ne deviennent pas un point
      NSDocumentSaveNewDocumentsToCloud = false; # « Enregistrer » propose le disque, pas iCloud

      # Répétition des touches (utile pour se déplacer vite dans un éditeur)
      ApplePressAndHoldEnabled = false; # touche maintenue = répétition, pas le menu des accents
      InitialKeyRepeat = 14; # délai avant que la répétition démarre (plus petit = plus rapide)
      KeyRepeat = 1; # vitesse de répétition (plus petit = plus rapide)
    };

    # --- Accessibilité ---
    universalaccess.mouseDriverCursorSize = 2.0; # pointeur de la souris deux fois plus grand
  };
}
