# Outils en ligne de commande, installés pour l'utilisateur sur toutes les machines.
# Les langages (Rust, Python…) ne sont pas ici : chaque projet les déclare
# dans son propre flake (voir templates/), chargé par direnv.
{ pkgs, lib, ... }:
{
  home.packages =
    with pkgs;
    [
      # Base
      git
      git-lfs
      ripgrep
      fd
      zoxide
      aria2
      stow # secours pour les machines sans Nix

      # Sécurité : `gitleaks git` avant de pousser un dépôt public
      gitleaks

      # Zsh
      zsh-autosuggestions
      zsh-syntax-highlighting

      # Édition de ce dépôt
      nil
      nixfmt
    ]
    ++ lib.optionals stdenv.isLinux [
      wl-clipboard
    ];

  # Charge l'environnement d'un projet en entrant dans son dossier (.envrc).
  # nix-direnv met l'environnement en cache : pas de réévaluation à chaque `cd`.
  # Le hook zsh est dans config/zsh (home-manager ne gère pas zsh ici).
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
