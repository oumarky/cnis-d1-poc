#!/usr/bin/env bash
# Mémoire totale des conteneurs en cours d'exécution sous 8 Go (8192 MiB par défaut).
source "$(dirname "$0")/lib.sh"
need docker
limit_mib="${1:-8192}"
stats="$(docker stats --no-stream --format '{{.MemUsage}}' 2>/dev/null)" || skip "docker inaccessible"
[ -n "$stats" ] || skip "aucun conteneur en cours d'exécution"
total="$(printf '%s\n' "$stats" | awk -F' / ' '{
  v=$1; u=v; gsub(/[0-9.]/,"",u); gsub(/[^0-9.]/,"",v);
  if (u=="GiB") v*=1024; else if (u=="KiB"||u=="kB") v/=1024; else if (u=="GB") v*=953.674; else if (u=="MB") v*=0.953674;
  s+=v } END { printf "%d", s }')"
[ "$total" -le "$limit_mib" ] && pass "${total} MiB utilisés (limite ${limit_mib})" || fail "${total} MiB utilisés (limite ${limit_mib})"
