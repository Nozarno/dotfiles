# Paquets Nix propres à macOS. Les outils CLI partagés sont dans modules/home/packages.nix.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    anki-bin
    unstable.qbittorrent

    # Suite Craft du quotidien, à la place d'Office (voir pkgs/craft).
    # Les autres apps Craft s'activent par projet.
    craft.wordcraft # traitement de texte (Word)
    craft.gridcraft # tableur (Excel)
    craft.deckcraft # présentations (PowerPoint)
    craft.pdfcraft # PDF (Acrobat)
  ];
}
