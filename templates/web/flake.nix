{
  description = "Projet web (HTML, CSS, JavaScript)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  # Apps Craft empaquetées dans les dotfiles (FigCraft, sur macOS).
  inputs.dotfiles.url = "github:Nozarno/dotfiles";

  outputs =
    { nixpkgs, dotfiles, ... }:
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
          packages =
            with pkgs;
            [
              nodejs
              stylelint
            ]
            # FigCraft (maquettes d'interface) : `figcraft` ouvre l'app, `figcraft-cli` sert d'outil et de serveur MCP.
            ++ lib.optionals stdenv.isDarwin (
              let
                figcraft = dotfiles.packages.${stdenv.hostPlatform.system}.figcraft;
              in
              [
                figcraft
                (writeShellScriptBin "figcraft" ''open "${figcraft}/Applications/FigCraft.app" --args "$@"'')
              ]
            );
        };
      });
    };
}
