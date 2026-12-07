# Gestion des fenêtres : AeroSpace, SketchyBar, JankyBorders

Trois outils indépendants, souvent utilisés ensemble. **Rien de tout cela n'est
installé** : cette page sert à les découvrir et à les essayer.

| Outil | Rôle | Indispensable ? |
|---|---|---|
| **AeroSpace** | range les fenêtres en mosaïque, pilotage au clavier | le cœur du système |
| **SketchyBar** | barre de menus personnalisable (espace actif, heure, batterie…) | non |
| **JankyBorders** | bordure autour de la fenêtre active | non, mais pratique |

## AeroSpace

Les fenêtres se placent automatiquement côte à côte, sans se chevaucher, comme
sous i3 sur Linux. Tout se fait au clavier : passer d'une fenêtre à l'autre, les
déplacer, changer d'espace de travail.

- Ses espaces de travail sont indépendants des Bureaux de macOS et plus rapides.
- **Pas besoin de désactiver SIP**, contrairement à yabai. C'est important pour la sécurité.
- Il demande l'autorisation **Accessibilité** au premier lancement.
- Il faut deux ou trois jours d'adaptation.

## SketchyBar

Il remplace la barre de menus de macOS par une barre que l'on compose soi-même.
Chaque élément est un petit script. On y affiche typiquement l'espace AeroSpace
actif. Résultat soigné possible, mais comptez du temps de réglage.

## JankyBorders

Il dessine une bordure colorée autour de la fenêtre active. En mosaïque, où
toutes les fenêtres se touchent, c'est le moyen le plus simple de voir où l'on est.

---

## Essayer

### 1. Le module Nix

Créez `modules/darwin/tiling.nix` :

```nix
# Gestion des fenêtres en mosaïque.
{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.aerospace
    pkgs.sketchybar
  ];

  # Sans `config`, SketchyBar lit ~/.config/sketchybar/sketchybarrc (lié depuis config/).
  services.sketchybar.enable = true;

  services.jankyborders = {
    enable = true;
    active_color = "0xffe1e3e4"; # fenêtre active : gris clair
    inactive_color = "0x00000000"; # autres fenêtres : pas de bordure
    width = 5.0;
  };

  # La barre de macOS se cache pour laisser la place à SketchyBar.
  system.defaults.NSGlobalDomain._HIHideMenuBar = true;
}
```

Ajoutez `./tiling.nix` aux `imports` de `modules/darwin/default.nix`.

AeroSpace et SketchyBar gardent leurs fichiers de config au format natif dans
`config/`, comme zsh ou Zed. Dans `modules/home/default.nix`, ajoutez-les à la liste :

```nix
xdg.configFile = lib.genAttrs [
  "zsh"
  "git"
  "zed"
  "aerospace"
  "sketchybar"
] linkConfig;
```

### 2. La config AeroSpace

`config/aerospace/.config/aerospace/aerospace.toml` :

```toml
# Démarre AeroSpace à l'ouverture de session.
start-at-login = true

# Prévient SketchyBar quand l'espace de travail change.
exec-on-workspace-change = [
  '/bin/bash', '-c',
  '/run/current-system/sw/bin/sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE',
]

# Espace autour et entre les fenêtres (en pixels). outer.top laisse la place à SketchyBar.
[gaps]
inner.horizontal = 8
inner.vertical = 8
outer.left = 8
outer.right = 8
outer.bottom = 8
outer.top = 40

# Raccourcis : Ctrl + Option (Alt) + touche.
# Option seul sert déjà au clavier français pour | { } [ ] ~ : on ne l'utilise pas seul.
[mode.main.binding]
# Changer de fenêtre
ctrl-alt-h = 'focus left'
ctrl-alt-j = 'focus down'
ctrl-alt-k = 'focus up'
ctrl-alt-l = 'focus right'

# Déplacer la fenêtre
ctrl-alt-shift-h = 'move left'
ctrl-alt-shift-j = 'move down'
ctrl-alt-shift-k = 'move up'
ctrl-alt-shift-l = 'move right'

# Espaces de travail (touches de la rangée du haut : & é " ' sur AZERTY)
ctrl-alt-1 = 'workspace 1'
ctrl-alt-2 = 'workspace 2'
ctrl-alt-3 = 'workspace 3'
ctrl-alt-4 = 'workspace 4'
ctrl-alt-shift-1 = 'move-node-to-workspace 1'
ctrl-alt-shift-2 = 'move-node-to-workspace 2'
ctrl-alt-shift-3 = 'move-node-to-workspace 3'
ctrl-alt-shift-4 = 'move-node-to-workspace 4'

# Disposition
ctrl-alt-f = 'layout floating tiling'       # fenêtre flottante ou rangée
ctrl-alt-s = 'layout tiles horizontal vertical'  # côte à côte ou empilées
ctrl-alt-tab = 'workspace-back-and-forth'   # revenir à l'espace précédent

# Apps qui restent flottantes (fenêtres de réglages, montage, retouche)
[[on-window-detected]]
if.app-id = 'com.apple.systempreferences'
run = 'layout floating'

[[on-window-detected]]
if.app-id = 'com.blackmagic-design.DaVinciResolve'
run = 'layout floating'

[[on-window-detected]]
if.app-id = 'com.canva.affinity'
run = 'layout floating'
```

