# Environnements par projet

Rien n'est installé « au cas où » sur le système. Chaque projet déclare ses outils
dans un `flake.nix`, et **direnv** les charge en entrant dans le dossier, puis les
retire en sortant.

Avantages :
- le système reste petit et propre ;
- chaque projet a ses propres versions, sans conflit entre projets ;
- supprimer un projet supprime tout ce qui va avec.

## Les modèles disponibles

| Modèle | Contenu |
|---|---|
| `rust` | rustc, cargo, clippy, rustfmt, rust-analyzer |
| `python` | python3 + pytest, ruff |
| `php` | php, composer |
| `web` | nodejs, stylelint ; sur macOS, FigCraft et son serveur MCP |
| `ia` | ollama + client Python, modèles rangés dans le projet |
| `video` | ffmpeg, MKVToolNix…, dossiers médias/cache/exports, script DaVinci |

Ils sont dans `~/dotfiles/templates/`. Pour écrire un projet sans modèle :
[nix-a-la-main.md](nix-a-la-main.md).

### Serveurs MCP par projet

Un modèle peut contenir un fichier `.mcp.json` : il déclare les serveurs MCP
(des apps que l'IA peut utiliser) **pour ce projet seulement**. Exemple dans le
modèle `web` : FigCraft, qui ne lit que dans le projet et n'écrit que dans `design/`.

- Lancez `claude` **depuis le dossier du projet** (après `direnv allow`) : le CLI
  `figcraft-cli` n'existe que dans l'environnement du projet.
- Au premier lancement, Claude Code demande d'approuver les serveurs du projet.
- Pour une app Craft du quotidien dans un autre projet, ajoutez par exemple :

```json
{
  "mcpServers": {
    "wordcraft": {
      "command": "wordcraft-cli",
      "args": ["mcp", "--automation-read-root", ".", "--automation-write-root", "documents"]
    }
  }
}
```

Le dossier de lecture doit exister. Sans le lanceur ArtCraft, l'IA travaille sur
les fichiers et ne pilote pas la fenêtre ouverte.

---

## Exemple 1 : un projet Rust

```sh
mkdir ~/projets/bonjour && cd ~/projets/bonjour
git init
nix flake init -t ~/dotfiles#rust   # copie flake.nix et .envrc
direnv allow                        # autorise ce dossier (une seule fois)
```

La première fois, Nix télécharge les outils. Ensuite c'est instantané :

```sh
cargo --version      # disponible ici
cargo init
cargo run
cd ~ && cargo        # « command not found » : on est sorti du projet
```

Commitez `flake.nix`, `flake.lock` et `.envrc`. Sur une autre machine,
`git clone` puis `direnv allow` redonnent exactement les mêmes versions.

### Ajouter un outil au projet

Dans `flake.nix`, ajoutez le paquet à la liste `packages` :

```nix
packages = with pkgs; [
  rustc
  cargo
  sqlite   # ← nouveau
];
```

direnv recharge automatiquement à la sauvegarde. Les noms de paquets se
cherchent sur https://search.nixos.org/packages.

### Mettre à jour les versions

```sh
nix flake update     # avance flake.lock, puis commitez-le
```

---

## Exemple 2 : une expérience d'IA locale

Les modèles téléchargés restent **dans le dossier du projet** (`.ollama/`, ignoré
par git), pas dans votre dossier personnel. Pour tout effacer, il suffit de
supprimer le dossier.

```sh
mkdir ~/projets/test-llm && cd ~/projets/test-llm
git init
nix flake init -t ~/dotfiles#ia     # flake.nix, .envrc, .gitignore, exemple.py
direnv allow
```

**Terminal 1 :** lancez le serveur. Il n'écoute que sur `127.0.0.1`, il est
donc invisible depuis le réseau.

```sh
ollama serve
```

**Terminal 2**, dans le même dossier :

```sh
ollama pull llama3.2:3b       # ~2 Go, dans ./.ollama/models
ollama run llama3.2:3b        # discussion dans le terminal
python exemple.py             # même modèle, appelé depuis Python
```

Pour arrêter : `Ctrl+C` dans le terminal 1.

### Tout nettoyer

```sh
rm -rf ~/projets/test-llm     # le projet et ses modèles
nix store gc                  # les logiciels qui ne servent plus à aucun projet
```

### Et LM Studio ?

C'est une application graphique qui range ses modèles dans `~/.lmstudio`, pour
tous les projets à la fois. Elle se prête donc mal à l'approche par projet. Pour
un essai ponctuel, lancez-la sans l'installer :

```sh
NIXPKGS_ALLOW_UNFREE=1 nix run --impure nixpkgs#lmstudio
```

Après l'essai, supprimez `~/.lmstudio`, qui peut vite peser plusieurs dizaines
de Go, puis `nix store gc`.

### Prudence avec les modèles

- Téléchargez les modèles depuis des sources connues (bibliothèque officielle
  Ollama, éditeurs reconnus sur Hugging Face).
- Ne modifiez pas `OLLAMA_HOST` pour écouter sur `0.0.0.0` : le serveur n'a pas
  d'authentification, n'importe qui sur le réseau pourrait l'utiliser.

---

## Créer son propre modèle

Copiez un dossier de `templates/`, modifiez-le, puis déclarez-le dans
`flake.nix` (section `templates`). Il devient disponible avec
`nix flake init -t ~/dotfiles#<nom>`.
