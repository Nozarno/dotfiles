# Projet vidéo

| Dossier | Contenu | Dans git ? |
|---|---|---|
| `medias/` | rushes, sons, images | non |
| `cache/` | cache et fichiers optimisés de DaVinci | non, effaçable |
| `proxies/` | proxies | non, effaçable |
| `exports/` | rendus finaux | non |
| `davinci.toml` | réglages du projet DaVinci | oui |

## Commandes (dans le dossier, après `direnv allow`)

| Commande | Effet |
|---|---|
| `davinci` | crée ou ouvre le projet DaVinci, applique `davinci.toml`, importe `medias/`, rend dans `exports/` |
| `davinci reglages` | liste toutes les clés de réglage disponibles |
| `nettoyer` | vide `cache/` et `proxies/` pour libérer de la place |

Outils disponibles ici seulement : `ffmpeg`, `mkvmerge`, `mediainfo`.

## À faire une fois

1. DaVinci → Préférences → Système → Général → **Script externe : Local**.
2. Dans le projet DaVinci : Réglages du projet → Paramètres généraux →
   **Dossiers de travail** : cache et galerie vers `cache/` de ce dossier.
   Dans Médias → Proxy : emplacement vers `proxies/`.

Astuce : `davinci reglages` affiche aussi les clés de ces dossiers. Une fois
trouvées, ajoutez-les dans `davinci.toml` pour ne plus le faire à la main.
