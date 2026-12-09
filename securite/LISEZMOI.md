# Signature des commits

Root applique la config système (`scripts/appliquer.sh`). Pour qu'un programme
lancé sous le compte standard ne puisse pas y glisser du code, root n'accepte
une config dont le **dernier commit est signé par la clé de
`cle-de-signature.pub`**. Ce commit vaut validation de tout ce qui précède,
par exemple d'une PR fusionnée sur GitHub (dont les commits ne sont pas signés
par vous) : après `git pull`, `git commit --allow-empty -m "Relu"`.

- La clé privée est dans Bitwarden : chaque signature demande votre accord.
  Un programme malveillant peut modifier `~/dotfiles`, mais pas signer.
- Root lit la clé autorisée dans **sa** copie (`/etc/nix-darwin`), celle de la
  dernière config appliquée, jamais dans `~/dotfiles`. Changer de clé demande
  donc un commit signé par l'ancienne.

## Mettre en place (une fois)

1. Dans Bitwarden, créez un élément **Clé SSH** (ou réutilisez celle de GitHub),
   copiez sa clé publique.
2. Collez-la, seule sur une ligne, dans `securite/cle-de-signature.pub`.
3. Ouvrez un nouveau terminal (pour que git trouve l'agent de Bitwarden), puis :

```sh
cd ~/dotfiles
git add securite/cle-de-signature.pub
git commit -m "Clé de signature des commits"   # Bitwarden demande votre accord
git cat-file commit HEAD | grep -c "SSH SIGNATURE"   # 2 = signé
```

4. Ce premier commit n'est pas encore vérifiable par root (sa copie n'a pas
   encore de clé) : appliquez-le une seule fois sans vérification.

```sh
/usr/bin/su admin -c "sudo -H /etc/nix-darwin/scripts/appliquer.sh --sans-verification"
```

Ensuite, `appliquer.sh` vérifie chaque commit avant de l'appliquer.

## Clé perdue ou changée sans l'ancienne

Même commande : `--sans-verification` applique ce qui est dans `~/dotfiles`
après vous avoir montré les changements. Relisez-les avec attention, c'est le
seul garde-fou dans ce cas.
