# Paquets Nix propres à macOS. Les outils CLI partagés sont dans modules/home/packages.nix.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    anki-bin
    prowlarr
    unstable.qbittorrent
  ];
}
