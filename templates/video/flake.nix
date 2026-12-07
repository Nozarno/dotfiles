{
  description = "Projet vidéo : outils, dossiers rangés et DaVinci Resolve configuré par script";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" "aarch64-linux" ] (
          system: f nixpkgs.legacyPackages.${system}
        );
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            ffmpeg # conversion, extraction audio, proxies à la main
            mkvtoolnix-cli # assembler et découper des .mkv
            mediainfo # inspecter un fichier (codec, cadence, durée)
            python3 # pour le script DaVinci
            # audacity     # décommentez pour l'avoir dans ce projet
            # yt-dlp

            # `davinci` : crée ou ouvre le projet DaVinci et applique davinci.toml.
            (writeShellScriptBin "davinci" ''exec python3 -I "$PROJET_VIDEO/outils/davinci.py" "$@"'')
            # `nettoyer` : vide cache/ et proxies/ (les médias et exports sont gardés).
            (writeShellScriptBin "nettoyer" ''exec bash "$PROJET_VIDEO/outils/nettoyer.sh"'')
          ];

          shellHook = ''
            export PROJET_VIDEO="$PWD"
            # API de script de DaVinci Resolve Studio (macOS).
            export RESOLVE_SCRIPT_API="/Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/Scripting"
            export RESOLVE_SCRIPT_LIB="/Applications/DaVinci Resolve/DaVinci Resolve.app/Contents/Libraries/Fusion/fusionscript.so"
          '';
        };
      });
    };
}
