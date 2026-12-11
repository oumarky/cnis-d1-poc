#!/usr/bin/env bash
# Aucun port de conteneur publié hors 127.0.0.1.
source "$(dirname "$0")/lib.sh"
need docker
out="$(docker ps --format '{{.Names}} {{.Ports}}' 2>/dev/null)" || skip "docker inaccessible (Colima démarré ?)"
bad="$(printf '%s\n' "$out" | grep -E '(0\.0\.0\.0:|\[::\]:|:::)[0-9]+->' || true)"
[ -z "$bad" ] && pass "0 port publié hors 127.0.0.1" || { printf '%s\n' "$bad"; fail "ports publiés hors localhost : $(printf '%s\n' "$bad" | wc -l | tr -d ' ')"; }
