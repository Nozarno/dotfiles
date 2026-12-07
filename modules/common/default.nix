# Réglages système communs à macOS (nix-darwin) et NixOS.
{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Seuls root et les admins peuvent ajouter des caches binaires ou des clés de confiance.
    trusted-users = [ "root" ];
  };

  # Déduplication périodique du store (plus sûr qu'auto-optimise-store sur macOS).
  nix.optimise.automatic = true;

  # zsh comme shell système. La complétion est initialisée dans config/zsh
  # (le cache est rangé dans ~/.cache et ne pollue plus le dépôt).
  programs.zsh.enable = true;
  programs.zsh.enableCompletion = false;
  environment.pathsToLink = [ "/share/zsh" ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.symbols-only
  ];
}
