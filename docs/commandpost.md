# CommandPost et le Speed Editor

[CommandPost](https://commandpost.fcp.cafe) sert ici à une seule chose : piloter
**DaVinci Resolve Studio** avec le **DaVinci Resolve Speed Editor** (le petit
clavier de montage Blackmagic). Il ajoute des actions et des profils que Resolve
ne propose pas seul.

## Installation et dépendances

Tout est déclaré dans `modules/darwin/homebrew.nix` :

| Élément | Installé par | Rôle |
|---|---|---|
| `commandpost` | cask Homebrew | CommandPost v2 |
| Marker Toolbox | `mas` (Mac App Store) | **requis** : CommandPost v2 ne démarre que si une app LateNite du Mac App Store est présente |
| DaVinci Resolve Studio | tap `nozarno/tap` | l'application pilotée |

Marker Toolbox s'installe avec l'Apple ID du compte `admin` : il doit être
connecté à l'App Store (voir [installation.md](installation.md#6-restaurer-et-finaliser)).

La v2 n'est plus activement développée. Une v3 est annoncée sur le Mac App Store :
à réexaminer quand elle sortira.
Documentation : [commandpost.fcp.cafe](https://commandpost.fcp.cafe/commandpost-v2/installation/).

## Réglages

**Vos réglages CommandPost ne sont dans aucune config.** Ils sont dans :

  ```
  ~/Library/Application Support/CommandPost/
  ```

  dont votre profil Speed Editor (modifié le 29 août) :
  `DaVinci Resolve Control Surface/Settings.cpResolve`.

### Sauvegarder avant le formatage

Quittez CommandPost, puis copiez le dossier sur le disque externe (ou dans
l'image chiffrée de `scripts/sauvegarde.sh`, une fois ouverte) :

```sh
cp -Rp ~/Library/Application\ Support/CommandPost /Volumes/<disque>/
```

### Restaurer après la réinstallation

Avant le premier lancement de CommandPost :

```sh
mkdir -p ~/Library/Application\ Support
cp -Rp /Volumes/<disque>/CommandPost ~/Library/Application\ Support/
```

À faire plus tard : ajouter ce dossier à `scripts/sauvegarde.sh` pour ne plus
y penser.

## Mise en route après la réinstallation

1. Ouvrez Marker Toolbox une fois (vérifie l'achat), puis CommandPost.
2. Accordez les autorisations demandées dans Réglages → Confidentialité et
   sécurité : **Accessibilité**, et **Enregistrement de l'écran** (documenté pour
   la v2).
3. Branchez le Speed Editor **en USB**.
4. Dans CommandPost, activez la surface de contrôle Blackmagic (DaVinci Resolve
   Speed Editor) et vérifiez que votre profil restauré est chargé.
5. Dans DaVinci Resolve : Préférences → Système → Général →
   **Script externe : Local**. Indispensable pour les actions qui passent par
   l'API de script de Resolve.

## À vérifier

- L'aide en ligne (help.commandpost.io) était injoignable : la marche à suivre
  détaillée pour le Speed Editor en v2 n'a pas pu être confirmée.
- Aucune page dédiée au Speed Editor n'existe pour la v2 sur le site actuel ; les
  étapes 4 et 5 s'appuient sur la documentation de la v3.
- La date de sortie de la v3 sur Mac et le maintien éventuel de la v2 sur les
  prochaines versions de macOS et de Resolve.
