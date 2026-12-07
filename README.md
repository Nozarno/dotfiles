# dotfiles

Configuration de mes machines : macOS avec nix-darwin, NixOS, et Linux avec home-manager.

## Principe

- **Nix** décide de ce qui est installé et de l'emplacement des liens.
- **`config/`** contient les fichiers de config dans leur format natif (`.zshrc`, `config.el`…).
  Ils sont liés hors du store : une modification est prise en compte immédiatement, sans rebuild.
- `config/` suit l'arborescence de **stow**. Sur une machine sans Nix :
  `stow -d ~/dotfiles/config -t ~ zsh git`.

## Structure

```
flake.nix            point d'entrée : une sortie par machine
hosts/               ce qui est propre à une machine (nom, matériel, stateVersion)
modules/common/      commun macOS + NixOS (réglages Nix, zsh, polices)
modules/darwin/      macOS : préférences, sécurité, Homebrew
modules/nixos/       NixOS : utilisateur, réseau, locale
modules/home/        environnement utilisateur partagé partout (paquets CLI, liens)
config/<outil>/      fichiers de config, organisés comme des paquets stow
scripts/             installation et mise à jour
```

## Installation

Le dépôt doit être cloné dans `~/dotfiles`.

| Machine | Première fois | Ensuite |
|---|---|---|
| Mac | `bash scripts/bootstrap.sh` | `sudo darwin-rebuild switch --flake ~/dotfiles` |
| NixOS | `sudo nixos-rebuild switch --flake ~/dotfiles#<nom>` | idem |
| Linux + Nix | `nix run home-manager -- switch --flake ~/dotfiles#nozarno@<pc>` | `home-manager switch --flake …` |

Mise à jour de toutes les entrées : `scripts/update.sh`.

## Ajouter…

- **un outil** : créer `config/<nom>/.config/<nom>/`, puis ajouter `"<nom>"` dans `modules/home/default.nix`.
- **une machine NixOS** : créer `hosts/<nom>/default.nix` (importe `hardware-configuration.nix`, définit
  le boot et `system.stateVersion`), puis ajouter `nixosConfigurations.<nom>` dans `flake.nix`.
- **une identité git pro** : créer `~/.config/git/work` (ignoré par git) avec une section `[user]`.
  Elle s'applique aux dépôts situés dans `~/work/`.

## Sécurité

Ce dépôt est public :
- aucun secret, aucune clé, aucun email personnel ;
- `gitleaks git` avant chaque push ;
- les secrets futurs passeront par sops-nix ou agenix (chiffrés).

## Crédits

Inspiré de [elliottminns/dotfiles](https://github.com/elliottminns/dotfiles).
