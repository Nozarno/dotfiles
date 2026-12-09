# Réinstaller le Mac

Procédure complète, de l'ancien système à un poste configuré et vérifié.
Comptez environ 2 heures, dont une grande partie de téléchargements.

| Étape | Où | Script |
|---|---|---|
| 1. Préparer | ancien système | `scripts/sauvegarde.sh` |
| 2. Effacer le Mac | ancien système | — |
| 3. Installer macOS | assistant de configuration | — |
| 4. Créer le compte standard | compte `admin` | — |
| 5. Installer la config | compte `nozarno` | `scripts/bootstrap.sh` |
| 6. Restaurer et finaliser | compte `nozarno` | — |
| 7. Vérifier | compte `nozarno` | `scripts/verifier.sh` |

---

## 1. Préparer (sur l'ancien système)

**Le dépôt est à jour sur GitHub**

```sh
git -C ~/dotfiles status     # rien en attente
git -C ~/dotfiles push
```

**Sauvegarde chiffrée** sur un disque externe :

```sh
~/dotfiles/scripts/sauvegarde.sh /Volumes/<disque>
```

Le script copie dans une image chiffrée les clés SSH et GPG, les réglages git
locaux, les réglages de CommandPost et un inventaire des apps installées.
Chaque élément s'active ou se désactive :

```sh
~/dotfiles/scripts/sauvegarde.sh --liste                       # ce qui sera sauvegardé
~/dotfiles/scripts/sauvegarde.sh --avec obs /Volumes/<disque>  # ajoute les scènes OBS
```

Pour changer les choix par défaut, modifiez `oui`/`non` en tête du script.
Notez le mot de passe de l'image dans Bitwarden, puis **ouvrez l'image pour
vérifier** qu'elle contient bien vos clés.

**À avoir sous la main** (dans Bitwarden ou sur papier) :
- mot de passe Bitwarden et codes de secours de la double authentification ;
- identifiants de l'Apple ID ;
- licences : DaVinci Resolve Studio, Affinity, etc. ;
- mot de passe Wi-Fi.

**Données hors du dépôt** : copiez vos documents sur un disque externe.
Tout ce qui est sur le disque sera effacé.

## 2. Effacer le Mac

1. Réglages → [votre nom] → **se déconnecter de l'Apple ID**. Cela désactive
   « Localiser » et le verrouillage d'activation.
2. Réglages → Général → Transférer ou réinitialiser → **Effacer contenu et réglages**.

Le Mac redémarre sur l'assistant de configuration.

## 3. Installer macOS (assistant de configuration)

- **Pas de transfert de données** depuis un autre Mac ou une sauvegarde.
- **Apple ID : passer** pour l'instant. Il sera ajouté au compte standard.
- **Premier compte** : nom complet `Admin`, nom de compte **`admin`**,
  mot de passe long, différent de celui du compte de tous les jours.
- **FileVault : activer**. Conservez la clé de secours dans Bitwarden, pas sur iCloud.
- Localisation, Siri, analyses : refuser ce qui n'est pas utile.

## 4. Créer le compte standard (depuis `admin`)

Réglages → Utilisateurs et groupes → **Ajouter un utilisateur** :
- type : **Standard** ;
- nom complet : votre nom, nom de compte : **`nozarno`**.

Réglages → Touch ID et code : enregistrez une empreinte pour `admin`. sudo
l'acceptera à la place du mot de passe.

Déconnectez-vous de `admin`.

## 5. Installer la config (depuis `nozarno`)

Connectez-vous en `nozarno`. Ajoutez votre Apple ID ici (iCloud, Localiser).

Dans Terminal, d'abord : Réglages Système → Confidentialité et sécurité →
**Accès complet au disque** → activez Terminal, puis quittez-le et rouvrez-le.
Sans cela, l'activation s'arrête sur les réglages d'accessibilité
(`com.apple.universalaccess`) avant d'avoir créé les liens dans `~` ; le script
le vérifie et ouvre la page des réglages si besoin.

```sh
curl -fsSLO https://raw.githubusercontent.com/Nozarno/dotfiles/main/scripts/bootstrap.sh
less bootstrap.sh        # lisez-le avant de l'exécuter
bash bootstrap.sh
```

