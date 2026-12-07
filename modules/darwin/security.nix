# Durcissement de macOS.
# FileVault n'est pas déclaratif : l'activer pendant l'installation de macOS.
{ ... }:
{
  # sudo avec Touch ID (pour le compte admin, qui doit enregistrer ses empreintes).
  # Le compte standard n'a pas sudo : c'est voulu.
  security.pam.services.sudo_local.touchIdAuth = true;

  # Pare-feu applicatif, invisible aux scans (pas de réponse au ping).
  # Les apps téléchargées doivent être autorisées une par une à recevoir des connexions.
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
    blockAllIncoming = false;
    allowSigned = true; # services intégrés à macOS
    allowSignedApp = false; # apps tierces : demander à chaque fois
  };

  # Pas de connexion SSH entrante sur ce poste.
  services.openssh.enable = false;

  system.defaults = {
    loginwindow = {
      GuestEnabled = false;
      SHOWFULLNAME = true; # demande le nom d'utilisateur, ne liste pas les comptes
      DisableConsoleAccess = true; # bloque la connexion en console (">console")
    };

    # Mot de passe immédiat à la sortie de veille / économiseur d'écran.
    screensaver.askForPassword = true;
    screensaver.askForPasswordDelay = 0;

    # Avertissement avant d'ouvrir une app téléchargée (Gatekeeper).
    LaunchServices.LSQuarantine = true;

    # Mises à jour de sécurité automatiques (XProtect, correctifs rapides).
    # Les mises à jour majeures de macOS restent manuelles.
    CustomSystemPreferences."com.apple.SoftwareUpdate" = {
      AutomaticCheckEnabled = true;
      AutomaticDownload = 1;
      CriticalUpdateInstall = 1;
      ConfigDataInstall = 1;
    };

    # Pas de publicité ciblée Apple.
    CustomUserPreferences."com.apple.AdLib".allowApplePersonalizedAdvertising = false;

    # Récepteur AirPlay coupé : il écoute sur le réseau (ports 5000 et 7000).
    # AirDrop (envoi de fichiers depuis l'iPhone) n'est pas concerné.
    # La faute de frappe « Reciever » est celle d'Apple.
    CustomUserPreferences."com.apple.controlcenter".AirplayRecieverEnabled = false;
  };

  # Homebrew n'envoie pas de statistiques d'usage.
  environment.variables.HOMEBREW_NO_ANALYTICS = "1";
}