**Pourquoi Ctrl + Option et pas Option seul**, comme dans la plupart des exemples
en ligne : sur un Mac en AZERTY, Option sert à taper `|`, `{`, `}`, `[`, `]`, `~`.
AeroSpace les intercepterait, et vous ne pourriez plus les taper dans le terminal.

AeroSpace désigne les touches par leur **position** sur un clavier QWERTY :
`ctrl-alt-1` correspond donc à la touche `&` de votre clavier. Les lettres
h, j, k, l sont au même endroit en AZERTY.

Pour trouver l'identifiant d'une autre app à laisser flottante :

```sh
osascript -e 'id of app "Nom de l app"'
```

### 3. La config SketchyBar

`config/sketchybar/.config/sketchybar/sketchybarrc`, à rendre exécutable
(`chmod +x`) :

```bash
#!/bin/bash
# Barre en haut de l'écran, police Hack (déjà installée par la config).
sketchybar --bar height=32 position=top color=0xff1e1e2e

sketchybar --default \
  icon.font="Hack Nerd Font:Regular:15.0" \
  label.font="Hack Nerd Font:Regular:15.0" \
  icon.color=0xffffffff label.color=0xffffffff \
  padding_left=6 padding_right=6

# À gauche : l'espace de travail AeroSpace actif
sketchybar --add event aerospace_workspace_change \
  --add item espace left \
  --subscribe espace aerospace_workspace_change \
  --set espace icon="" label="1" \
        script='sketchybar --set $NAME label="$FOCUSED_WORKSPACE"'

# À droite : heure et batterie
sketchybar --add item heure right \
  --set heure update_freq=10 script='sketchybar --set $NAME label="$(date +%H:%M)"'

sketchybar --add item batterie right \
  --set batterie update_freq=120 icon="" \
        script='sketchybar --set $NAME label="$(pmset -g batt | grep -Eo "[0-9]+%")"'

sketchybar --update
```

### 4. Appliquer

```sh
su admin -c "sudo darwin-rebuild switch --flake ~nozarno/dotfiles"
```

Au premier lancement, accordez à AeroSpace l'autorisation Accessibilité
(Réglages → Confidentialité et sécurité → Accessibilité).

Les fichiers de `config/` étant liés au dépôt, une modification se recharge sans
rebuild :
- AeroSpace : `aerospace reload-config` ;
- SketchyBar : `sketchybar --reload`.

## Premiers pas

| Raccourci | Effet |
|---|---|
| `Ctrl + Option + h / j / k / l` | aller à la fenêtre de gauche / bas / haut / droite |
| `Ctrl + Option + Maj + h / j / k / l` | déplacer la fenêtre |
| `Ctrl + Option + & / é / " / '` | espace de travail 1 à 4 |
| `Ctrl + Option + Maj + & …` | envoyer la fenêtre vers l'espace 1 à 4 |
| `Ctrl + Option + f` | rendre la fenêtre flottante, ou la ranger |
| `Ctrl + Option + s` | fenêtres côte à côte ou empilées |
| `Ctrl + Option + Tab` | revenir à l'espace précédent |

Commencez par AeroSpace seul pendant quelques jours, puis ajoutez JankyBorders,
et enfin SketchyBar si la barre de macOS vous manque de souplesse.

## Tout retirer

Supprimez `./tiling.nix` des `imports`, retirez `"aerospace"` et `"sketchybar"`
de la liste dans `modules/home/default.nix`, puis relancez le rebuild. La barre de
macOS revient, les fenêtres redeviennent libres.

## Pour aller plus loin

- AeroSpace : https://nikitabobko.github.io/AeroSpace/guide
- SketchyBar : https://felixkratz.github.io/SketchyBar/
- JankyBorders : https://github.com/FelixKratz/JankyBorders
