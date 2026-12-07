# Git : un compte par projet

J'utilise plusieurs comptes GitHub (perso, association…), chacun avec **sa
propre clé SSH**, rangée dans **son propre compte Bitwarden**. Le but : qu'un
projet ne puisse jamais signer ou pousser avec le mauvais compte.

Principe : **tout ce qui concerne un compte est réglé dans le projet lui-même**
(`git config` sans `--global`, enregistré dans `.git/config`). Rien de ce qui
est propre à un compte n'est dans ce dépôt public.

## Ce qui détermine le compte

| Quoi | Réglage | Effet |
|---|---|---|
| Qui signe les commits | `user.name`, `user.email` | le nom affiché sur GitHub |
| Avec quel compte on pousse | la clé SSH proposée à GitHub | GitHub reconnaît le compte **à la clé** |

Les deux sont indépendants : un commit peut être signé « perso » et poussé avec
la clé de l'association, ou l'inverse. Il faut donc régler **les deux**.

## Configurer un projet

Dans le dossier du projet :

```sh
# 1. Identité des commits
git config user.name  "<nom du compte>"
git config user.email "<adresse du compte>"     # l'adresse noreply de GitHub, de préférence

# 2. Clé SSH utilisée pour ce projet, et seulement celle-là
git config core.sshCommand 'ssh -o HostName=github.com -o User=git -o IdentitiesOnly=yes -o IdentityFile=$HOME/.ssh/<compte>.pub -o IdentityAgent=$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock'

# 3. Adresse du dépôt
git remote add origin git@github-<compte>:<propriétaire>/<projet>.git
```

Explications de la ligne `core.sshCommand` :

| Option | Rôle |
|---|---|
| `HostName=github.com` | l'adresse `github-<compte>` mène à GitHub, même sans alias dans `~/.ssh/config` |
| `IdentityFile=…/<compte>.pub` | la clé **publique** du compte : elle désigne quelle clé de Bitwarden utiliser |
| `IdentitiesOnly=yes` | n'essaie **que** cette clé, jamais les autres |
| `IdentityAgent=…bitwarden…` | la clé privée vient de l'agent SSH de Bitwarden, jamais du disque |

La clé publique s'exporte depuis Bitwarden (élément Clé SSH → copier la clé
publique) dans `~/.ssh/<compte>.pub`. Elle n'a rien de secret.

Le projet est ainsi **autonome** : il ne dépend ni de la config SSH globale, ni
d'un réglage `core.sshCommand` global. Sous Linux, remplacez le chemin de
l'agent par `$HOME/.bitwarden-ssh-agent.sock`.

## Plusieurs comptes Bitwarden

Chaque compte GitHub a sa clé dans un compte Bitwarden différent. L'agent SSH ne
fournit que les clés du compte Bitwarden **ouvert** :

- pour travailler sur un projet, ouvrez le compte Bitwarden qui contient sa clé ;
- si le mauvais compte est ouvert, le push **échoue** (« Permission denied ») au
  lieu de partir avec un autre compte. C'est voulu.

## Vérifier un projet

```sh
git config --show-origin user.email        # d'où vient l'identité (.git/config = local)
git config --show-origin core.sshCommand   # d'où vient la clé
git remote -v
```

Pour voir quelle clé serait utilisée, **sans se connecter** :

```sh
eval "$(git config core.sshCommand) -G github.com" | grep -iE '^(identityfile|identityagent|identitiesonly) '
```

Pour tester la connexion (compte Bitwarden correspondant ouvert) :

```sh
eval "$(git config core.sshCommand) -T git@github.com"   # « Hi <compte>! »
```

## Annuler

```sh
git config --unset user.name
git config --unset user.email
git config --unset core.sshCommand
```

Le projet reprend alors les réglages globaux.

## Pièges

- **Un réglage global l'emporte partout où le projet n'a rien de local.** Si la
  config globale impose une clé (`core.sshCommand` global), un projet sans
  `core.sshCommand` local l'utilisera, quel que soit son compte.
- **Le cache de l'agent** : après un changement de compte Bitwarden, verrouillez
  puis déverrouillez Bitwarden si l'ancienne clé est encore proposée.
- **Cloner un nouveau projet** : clonez d'abord (en HTTPS pour un dépôt public,
  ou avec `git -c core.sshCommand='…' clone …`), puis réglez le projet comme
  ci-dessus avant le premier commit.
