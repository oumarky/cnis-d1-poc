#!/usr/bin/env bash
# .claude/hooks/restrict-bash.sh '<regex ERE ancrée>'
# Hook PreToolUse (matcher Bash) : n'autorise que les commandes qui correspondent à la regex.
# Sortie 2 = commande bloquée (le message va à l'agent).
set -euo pipefail
allow="$1"
cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0
if [[ "$cmd" == *$'\n'* ]] || printf '%s' "$cmd" | grep -Eq '[;&|`<>]|\$\('; then
  echo "BLOQUÉ : opérateur shell ou commande multiligne interdits" >&2
  exit 2
fi
if ! printf '%s' "$cmd" | grep -Eq "$allow"; then
  echo "BLOQUÉ : commande hors de la liste autorisée pour ce sous-agent" >&2
  exit 2
fi
exit 0
