# Apps de la suite Craft (getartcraft.com), empaquetées sans leur lanceur.
#
# Chaque app donne un paquet avec :
#   - l'app graphique dans Applications/ (nix-darwin la range dans /Applications/Nix Apps) ;
#   - son outil en ligne de commande dans bin/ (ex. `wordcraft-cli`, qui sert aussi de serveur MCP).
#
# Versions et empreintes : sources.json, généré par scripts/maj-craft.sh à partir du
# catalogue officiel signé. Ne pas le modifier à la main.
{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
  unzip,
}:
let
  sources = lib.importJSON ./sources.json;

  mkCraft =
    id: s:
    stdenvNoCC.mkDerivation {
      pname = id;
      inherit (s) version;

      src = fetchurl { inherit (s.app) url sha256; };
      cli = fetchurl { inherit (s.cli) url sha256; };

      nativeBuildInputs = [
        undmg
        unzip
      ];
      sourceRoot = ".";
      unpackPhase = ''
        undmg "$src"
        unzip -q "$cli"
      '';

      installPhase = ''
        mkdir -p "$out/Applications" "$out/bin"
        cp -R "${s.nom}.app" "$out/Applications/"
        cp "${id}-cli-${s.version}-macos-universal/${id}-cli" "$out/bin/"
      '';

      # Ne rien retoucher : la moindre modification casserait la signature Apple.
      dontFixup = true;

      meta = {
        inherit (s) description;
        homepage = "https://getartcraft.com/apps/${id}";
        license = with lib.licenses; [
          mit
          asl20
        ];
        platforms = lib.platforms.darwin;
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      };
    };
in
lib.mapAttrs mkCraft sources
