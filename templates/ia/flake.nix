{
  description = "Expérience d'IA locale avec Ollama";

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
            ollama
            (python3.withPackages (ps: [ ps.ollama ]))
          ];

          shellHook = ''
            # Les modèles restent dans le projet : supprimer le dossier supprime tout.
            export OLLAMA_MODELS="$PWD/.ollama/models"
            # Serveur accessible uniquement depuis cette machine.
            export OLLAMA_HOST="127.0.0.1:11434"
          '';
        };
      });
    };
}
