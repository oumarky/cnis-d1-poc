#!/usr/bin/env bash
# .claude/hooks/audit-log.sh : journal d'audit append-only (PostToolUse, SubagentStop).
# - jamais bloquant (sort toujours 0) ;
# - masque les motifs de secrets avant écriture ;
# - chaque ligne porte le hash SHA-256 de la ligne précédente (détection d'altération).
# Variable AUDIT_DEBUG=1 : copie aussi l'entrée brute (masquée) dans .audit/raw-debug.jsonl
# pour confirmer les noms de champs reçus. À désactiver ensuite et supprimer ce fichier.
set -uo pipefail
command -v jq >/dev/null 2>&1 || exit 0

root="${CLAUDE_PROJECT_DIR:-.}"
dir="$root/.audit"
mkdir -p "$dir"
input="$(cat)"

sha() { if command -v shasum >/dev/null 2>&1; then shasum -a 256; else sha256sum; fi | cut -d' ' -f1; }
redact() {
  sed -E \
    -e 's/AGE-SECRET-KEY-[A-Z0-9]+/[REDACTED]/g' \
    -e 's/(ghp|gho|ghs|ghu)_[A-Za-z0-9]{20,}/[REDACTED]/g' \
    -e 's/(AKIA|ASIA)[A-Z0-9]{16}/[REDACTED]/g' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]{16,}/\1[REDACTED]/g' \
    -e 's/([Pp]assword|[Pp]asswd|[Tt]oken|[Ss]ecret|[Aa][Pp][Ii][_-]?[Kk]ey)=[^ "]+/\1=[REDACTED]/g'
}

if [ "${AUDIT_DEBUG:-0}" = "1" ]; then
  printf '%s' "$input" | jq -c . 2>/dev/null | redact >> "$dir/raw-debug.jsonl" || true
fi

event="$(printf '%s' "$input" | jq -r '.hook_event_name // ""' 2>/dev/null)" || exit 0
case "$event" in SubagentStop) out="$dir/agents.jsonl" ;; *) out="$dir/commands.jsonl" ;; esac

line="$(printf '%s' "$input" | jq -c '{
  ts: (now | todate),
  session: (.session_id // ""),
  event: (.hook_event_name // ""),
  agent: (.agent_type // .subagent_type // "cnis-lead"),
  tool: (.tool_name // ""),
  cmd: (.tool_input.command // ""),
  exit: (.tool_response.exit_code // .tool_response.exitCode // null)
}' 2>/dev/null)" || exit 0
[ -z "$line" ] && exit 0

line="$(printf '%s' "$line" | redact)"
prev="$(tail -n1 "$out" 2>/dev/null | sha)"
printf '%s' "$line" | jq -c --arg p "$prev" '. + {prev: $p}' >> "$out" 2>/dev/null || true
exit 0
