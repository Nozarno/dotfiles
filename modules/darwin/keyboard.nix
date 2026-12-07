# Clavier : Verr. Maj → Échap sur tous les claviers,
# Ctrl ↔ Fn uniquement sur le clavier intégré du Mac.
#
# system.keyboard de nix-darwin applique ses remappages à TOUS les claviers :
# inverser Ctrl et Fn casserait le Ctrl du MX Keys, dont la touche Fn est gérée
# par le clavier lui-même. On pilote donc hidutil directement, à chaque connexion.
{ pkgs, ... }:
let
  # Codes HID : (page << 32) | usage
  capsLock = 30064771129; # 0x700000039
  escape = 30064771113; # 0x700000029
  leftCtrl = 30064771296; # 0x7000000E0
  fn = 1095216660483; # 0xFF00000003, touche Fn / Globe d'Apple

  remap = src: dst: {
    HIDKeyboardModifierMappingSrc = src;
    HIDKeyboardModifierMappingDst = dst;
  };
  mapping = remaps: builtins.toJSON { UserKeyMapping = remaps; };

  tousLesClaviers = mapping [ (remap capsLock escape) ];
  clavierIntegre = mapping [
    (remap capsLock escape)
    (remap leftCtrl fn)
    (remap fn leftCtrl)
  ];

  # Sur Apple Silicon, le clavier intégré n'a pas de VendorID : on le reconnaît à son nom.
  selectionIntegre = builtins.toJSON {
    Product = "Apple Internal Keyboard / Trackpad";
    PrimaryUsagePage = 1;
    PrimaryUsage = 6;
  };

  script = pkgs.writeShellScript "keyboard-mapping" ''
    /usr/bin/hidutil property --set '${tousLesClaviers}' >/dev/null
    /usr/bin/hidutil property --matching '${selectionIntegre}' --set '${clavierIntegre}' >/dev/null
  '';
in
{
  launchd.user.agents.keyboard-mapping.serviceConfig = {
    ProgramArguments = [ "${script}" ];
    RunAtLoad = true;
  };
}
