{
  description = "Dotfiles de nozarno : macOS (nix-darwin), NixOS et Linux (home-manager)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      # Compte standard de tous les jours (sans droits admin).
      username = "nozarno";
      # Compte administrateur, utilisé seulement pour sudo, Homebrew et les rebuilds (macOS).
      adminUser = "admin";

      # Rend disponible pkgs.unstable.<paquet> pour les versions récentes.
      overlays = [
        (final: _prev: {
          unstable = import nixpkgs-unstable {
            inherit (final.stdenv.hostPlatform) system;
            config.allowUnfree = true;
          };
          # Apps Craft (pkgs/craft) : pkgs.craft.wordcraft, pkgs.craft.pdfcraft…
          craft = final.callPackage ./pkgs/craft { };
        })
      ];

      # Arguments disponibles dans tous les modules (système et home-manager).
      specialArgs = {
        inherit
          self
          inputs
          username
          adminUser
          ;
      };

      # Home-manager intégré au système (macOS et NixOS).
      homeManagerModule = {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        # Un vrai fichier ou dossier déjà présent à la place d'un lien (ex. ~/.config/zed
        # créé par l'app avant la première activation) est renommé en
        # <nom>.avant-home-manager au lieu de bloquer l'activation.
        home-manager.backupFileExtension = "avant-home-manager";
        home-manager.extraSpecialArgs = specialArgs;
        home-manager.users.${username} = import ./modules/home;
      };

      # --- Constructeurs, un par type de machine ---

      mkDarwin =
        { host, system }:
        nix-darwin.lib.darwinSystem {
          inherit specialArgs;
          modules = [
            {
              nixpkgs.hostPlatform = system;
              nixpkgs.overlays = overlays;
            }
            ./modules/common
            ./modules/darwin
            host
            home-manager.darwinModules.home-manager
            homeManagerModule
          ];
        };

      mkNixos =
        { host, system }:
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            {
              nixpkgs.hostPlatform = system;
              nixpkgs.overlays = overlays;
            }
            ./modules/common
            ./modules/nixos
            host
            home-manager.nixosModules.home-manager
            homeManagerModule
          ];
        };

      # Linux sans NixOS (Ubuntu, Arch…) : home-manager seul.
      mkHome =
        { system }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system overlays;
            config.allowUnfree = true;
          };
          extraSpecialArgs = specialArgs;
          modules = [
            ./modules/home
            {
              home.username = username;
              home.homeDirectory = "/home/${username}";
            }
          ];
        };
    in
    {
      # Le nom correspond au LocalHostName : `darwin-rebuild switch --flake .` suffit.
      darwinConfigurations.NozaBook = mkDarwin {
        host = ./hosts/nozabook.nix;
        system = "aarch64-darwin";
      };

      # Exemple : nixosConfigurations.<nom> = mkNixos { host = ./hosts/<nom>; system = "x86_64-linux"; };
      nixosConfigurations = { };

      # Exemple : homeConfigurations."nozarno@<pc>" = mkHome { system = "x86_64-linux"; };
      homeConfigurations = { };

      # Environnements de dev par projet : `nix flake init -t ~/dotfiles#rust`, puis `direnv allow`.
      templates = {
        rust = {
          path = ./templates/rust;
          description = "Projet Rust (rustc, cargo, clippy, rust-analyzer)";
        };
        python = {
          path = ./templates/python;
          description = "Projet Python (python3, pytest, ruff)";
        };
        php = {
          path = ./templates/php;
          description = "Projet PHP (php, composer)";
        };
        web = {
          path = ./templates/web;
          description = "Projet web (nodejs, stylelint, FigCraft sur macOS)";
        };
        ia = {
          path = ./templates/ia;
          description = "IA locale avec Ollama, modèles rangés dans le projet";
        };
        video = {
          path = ./templates/video;
          description = "Projet vidéo : ffmpeg, dossiers médias/cache/exports, DaVinci configuré par script";
        };
      };

      # Apps Craft, aussi installables à la main : `nix run ~/dotfiles#wordcraft`.
      # (filterAttrs retire les fonctions `override` ajoutées par callPackage.)
      packages.aarch64-darwin = nixpkgs.lib.filterAttrs (_: nixpkgs.lib.isDerivation) (
        nixpkgs.legacyPackages.aarch64-darwin.callPackage ./pkgs/craft { }
      );

      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt;
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
    };
}
