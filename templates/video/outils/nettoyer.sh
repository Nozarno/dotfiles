#!/usr/bin/env bash
# Vide cache/ et proxies/ : DaVinci les recrée au besoin.
# medias/ et exports/ ne sont jamais touchés.
set -euo pipefail

cd "${PROJET_VIDEO:?lancez depuis le dossier du projet}"

du -sh cache proxies 2>/dev/null || true
read -rp "Vider cache/ et proxies/ ? Quittez DaVinci avant. [o/N] " rep
[[ "$rep" == [oO] ]] || { echo "Rien n'a été supprimé."; exit 0; }

find cache proxies -mindepth 1 ! -name .gitkeep -delete
echo "Cache et proxies vidés."
