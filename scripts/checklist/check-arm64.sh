#!/usr/bin/env bash
# Chaque image du profil indiqué (défaut : core) possède un manifeste linux/arm64.
source "$(dirname "$0")/lib.sh"
profile="${1:-core}"
need docker; need_file compose.yaml
images="$(docker compose --profile "$profile" config --images 2>/dev/null | sort -u)" || skip "docker compose config a échoué"
[ -n "$images" ] || skip "aucune image dans le profil $profile"
bad=0; n=0
while read -r img; do
  n=$((n+1))
  docker buildx imagetools inspect "$img" 2>/dev/null | grep -q 'linux/arm64' || { echo "sans arm64 : $img"; bad=$((bad+1)); }
done <<< "$images"
[ "$bad" -eq 0 ] && pass "$n images, toutes en linux/arm64" || fail "$bad image(s) sans linux/arm64 sur $n"
