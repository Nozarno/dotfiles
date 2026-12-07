# Outils en ligne de commande, installés pour l'utilisateur sur toutes les machines.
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

      # Doom Emacs
      fontconfig
      pandoc

      # Nix
      nil
      nixfmt

      # Rust
      rustc
      cargo
      rust-analyzer

      # Python
      python3
      python3Packages.pytest

      # PHP
      php
      phpPackages.composer

      # Web
      js-beautify
      stylelint
    ]
    ++ lib.optionals stdenv.isLinux [
      wl-clipboard
    ];
}
