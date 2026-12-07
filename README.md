# dotfiles

Configuration de mes machines : macOS avec nix-darwin, NixOS, et Linux avec home-manager.

## Principe

- **Nix** décide de ce qui est installé et de l'emplacement des liens.
- **`config/`** contient les fichiers de config dans leur format natif (`.zshrc`, `settings.json`…).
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
templates/           environnements par projet (Rust, Python, PHP, web, IA locale)
docs/                guides
scripts/             installation et mise à jour
```

## Environnements par projet

Aucun langage ni outil d'IA locale n'est installé globalement. Chaque projet déclare ses outils :

```sh
cd mon-projet
nix flake init -t ~/dotfiles#rust   # ou python, php, web, ia
direnv allow
```

Les outils sont chargés en entrant dans le dossier et retirés en sortant. Zed les détecte aussi.
Guide avec exemples : [docs/dev-par-projet.md](docs/dev-par-projet.md).

## Comptes macOS

Deux comptes séparent les droits :

| Compte | Type | Rôle |
|---|---|---|
| `nozarno` | standard | travail quotidien, possède `~/dotfiles`, reçoit les préférences et home-manager |
| `admin` | administrateur | sudo, Homebrew (propriétaire de `/opt/homebrew`), rebuilds |

Le compte standard ne lance jamais `brew` ni `sudo` directement : il passe par
`su admin -c "…"` (fait automatiquement par les scripts).

À l'installation de macOS :
1. Créer **`admin`** comme premier compte (administrateur) et activer **FileVault**.
2. Depuis `admin`, dans Réglages → Utilisateurs, créer **`nozarno`** en compte **standard**.
3. Se connecter en `nozarno`, télécharger et lancer `scripts/bootstrap.sh`.

## Installation

Le dépôt doit être cloné dans `~/dotfiles`.

| Machine | Première fois | Ensuite |
|---|---|---|
| Mac | `bash scripts/bootstrap.sh` (compte standard) | `scripts/update.sh`, ou `su admin -c "sudo darwin-rebuild switch --flake ~nozarno/dotfiles"` |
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
