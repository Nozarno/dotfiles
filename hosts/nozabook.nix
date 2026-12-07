# MacBook personnel (Apple Silicon).
# Ici uniquement ce qui est propre à cette machine.
{ ... }:
{
  networking.hostName = "NozaBook";
  networking.computerName = "NozaBook";
  networking.localHostName = "NozaBook";

  # Version de l'état nix-darwin à la première installation. Ne pas changer ensuite.
  system.stateVersion = 6;
}
