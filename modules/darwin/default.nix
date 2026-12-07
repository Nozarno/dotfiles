# Réglages communs à tous les Mac.
{ self, username, ... }:
{
  imports = [
    ./reglages-systeme.nix
    ./keyboard.nix
    ./security.nix
    ./homebrew.nix
    ./packages.nix
  ];

  # Compte standard : reçoit les préférences macOS (Dock, Finder…) et home-manager.
  # Le compte admin est créé à la main à l'installation de macOS (voir README).
  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  # Révision git du dépôt, visible avec `darwin-version`.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
    options = "--delete-older-than 30d";
  };
}