Le script :
1. installe les outils Xcode (une fenêtre s'ouvre) ;
2. installe Rosetta 2 ;
3. installe Homebrew **sous le compte `admin`** ;
4. installe Nix ;
5. clone le dépôt dans `~/dotfiles` (le vôtre) et dans `/etc/nix-darwin`
   (la copie que root applique, voir « Au quotidien ») ;
6. met de côté les fichiers de `/etc` que nix-darwin remplace ;
7. active la config depuis `/etc/nix-darwin`.

Le mot de passe `admin` est demandé à plusieurs reprises : c'est normal, chaque
étape privilégiée passe par `su admin`. L'étape 7 est la plus longue
(téléchargement des paquets et des apps).

Ouvrez ensuite **un nouveau terminal** pour charger le nouveau shell.

## 6. Restaurer et finaliser

Tout se fait depuis `nozarno` : pas besoin d'ouvrir de session `admin`.

**1. Apps du Mac App Store** : elles sont dans la config
(`modules/darwin/homebrew.nix`, liste `appStore`) et s'installent sous votre
compte, avec votre identifiant Apple. Pendant l'étape 5, elles ont échoué si
vous n'étiez pas encore connecté à l'App Store : c'est normal, l'activation
continue.

1. Ouvrez l'App Store et connectez-vous (depuis `nozarno`).
2. Réappliquez la config : les apps manquantes s'installent.

```sh
/usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"
```

3. Connectez **Cloudflare One Agent** en premier : Bitwarden n'est accessible
   qu'à travers lui.

Si une app reste en échec, installez-la une fois depuis l'App Store
directement ; elle sera ensuite reconnue.

**2. Clés SSH : Bitwarden.** Les clés ne se copient plus : l'agent SSH de
Bitwarden les fournit. `~/.ssh/config` est un lien vers le dépôt
(`config/ssh/.ssh/config`), créé par home-manager : rien à déplacer.

1. Ouvrez Bitwarden, connectez-vous.
2. Réglages → **Activer l'agent SSH**.
3. Ouvrez un nouveau terminal, testez, et acceptez la demande de Bitwarden :

```sh
ls -la ~/.ssh/config         # doit pointer vers ~/dotfiles/config/ssh/...
ssh -T git@github.com        # « Hi Nozarno! »
git -C ~/dotfiles remote set-url origin git@github.com:Nozarno/dotfiles.git
```

**3. Clé de signature des commits** : root n'applique que vos commits signés.
Mise en place unique : [securite/LISEZMOI.md](../securite/LISEZMOI.md).

**Hôtes privés** (serveurs, alias GitHub pro…) : dans `~/.ssh/config.local`,
hors dépôt. Pour imposer une clé précise à un hôte, déposez sa clé **publique**
(`.pub`, exportée depuis Bitwarden) dans `~/.ssh` :

```
Host github-pro
  HostName github.com
  User git
  IdentityFile ~/.ssh/github-pro.pub
  IdentitiesOnly yes
```

**GPG et réglages git locaux**, s'ils existent : depuis l'image de sauvegarde.

```sh
cp -Rp "/Volumes/Sauvegarde/home/.gnupg" ~/ 2>/dev/null && chmod 700 ~/.gnupg
cp -p /Volumes/Sauvegarde/home/.config/git/{work,local} ~/.config/git/ 2>/dev/null
```

Les clés encore présentes dans l'ancien `~/.ssh` (serveurs…) : importez-les
dans Bitwarden **avant** de formater. La sauvegarde `ssh` devient alors
inutile : `sauvegarde.sh --sans ssh`.

**Applications** : ouvrez chacune une première fois pour accorder les
autorisations et saisir les licences. macOS demande l'accord du pare-feu pour
les apps qui reçoivent des connexions : refusez par défaut.

## 7. Vérifier

```sh
~/dotfiles/scripts/verifier.sh
```

Tout doit être ✓ : FileVault, pare-feu, compte sans droits admin, Homebrew
appartenant à `admin`, liens vers le dépôt, etc. Pour un ✗, voir ci-dessous.

Comparez enfin avec `inventaire.txt` dans l'image de sauvegarde pour repérer une
app oubliée. Ajoutez-la à la config plutôt que de l'installer à la main.

---

## Au quotidien

### Le dépôt et la copie de root

| Copie | Appartient à | Rôle |
|---|---|---|
| `~/dotfiles` | `nozarno` | votre dépôt : vous y modifiez et commitez (signé) |
| `/etc/nix-darwin` | `root` | la seule copie que root applique ; il y importe vos commits signés |

**Pourquoi** : c'est root qui applique la config. Si root appliquait
`~/dotfiles` tel quel, n'importe quel programme lancé sous votre compte
pourrait y glisser du code qui s'exécuterait ensuite en root. Root n'accepte
donc que si le dernier commit est signé par votre clé (Bitwarden demande votre
accord à chaque signature), et vous montre les changements avant de les appliquer.
GitHub ne sert plus qu'à sauvegarder le dépôt.

Les fichiers de `config/` (zsh, git, Zed…) restent liés à `~/dotfiles` : ils ne
concernent que votre compte, et une modification est prise en compte tout de suite.

### Modifier la config système

1. Modifiez dans `~/dotfiles`, puis commitez (Bitwarden demande votre accord).
2. Appliquez :

```sh
/usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"
```

Le script importe vos commits, vérifie leur signature, vous montre les
changements, demande votre accord, puis active la config. Tapez le chemin
complet de `su` (`/usr/bin/su`) : un programme malveillant ne peut pas le
détourner pour capter le mot de passe admin. Votre compte n'a pas le droit
d'utiliser `sudo` directement, c'est voulu. N'écrivez pas `~` dans une
commande `su admin` : il y désigne le dossier d'`admin`.

3. Poussez sur GitHub quand vous voulez (sauvegarde).

**Après une PR fusionnée sur GitHub** : `git -C ~/dotfiles pull`, relisez, puis
`git -C ~/dotfiles commit --allow-empty -m "Relu : PR n"` (signé) avant
d'appliquer. Les commits de GitHub ne sont pas signés par votre clé : ce commit
vaut validation.

| Action | Commande |
|---|---|
| Appliquer la config | `/usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh"` |
| Tout mettre à jour (nixpkgs, apps…) | `~/dotfiles/scripts/update.sh` : met à jour, commite, applique, pousse |
| Revenir à la version précédente | `/usr/bin/su admin -c "sudo -H darwin-rebuild --rollback"` |
| Modifier un fichier de `config/` | rien à faire, c'est pris en compte directement |

## Dépannage

**« Unexpected files in /etc »** pendant l'activation : un fichier de `/etc`
n'a pas été mis de côté. Le message indique lequel. Renommez-le :

```sh
su admin -c "sudo mv /etc/<fichier> /etc/<fichier>.before-nix-darwin"
```

**`brew` : « Permission denied »** : vous l'avez lancé depuis `nozarno`. Homebrew
appartient à `admin` et se pilote uniquement via la config.

**Le pare-feu (✗ dans `verifier.sh`)** : relancez l'activation, puis vérifiez dans
Réglages → Réseau → Coupe-feu.

**Icônes manquantes ou barre de menus figée** : réinitialisez la disposition des
icônes du centre de contrôle (macOS reprend ses réglages d'origine pour la barre
de menus) :

```sh
defaults delete com.apple.controlcenter; killall ControlCenter
```

**« Could not write domain com.apple.universalaccess »** : le terminal n'a pas
l'Accès complet au disque (voir étape 5). Activez-le, rouvrez le terminal,
puis réappliquez.

**« Le dernier commit n'est pas signé par votre clé »** : soit il vient de
GitHub (PR fusionnée puis `git pull`), soit Bitwarden était fermé au moment du
commit (ou le terminal ouvert avant Bitwarden). Si vous avez relu ces
changements, validez-les par un commit signé, puis réappliquez :
`git -C ~/dotfiles commit --allow-empty -m "Relu"`. Sinon, quelque chose a
modifié votre dépôt : inspectez-le avant tout.

**Un lien `~/.config/...` absent** : le dépôt n'est pas dans `~/dotfiles`, ou
l'activation a échoué avant home-manager. Regardez la fin de la sortie de
`darwin-rebuild`.
