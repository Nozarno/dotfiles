# Préférences macOS (équivalent déclaratif de `defaults write`).
{ ... }:
{
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };

  system.defaults = {
    finder = {
      AppleShowAllFiles = true;
      ShowPathbar = true;
      FXPreferredViewStyle = "Nlsv"; # Nlsv liste, icnv icônes, clmv colonnes, Flwv galerie
    };

    dock = {
      autohide = true;
      autohide-delay = 0.15;
      autohide-time-modifier = 0.1;
      orientation = "right";
      tilesize = 48;
      magnification = true;
      largesize = 128;
      show-recents = false;
      mru-spaces = false;
      appswitcher-all-displays = true;
      persistent-apps = [
        "/Applications/Brave Browser.app"
        "/System/Applications/Utilities/Terminal.app"
        "/System/Applications/System Settings.app"
      ];
    };

    NSGlobalDomain = {
      AppleInterfaceStyleSwitchesAutomatically = true;
      AppleShowAllExtensions = true;
      AppleICUForce24HourTime = true;
      AppleMeasurementUnits = "Centimeters";
      AppleTemperatureUnit = "Celsius";

      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSDocumentSaveNewDocumentsToCloud = false;

      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 14;
      KeyRepeat = 1;
    };

    universalaccess.mouseDriverCursorSize = 2.0;
  };
}
