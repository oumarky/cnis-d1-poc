#!/usr/bin/env bash
# Vérifie la chaîne de hachage de .audit/*.jsonl : chaque champ "prev" doit être le SHA-256
# de la ligne précédente. Sortie 0 = intacte, 1 = altérée. AUDIT_DIR pour viser un autre dossier.
set -uo pipefail
cd "$(dirname "$0")/.."
dir="${AUDIT_DIR:-.audit}"
command -v jq >/dev/null || { echo "jq requis"; exit 2; }
sha() { if command -v shasum >/dev/null 2>&1; then shasum -a 256; else sha256sum; fi | cut -d' ' -f1; }
status=0
for f in "$dir/commands.jsonl" "$dir/agents.jsonl"; do
  [ -f "$f" ] || continue
  prev="$(printf '' | sha)"; n=0; bad=0
  while IFS= read -r line; do
    n=$((n+1))
    got="$(printf '%s' "$line" | jq -r '.prev // ""')"
    if [ "$got" != "$prev" ]; then echo "ALTÉRATION : $f ligne $n"; status=1; bad=1; break; fi
    prev="$(printf '%s\n' "$line" | sha)"
  done < "$f"
  [ "$bad" -eq 0 ] && echo "OK : $f ($n lignes, chaîne intacte)"
done
exit $status
