#!/usr/bin/env bash
# 0 secret dans le dépôt (fichiers et historique git).
source "$(dirname "$0")/lib.sh"
need gitleaks
n=0
gitleaks dir . --no-banner --redact >/dev/null 2>&1 || n=$((n+1))
if [ -d .git ] && git rev-parse HEAD >/dev/null 2>&1; then
  gitleaks git . --no-banner --redact >/dev/null 2>&1 || n=$((n+1))
fi
[ "$n" -eq 0 ] && pass "0 secret détecté" || fail "gitleaks signale des secrets ($n analyse(s) en échec)"
