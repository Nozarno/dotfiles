# Environnement utilisateur, identique sur macOS, NixOS et Linux.
{ config, lib, ... }:
let
  # Le dépôt doit être cloné dans ~/dotfiles sur toutes les machines.
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  outOfStore = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  # config/<nom>/.config/<nom>  →  ~/.config/<nom>
  # Même arborescence que stow : `stow -d config -t ~ <nom>` donne le même résultat sans Nix.
  linkConfig = name: { source = outOfStore "config/${name}/.config/${name}"; };
in
{
  imports = [ ./packages.nix ];

  programs.home-manager.enable = true;
  home.stateVersion = "26.05";

  xdg.enable = true;

  # Ajouter un outil : créer config/<nom>/.config/<nom>/ et ajouter "<nom>" ici.
  xdg.configFile = lib.genAttrs [
    "zsh"
    "git"
    "zed"
  ] linkConfig;

  # Fichiers à la racine de ~ (rares).
  home.file.".zshenv".source = outOfStore "config/zsh/.zshenv";
  # Config SSH partagée : clés fournies par l'agent Bitwarden. Hôtes privés : ~/.ssh/config.local.
  home.file.".ssh/config".source = outOfStore "config/ssh/.ssh/config";
}
