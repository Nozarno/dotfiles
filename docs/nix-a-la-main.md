# Faire ses projets Nix à la main

Ce guide explique comment créer, modifier et entretenir un environnement de
projet **sans modèle**. Les modèles de `templates/` ne sont que des exemples de
ce qui suit.

## Les idées en 30 secondes

| Mot | Ce que c'est |
|---|---|
| **nixpkgs** | le catalogue de paquets (plus de 100 000) |
| **flake** (`flake.nix`) | le fichier qui décrit ce dont le projet a besoin |
| **devShell** | l'environnement du projet : les outils disponibles dans le dossier |
| **`flake.lock`** | les versions exactes utilisées, à commiter : le projet reste identique dans un an |
| **direnv** | charge le devShell en entrant dans le dossier, le retire en sortant |
| **le store** (`/nix/store`) | où tout est installé, en lecture seule, partagé entre projets |

## 1. Trouver un paquet

```sh
nix search nixpkgs ffmpeg          # cherche dans le catalogue
```

Ou dans le navigateur : <https://search.nixos.org/packages>. Le nom à utiliser
est celui de la colonne « Name » (ex. `mkvtoolnix-cli`).

**Disponible sur Mac ?** Tous les paquets ne le sont pas :

```sh
nix eval nixpkgs#ffmpeg.meta.platforms --apply 'p: builtins.elem "aarch64-darwin" p'
```

## 2. Essayer sans rien installer

```sh
nix shell nixpkgs#ffmpeg nixpkgs#mediainfo   # un shell avec ces outils ; `exit` pour sortir
nix run nixpkgs#cowsay -- bonjour            # lance un programme une fois
```

Rien n'est installé durablement : c'est idéal pour tester avant d'ajouter.

## 3. Créer un projet de zéro

```sh
mkdir mon-projet && cd mon-projet
git init
```

Créez `flake.nix` :

```nix
{
  description = "Mon projet";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.aarch64-darwin; # Mac Apple silicon
    in
    {
      devShells.aarch64-darwin.default = pkgs.mkShell {
        packages = with pkgs; [
          ffmpeg
          python3
        ];
      };
    };
}
```

Puis :

```sh
git add flake.nix                  # IMPORTANT : un flake ne voit que les fichiers suivis par git
nix develop                        # entre dans l'environnement (crée flake.lock)
```

> **Piège n°1** : « error: path '…/flake.nix' does not exist » ou un fichier
> ignoré → vous avez oublié `git add`. Pas besoin de commiter, juste d'ajouter.

### Le charger automatiquement avec direnv

```sh
echo "use flake" > .envrc
direnv allow                       # à refaire si .envrc change (sécurité)
```

Désormais, `cd mon-projet` charge les outils, `cd ..` les retire.

### Partir d'un modèle quand même

```sh
nix flake init -t ~/dotfiles#python    # copie un modèle dans le dossier courant
nix flake show ~/dotfiles              # liste les modèles disponibles
```

## 4. Modifier l'environnement

Tout se passe dans `pkgs.mkShell { … }`. Après une modification, direnv
recharge tout seul (sinon : `direnv reload`, ou ressortez de `nix develop`).

**Ajouter un outil** : ajoutez son nom dans `packages`.

**Variables d'environnement et commandes au démarrage** :

```nix
pkgs.mkShell {
  packages = [ pkgs.nodejs ];
  MA_VARIABLE = "valeur";            # variable simple
  shellHook = ''
    export DONNEES="$PWD/donnees"    # $PWD = dossier du projet
    echo "Environnement prêt"
  '';
}
```

**Créer sa propre commande** :

```nix
packages = [
  (pkgs.writeShellScriptBin "bonjour" ''
    echo "Bonjour depuis $PWD"
  '')
];
```

**Python avec des bibliothèques** :

```nix
packages = [
  (pkgs.python3.withPackages (ps: [ ps.requests ps.pandas ]))
];
```

**Mac et Linux dans le même fichier** : voir les modèles de `templates/`
(fonction `forAllSystems`).

## 5. Mettre à jour

```sh
nix flake update                   # toutes les entrées (nouvelles versions de nixpkgs)
nix flake update nixpkgs           # seulement nixpkgs
git diff flake.lock                # voir ce qui a changé
```

Si quelque chose casse : `git checkout flake.lock` revient aux versions d'avant.

## 6. Inspecter et comprendre

| Commande | Effet |
|---|---|
| `nix flake show` | ce que le flake fournit (devShells, paquets, modèles) |
| `nix flake metadata` | les entrées et leurs versions verrouillées |
| `nix flake check` | vérifie que le flake est valide |
| `nix eval nixpkgs#ffmpeg.version` | version d'un paquet |
| `nix why-depends --derivation nixpkgs#ffmpeg nixpkgs#x264` | pourquoi un paquet en tire un autre |
| `nix repl` puis `:lf .` | explorer le flake de façon interactive (`:q` pour sortir) |
| `nix fmt` | met en forme les fichiers `.nix` (dans ~/dotfiles) |

## 7. Libérer de la place

Un projet garde ses outils tant que son dossier `.direnv/` existe (direnv les
protège du nettoyage).

```sh
rm -rf mon-projet                  # ou seulement mon-projet/.direnv
nix store gc --dry-run             # combien serait supprimé
nix store gc                       # supprime tout ce qu'aucun projet n'utilise
du -sh /nix/store                  # taille totale
```

Le système nettoie aussi tout seul chaque semaine (config `nix.gc`).

## 8. En cas de problème

| Symptôme | Solution |
|---|---|
| fichier « does not exist » | `git add` le fichier |
| `direnv: error .envrc is blocked` | `direnv allow` |
| « attribute 'xyz' missing » | mauvais nom de paquet : `nix search nixpkgs xyz` |
| paquet « not available on aarch64-darwin » | il n'existe pas sur Mac : chercher une alternative ou Homebrew |
| « unfree license » | logiciel non libre : `NIXPKGS_ALLOW_UNFREE=1 nix develop --impure` |
| environnement pas à jour | `direnv reload` |
| message d'erreur incompréhensible | relancer avec `--show-trace` |

## Aide-mémoire

```sh
nix search nixpkgs <nom>           # trouver
nix shell nixpkgs#<nom>            # essayer
git add flake.nix && nix develop   # entrer dans le projet
echo "use flake" > .envrc && direnv allow
nix flake update                   # mettre à jour
nix store gc                       # nettoyer
```

Pour aller plus loin : <https://nix.dev> (tutoriels officiels) et
<https://zero-to-nix.com> (introduction aux flakes).
