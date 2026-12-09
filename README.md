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
securite/            clé publique de signature des commits (vérifiée par root)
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
Faire un projet sans modèle, commandes Nix utiles : [docs/nix-a-la-main.md](docs/nix-a-la-main.md).

Gestion des fenêtres en mosaïque (non installée, à essayer) : [docs/gestion-des-fenetres.md](docs/gestion-des-fenetres.md).

## Comptes macOS

Deux comptes séparent les droits :

| Compte | Type | Rôle |
|---|---|---|
| `nozarno` | standard | travail quotidien, possède `~/dotfiles`, reçoit les préférences et home-manager |
| `admin` | administrateur | sudo, Homebrew (propriétaire de `/opt/homebrew`), rebuilds |

Le compte standard ne lance jamais `brew` ni `sudo` directement : il passe par
`su admin -c "…"` (fait automatiquement par les scripts).

**Commits signés** : `~/dotfiles` appartient au compte standard. Root n'applique
que sa propre copie (`/etc/nix-darwin`), dans laquelle il importe vos commits
seulement si le dernier est signé par votre clé (agent SSH de Bitwarden), après
relecture. Un
programme lancé sous le compte standard ne peut donc pas injecter de code
exécuté en root. Pas besoin de passer par GitHub ni d'ouvrir de session admin.
Mise en place : [securite/LISEZMOI.md](securite/LISEZMOI.md).
Détails : [docs/installation.md](docs/installation.md#au-quotidien).

## Installation

Réinstallation complète d'un Mac, de la sauvegarde à la vérification :
**[docs/installation.md](docs/installation.md)**.

| Script | Rôle |
|---|---|
| `scripts/sauvegarde.sh` | avant de formater : image chiffrée des clés SSH/GPG et inventaire des apps |
| `scripts/bootstrap.sh` | Mac neuf : Homebrew, Nix, clonage, première activation |
| `scripts/verifier.sh` | après installation : contrôle sécurité, comptes et liens (ne modifie rien) |
| `scripts/appliquer.sh` | importe vos commits signés de `~/dotfiles`, montre les changements, applique |
| `scripts/update.sh` | met à jour les entrées du flake, commite, applique, puis pousse |

La copie de travail doit être clonée dans `~/dotfiles`.

| Machine | Première fois | Ensuite |
|---|---|---|
| Mac | voir [docs/installation.md](docs/installation.md) | `/usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"` |
| NixOS | `sudo nixos-rebuild switch --flake ~/dotfiles#<nom>` | idem |
| Linux + Nix | `nix run home-manager -- switch --flake ~/dotfiles#nozarno@<pc>` | `home-manager switch --flake …` |

## Ajouter…

- **un outil** : créer `config/<nom>/.config/<nom>/`, puis ajouter `"<nom>"` dans `modules/home/default.nix`.
- **une machine NixOS** : créer `hosts/<nom>/default.nix` (importe `hardware-configuration.nix`, définit
  le boot et `system.stateVersion`), puis ajouter `nixosConfigurations.<nom>` dans `flake.nix`.
- **un autre compte git** (identité et clé SSH propres à un projet) : voir [docs/git.md](docs/git.md).

## Sécurité

Ce dépôt est public :
- aucun secret, aucune clé, aucun email personnel ;
- `gitleaks git` avant chaque push ;
- les secrets futurs passeront par sops-nix ou agenix (chiffrés).

## Crédits

Inspiré de [elliottminns/dotfiles](https://github.com/elliottminns/dotfiles).
