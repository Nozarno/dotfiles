# Durcissement de base de macOS.
# FileVault n'est pas déclaratif : l'activer pendant l'installation de macOS.
{ ... }:
{
  # sudo avec Touch ID (fonctionne aussi dans tmux).
  security.pam.services.sudo_local.touchIdAuth = true;

  # Pare-feu applicatif, invisible aux scans (pas de réponse au ping).
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
    blockAllIncoming = false;
  };

  system.defaults = {
    loginwindow.GuestEnabled = false;
    loginwindow.SHOWFULLNAME = true; # demande le nom d'utilisateur, ne liste pas les comptes

    # Mot de passe immédiat à la sortie de veille / économiseur d'écran.
    screensaver.askForPassword = true;
    screensaver.askForPasswordDelay = 0;

    # Avertit avant d'ouvrir une app téléchargée, et ne s'en souvient pas pendant la session.
    LaunchServices.LSQuarantine = true;
  };
}
