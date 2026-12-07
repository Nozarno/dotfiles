# CommandPost et le Speed Editor

[CommandPost](https://commandpost.fcp.cafe) sert ici à une seule chose : piloter
**DaVinci Resolve Studio** avec le **DaVinci Resolve Speed Editor** (le petit
clavier de montage Blackmagic). Il ajoute des actions et des profils que Resolve
ne propose pas seul.

## Licence : gratuit, mais pas tout à fait

| Version | Prix | État |
|---|---|---|
| **v2** (2.1.0, installée) | code open source (MIT), **mais** utilisable seulement si l'on possède au moins **une app LateNite payante** du Mac App Store | plus maintenue activement |
| **v3** | 79,99 USD sur le Mac App Store | version Mac pas encore validée par Apple (au 7 décembre 2026) |

**Le « logiciel acheté »** dont vous vous souveniez est très probablement
**Marker Toolbox** (`com.latenitefilms.MarkerToolbox`), une app LateNite. C'est
elle qui débloque la v2. Elle est déjà dans la config (`masApps` dans
`modules/darwin/homebrew.nix`).

Configuration requise pour la v3 : Apple silicon, macOS 15.6 ou plus récent,
DaVinci Resolve 21.2 ou plus récent. Le Speed Editor y est pris en charge
directement en USB (HID), sans pilote Blackmagic.

**Recommandation** : rester en v2 tant qu'elle fonctionne. Passer en v3 quand la
version Mac sera disponible sur l'App Store, si le prix vous convient
(décision à prendre à ce moment-là).

Sources :
- v2 : [téléchargement](https://commandpost.fcp.cafe/commandpost-v2/download/),
  [FAQ](https://commandpost.fcp.cafe/commandpost-v2/faq/),
  [installation](https://commandpost.fcp.cafe/commandpost-v2/installation/),
  [code source](https://github.com/CommandPost/CommandPost) et sa
  [licence](https://github.com/CommandPost/CommandPost/blob/develop/LICENSE.md) ;
- v3 : [achat](https://commandpost.fcp.cafe/commandpost-v3/buy/),
  [configuration requise](https://commandpost.fcp.cafe/commandpost-v3/system-requirements/),
  [surfaces de contrôle](https://commandpost.fcp.cafe/commandpost-v3/control-surfaces/),
  [intégrations](https://commandpost.fcp.cafe/commandpost-v3/integrations/),
  [assistant](https://commandpost.fcp.cafe/commandpost-v3/helper/).

## Ce que fait la config, et ce qu'elle ne fait pas

- Le cask Homebrew `commandpost` installe la **v2**.
- Marker Toolbox est installée par `mas` (le compte `admin` doit être connecté à
  l'App Store, voir [installation.md](installation.md#6-restaurer-et-finaliser)).
- **Vos réglages CommandPost ne sont dans aucune config.** Ils sont dans :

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
